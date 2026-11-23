const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireOwned = require('../middleware/requireOwned');
const requireRole = require('../middleware/requireRole');

const router = express.Router();

const aiClient = require('../aiClient');

router.post('/', auth, async (req, res) => {
  const { raw_text, image_data } = req.body;
  if (!raw_text && !image_data) return res.status(400).json({ error: 'raw_text or image_data required' });

  // Cap image size to 7MB base64 string (~5MB binary) to prevent server OOM
  if (image_data && typeof image_data === 'string' && image_data.length > 7 * 1024 * 1024) {
    return res.status(413).json({ error: 'ছবির সাইজ অনেক বড় (Image max size is 5MB)' });
  }

  let careSpaceId = req.user.care_space_id;
  if (!careSpaceId) {
    const [memberships] = await pool.execute('SELECT care_space_id FROM care_space_members WHERE user_id = ?', [req.user.id]);
    if (memberships.length > 0) {
      careSpaceId = memberships[0].care_space_id;
    } else {
      const [spaceRes] = await pool.execute('INSERT INTO care_spaces (name) VALUES (?)', [`Family Space ${req.user.id}`]);
      careSpaceId = spaceRes.insertId;
      await pool.execute('INSERT INTO care_space_members (care_space_id, user_id) VALUES (?, ?)', [careSpaceId, req.user.id]);
    }
    req.user.care_space_id = careSpaceId;
  }

  const contentText = raw_text || 'সংরক্ষিত ছবি মেমোরি';
  try {
    const [result] = await pool.execute(
      'INSERT INTO memories (care_space_id, created_by, raw_text, image_data, extraction_status) VALUES (?, ?, ?, ?, ?)',
      [careSpaceId, req.user.id, contentText, image_data || null, 'pending']
    );
    const memoryId = result.insertId;

    // Phase 8: Call AI Engine for understanding and embedding asynchronously or in handler
    (async () => {
      try {
        const [understandRes, embedRes] = await Promise.all([
          aiClient.understand(raw_text),
          aiClient.embed(raw_text)
        ]);

        let category = 'Other';
        let status = 'pending';

        if (understandRes.success) {
          if (understandRes.category) {
            category = understandRes.category;
            await pool.execute('UPDATE memories SET category = ? WHERE id = ?', [category, memoryId]);
          }
          if (Array.isArray(understandRes.entities)) {
            for (const ent of understandRes.entities) {
              if (ent.name) {
                await pool.execute(
                  'INSERT INTO memory_entities (memory_id, entity_name, entity_type) VALUES (?, ?, ?)',
                  [memoryId, ent.name, ent.type || 'UNKNOWN']
                );
              }
            }
          }
        }

        if (embedRes.success && Array.isArray(embedRes.vector)) {
          const floatArr = new Float32Array(embedRes.vector);
          const buffer = Buffer.from(floatArr.buffer);
          await pool.execute(
            `INSERT INTO memory_embeddings (memory_id, vector_blob, model_name, dim)
             VALUES (?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE vector_blob = VALUES(vector_blob), updated_at = NOW()`,
            [memoryId, buffer, embedRes.model_name || 'paraphrase-multilingual-MiniLM-L12-v2', embedRes.dim || 384]
          );
          status = 'completed';
        }

        if (status === 'completed' || understandRes.success) {
          await pool.execute('UPDATE memories SET extraction_status = ? WHERE id = ?', [
            status === 'completed' ? 'completed' : 'pending',
            memoryId
          ]);
        }
      } catch (aiErr) {
        console.error('[AI Async Process Error]:', aiErr.message);
      }
    })();

    res.json({ success: true, id: memoryId, extraction_status: 'pending' });
  } catch (err) {
    console.error('[POST /memories error]:', err);
    res.status(500).json({ error: 'Internal error' });
  }
});

router.get('/', auth, async (req, res) => {
  const limit = parseInt(req.query.limit, 10) || 20;
  const before = req.query.before;
  const search = req.query.search;
  const excludeImage = req.query.exclude_image === '1' || req.query.exclude_image === 'true';
  
  try {
    let careSpaceId = req.user.care_space_id;
    if (req.user.role === 'Admin') {
      const impSpace = req.headers['x-audit-impersonate-space'];
      if (!impSpace) {
        return res.status(403).json({ error: 'Admin access to memories requires audited impersonation header (x-audit-impersonate-space)' });
      }
      careSpaceId = parseInt(impSpace, 10);
      await pool.execute(
        `INSERT INTO audit_logs (admin_id, action, target_type, target_id, details, ip_address)
         VALUES (?, 'impersonate_view_memories', 'care_space', ?, ?, ?)`,
        [req.user.id, careSpaceId, JSON.stringify({ spaceId: careSpaceId }), req.ip || '']
      );
    } else if (!careSpaceId) {
      const [memberships] = await pool.execute('SELECT care_space_id FROM care_space_members WHERE user_id = ?', [req.user.id]);
      if (memberships.length > 0) {
        careSpaceId = memberships[0].care_space_id;
        req.user.care_space_id = careSpaceId;
      }
    }

    if (!careSpaceId) {
      return res.json([]);
    }

    const safeLimit = Math.max(1, Math.min(50, limit));
    const selectCols = excludeImage 
      ? 'id, care_space_id, created_by, raw_text, category, extraction_status, created_at, (CASE WHEN image_data IS NOT NULL AND image_data != "" THEN 1 ELSE 0 END) as has_image'
      : 'id, care_space_id, created_by, raw_text, category, image_data, extraction_status, created_at';

    let query = `SELECT ${selectCols} FROM memories WHERE care_space_id = ?`;
    let params = [careSpaceId];

    if (before) {
      query += ' AND id < ?';
      params.push(before);
    }
    
    if (search) {
      query += ' AND raw_text LIKE ?';
      params.push(`%${search}%`);
    }

    query += ` ORDER BY id DESC LIMIT ${safeLimit}`;

    const [memories] = await pool.query(query, params);
    res.json(memories);
  } catch (err) {
    console.error('[GET /memories error]:', err);
    res.status(500).json({ error: 'Internal error' });
  }
});

router.get('/:id', auth, requireOwned('memories'), (req, res) => {
  res.json(req.row);
});

router.patch('/:id', auth, requireOwned('memories'), async (req, res) => {
  if (req.user.role === 'Elderly' && req.row.created_by !== req.user.id) {
    return res.status(403).json({ error: 'Forbidden' });
  }

  const { category } = req.body;
  if (!category) return res.status(400).json({ error: 'Category required' });

  try {
    await pool.execute('UPDATE memories SET category = ? WHERE id = ?', [category, req.row.id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.delete('/:id', auth, requireOwned('memories'), requireRole(['Caregiver', 'Admin']), async (req, res) => {
  try {
    await pool.execute('DELETE FROM memories WHERE id = ?', [req.row.id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

module.exports = router;
