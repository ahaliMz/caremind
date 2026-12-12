const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireOwned = require('../middleware/requireOwned');
const requireRole = require('../middleware/requireRole');

const router = express.Router();

const aiClient = require('../aiClient');

router.post('/', auth, requireRole(['Elderly', 'Caregiver', 'Admin']), async (req, res) => {
  const { raw_text, image_data, elderly_id, category: providedCategory } = req.body || {};
  if (!raw_text && !image_data) return res.status(400).json({ error: 'raw_text or image_data required' });
  if (raw_text !== undefined && raw_text !== null && typeof raw_text !== 'string') {
    return res.status(400).json({ error: 'raw_text must be text' });
  }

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

  let targetElderlyId = elderly_id ? parseInt(elderly_id, 10) : null;
  if (req.user.role === 'Elderly') {
    // Elderly users always write their own memories.
    targetElderlyId = req.user.id;
  } else if (targetElderlyId) {
    const [memberCheck] = await pool.execute(
      `SELECT u.id FROM care_space_members m JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.id = ? AND u.role = 'Elderly'`,
      [careSpaceId, targetElderlyId]
    );
    if (memberCheck.length === 0) {
      return res.status(403).json({ error: 'Elderly member does not belong to your care space' });
    }
  }

  const validCategories = ['Medicine', 'Object Location', 'Document Location', 'Appointment', 'Person', 'Instruction', 'Health', 'Family', 'Personal Event', 'Other'];
  const initialCategory = (providedCategory && validCategories.includes(providedCategory)) ? providedCategory : 'Other';

  const contentText = (raw_text && String(raw_text).trim()) ? String(raw_text).trim() : 'সংরক্ষিত ছবি মেমোরি';
  try {
    const [result] = await pool.execute(
      'INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, image_data, extraction_status) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [careSpaceId, req.user.id, targetElderlyId, contentText, initialCategory, image_data || null, 'pending']
    );
    const memoryId = result.insertId;

    // Phase 8: Call AI Engine for understanding and embedding asynchronously or in handler
    (async () => {
      try {
        const [understandRes, embedRes] = await Promise.all([
          aiClient.understand(contentText),
          aiClient.embed(contentText)
        ]);

        let status = 'pending';

        if (understandRes.success) {
          if (!providedCategory && understandRes.category && validCategories.includes(understandRes.category)) {
            await pool.execute('UPDATE memories SET category = ? WHERE id = ?', [understandRes.category, memoryId]);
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

    const safeLimit = Math.max(1, Math.min(100, limit));
    let elderlyIdFilter = req.query.elderly_id ? parseInt(req.query.elderly_id, 10) : null;
    if (!elderlyIdFilter && req.user.role === 'Elderly') {
      elderlyIdFilter = req.user.id;
    }
    const selectCols = excludeImage 
      ? 'm.id, m.care_space_id, m.created_by, m.elderly_id, m.raw_text, m.category, m.extraction_status, m.created_at, (CASE WHEN m.image_data IS NOT NULL AND m.image_data != "" THEN 1 ELSE 0 END) as has_image, cu.first_name as creator_first_name, cu.last_name as creator_last_name, cu.role as creator_role, eu.first_name as elderly_first_name, eu.last_name as elderly_last_name'
      : 'm.id, m.care_space_id, m.created_by, m.elderly_id, m.raw_text, m.category, m.image_data, m.extraction_status, m.created_at, cu.first_name as creator_first_name, cu.last_name as creator_last_name, cu.role as creator_role, eu.first_name as elderly_first_name, eu.last_name as elderly_last_name';

    let query = `SELECT ${selectCols}
                 FROM memories m
                 LEFT JOIN users cu ON m.created_by = cu.id
                 LEFT JOIN users eu ON m.elderly_id = eu.id
                 WHERE m.care_space_id = ?`;
    let params = [careSpaceId];

    if (elderlyIdFilter) {
      query += ' AND (m.elderly_id = ? OR m.elderly_id IS NULL)';
      params.push(elderlyIdFilter);
    }

    if (before) {
      query += ' AND m.id < ?';
      params.push(before);
    }
    
    if (search) {
      query += ' AND m.raw_text LIKE ?';
      params.push(`%${search}%`);
    }

    query += ` ORDER BY m.id DESC LIMIT ${safeLimit}`;

    let countQuery = 'SELECT COUNT(*) as total FROM memories WHERE care_space_id = ?';
    const countParams = [careSpaceId];
    if (elderlyIdFilter) {
      countQuery += ' AND (elderly_id = ? OR elderly_id IS NULL)';
      countParams.push(elderlyIdFilter);
    }
    const [countRows] = await pool.execute(countQuery, countParams);
    res.setHeader('X-Total-Count', String(countRows[0]?.total ?? 0));
    res.setHeader('Access-Control-Expose-Headers', 'X-Total-Count');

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

router.patch('/:id', auth, requireRole(['Elderly', 'Caregiver', 'Admin']), requireOwned('memories'), async (req, res) => {
  if (
    req.user.role === 'Elderly' &&
    req.row.created_by !== req.user.id &&
    req.row.elderly_id !== req.user.id
  ) {
    return res.status(403).json({ error: 'Forbidden' });
  }

  const { category, raw_text } = req.body;
  const cleanText = raw_text !== undefined ? String(raw_text).trim() : null;
  if (raw_text !== undefined && !cleanText) {
    return res.status(400).json({ error: 'Memory text cannot be empty' });
  }
  if (category === undefined && raw_text === undefined) {
    return res.status(400).json({ error: 'raw_text or category required' });
  }

  const nextText = cleanText !== null ? cleanText : req.row.raw_text;
  const validCategories = ['Medicine', 'Object Location', 'Document Location', 'Appointment', 'Person', 'Instruction', 'Health', 'Family', 'Personal Event', 'Other'];
  const nextCategory = (category && validCategories.includes(category)) ? category : (req.row.category || 'Other');

  try {
    await pool.execute(
      'UPDATE memories SET raw_text = ?, category = ? WHERE id = ?',
      [nextText, nextCategory, req.row.id]
    );

    if (cleanText !== null && cleanText !== req.row.raw_text) {
      const memoryId = req.row.id;
      (async () => {
        try {
          const [uRes, eRes] = await Promise.all([
            aiClient.understand(cleanText),
            aiClient.embed(cleanText)
          ]);
          if (uRes.success && !category && uRes.category && validCategories.includes(uRes.category)) {
            await pool.execute('UPDATE memories SET category = ? WHERE id = ?', [uRes.category, memoryId]);
          }
          if (eRes.success && Array.isArray(eRes.vector)) {
            const floatArr = new Float32Array(eRes.vector);
            const buffer = Buffer.from(floatArr.buffer);
            await pool.execute(
              `INSERT INTO memory_embeddings (memory_id, vector_blob, model_name, dim)
               VALUES (?, ?, ?, ?)
               ON DUPLICATE KEY UPDATE vector_blob = VALUES(vector_blob), updated_at = NOW()`,
              [memoryId, buffer, eRes.model_name || 'LightBengaliEmbedder', eRes.dim || 384]
            );
          }
        } catch (_) {}
      })();
    }

    res.json({ success: true, id: req.row.id, raw_text: nextText, category: nextCategory });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.delete('/:id', auth, requireOwned('memories'), requireRole(['Elderly', 'Caregiver', 'Admin']), async (req, res) => {
  if (
    req.user.role === 'Elderly' &&
    req.row.created_by !== req.user.id &&
    req.row.elderly_id !== req.user.id
  ) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  try {
    await pool.execute('DELETE FROM memories WHERE id = ?', [req.row.id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

module.exports = router;
