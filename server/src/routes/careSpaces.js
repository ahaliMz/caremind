const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/current', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }

  try {
    const [spaces] = await pool.execute('SELECT * FROM care_spaces WHERE id = ?', [req.user.care_space_id]);
    if (spaces.length === 0) {
      return res.status(404).json({ error: 'Care space not found' });
    }
    const space = spaces[0];
    res.json({
      ...space,
      family_code: `CARE-${space.id}`
    });
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.get('/current/members', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }

  try {
    const [members] = await pool.execute(
      `SELECT u.id, u.email, u.role, u.first_name, u.last_name, u.phone, m.joined_at 
       FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ?`,
      [req.user.care_space_id]
    );
    res.json(members);
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.get('/current/elderly', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ has_elderly: false, error: 'No care space assigned' });
  }

  const requestedElderlyId = req.query.elderly_id ? parseInt(req.query.elderly_id, 10) : null;

  try {
    let query = `
      SELECT 
        u.id, 
        u.first_name, 
        u.last_name, 
        u.email, 
        u.phone,
        ep.date_of_birth,
        ep.care_level,
        ep.medical_notes,
        ep.blood_group,
        ep.allergies,
        ep.chronic_conditions,
        ep.emergency_contact_name,
        ep.emergency_contact_phone,
        ep.primary_doctor_name,
        ep.primary_doctor_phone,
        cs.name as care_space_name
      FROM care_space_members m
      JOIN users u ON m.user_id = u.id AND u.role = 'Elderly'
      JOIN care_spaces cs ON m.care_space_id = cs.id
      LEFT JOIN elderly_profiles ep ON u.id = ep.user_id
      WHERE m.care_space_id = ?
    `;
    const params = [req.user.care_space_id];

    if (requestedElderlyId) {
      query += ` AND u.id = ?`;
      params.push(requestedElderlyId);
    }

    query += ` LIMIT 1`;

    const [rows] = await pool.execute(query, params);

    if (rows.length === 0) {
      return res.json({
        has_elderly: false,
        care_space_id: req.user.care_space_id,
        family_code: `CARE-${req.user.care_space_id}`
      });
    }

    const elderly = rows[0];

    let age = 72;
    if (elderly.date_of_birth) {
      const birth = new Date(elderly.date_of_birth);
      const diff = Date.now() - birth.getTime();
      const ageDate = new Date(diff);
      age = Math.abs(ageDate.getUTCFullYear() - 1970);
    }

    const [caregivers] = await pool.execute(`
      SELECT u.id, u.first_name, u.last_name, u.phone, u.email, u.role
      FROM care_space_members m
      JOIN users u ON m.user_id = u.id AND u.role = 'Caregiver'
      WHERE m.care_space_id = ?
    `, [req.user.care_space_id]);

    res.json({
      has_elderly: true,
      family_code: `CARE-${req.user.care_space_id}`,
      care_space_name: elderly.care_space_name,
      elderly: {
        id: elderly.id,
        first_name: elderly.first_name,
        last_name: elderly.last_name,
        full_name: `${elderly.first_name} ${elderly.last_name}`.trim(),
        email: elderly.email,
        phone: elderly.phone,
        age: age,
        date_of_birth: elderly.date_of_birth,
        care_level: elderly.care_level || 'Needs Reminder',
        medical_notes: elderly.medical_notes || 'স্মৃতিভ্রম (Memory Loss)',
        caregivers: caregivers.map(c => ({
          name: `${c.first_name} ${c.last_name}`.trim(),
          phone: c.phone || '01700000000',
          role: 'সেবাকারী (Caregiver)'
        }))
      }
    });
  } catch (err) {
    console.error('Fetch elderly profile error:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.get('/current/elderly-list', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json([]);
  }

  try {
    const [rows] = await pool.execute(`
      SELECT 
        u.id, 
        u.first_name, 
        u.last_name, 
        u.email, 
        u.phone,
        ep.date_of_birth,
        ep.care_level,
        ep.medical_notes,
        ep.blood_group,
        ep.allergies,
        ep.chronic_conditions,
        ep.emergency_contact_name,
        ep.emergency_contact_phone,
        ep.primary_doctor_name,
        ep.primary_doctor_phone,
        cs.name as care_space_name
      FROM care_space_members m
      JOIN users u ON m.user_id = u.id AND u.role = 'Elderly'
      JOIN care_spaces cs ON m.care_space_id = cs.id
      LEFT JOIN elderly_profiles ep ON u.id = ep.user_id
      WHERE m.care_space_id = ?
      ORDER BY u.id ASC
    `, [req.user.care_space_id]);

    const result = rows.map(elderly => {
      let age = null;
      if (elderly.date_of_birth) {
        const birth = new Date(elderly.date_of_birth);
        const diff = Date.now() - birth.getTime();
        const ageDate = new Date(diff);
        age = Math.abs(ageDate.getUTCFullYear() - 1970);
      }
      return {
        id: elderly.id,
        first_name: elderly.first_name,
        last_name: elderly.last_name,
        full_name: `${elderly.first_name} ${elderly.last_name}`.trim(),
        email: elderly.email,
        phone: elderly.phone,
        age: age,
        date_of_birth: elderly.date_of_birth,
        care_level: elderly.care_level || 'Needs Reminder',
        medical_notes: elderly.medical_notes || '',
        blood_group: elderly.blood_group || '',
        allergies: elderly.allergies || '',
        chronic_conditions: elderly.chronic_conditions || '',
        emergency_contact_name: elderly.emergency_contact_name || '',
        emergency_contact_phone: elderly.emergency_contact_phone || '',
        primary_doctor_name: elderly.primary_doctor_name || '',
        primary_doctor_phone: elderly.primary_doctor_phone || ''
      };
    });

    res.json(result);
  } catch (err) {
    console.error('Fetch elderly list error:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.post('/join', auth, async (req, res) => {
  const { family_code } = req.body;
  if (!family_code) {
    return res.status(400).json({ error: 'ফ্যামিলি কোড আবশ্যক (Family code required)' });
  }

  const match = String(family_code).match(/\d+/);
  const targetSpaceId = match ? parseInt(match[0], 10) : null;
  if (!targetSpaceId) {
    return res.status(400).json({ error: 'সঠিক ফ্যামিলি কোড দিন (যেমন: CARE-1)' });
  }

  try {
    const [spaces] = await pool.execute('SELECT id, name FROM care_spaces WHERE id = ?', [targetSpaceId]);
    if (spaces.length === 0) {
      return res.status(404).json({ error: 'প্রদত্ত কোডের কোনো কেয়ার স্পেস পাওয়া যায়নি' });
    }

    // Check if already a member
    const [existing] = await pool.execute(
      'SELECT id FROM care_space_members WHERE care_space_id = ? AND user_id = ?',
      [targetSpaceId, req.user.id]
    );

    if (existing.length === 0) {
      // Remove any existing care space membership
      await pool.execute('DELETE FROM care_space_members WHERE user_id = ?', [req.user.id]);
      await pool.execute(
        'INSERT INTO care_space_members (care_space_id, user_id) VALUES (?, ?)',
        [targetSpaceId, req.user.id]
      );

      // If elderly, point elderly_profiles to this care space
      if (req.user.role === 'Elderly') {
        await pool.execute(
          'UPDATE elderly_profiles SET care_space_id = ? WHERE user_id = ?',
          [targetSpaceId, req.user.id]
        );

        // Seamlessly transfer elderly's medicines and logs to the new family care space
        try {
          await pool.execute(
            'UPDATE medicines SET care_space_id = ? WHERE elderly_id = ?',
            [targetSpaceId, req.user.id]
          );
          await pool.execute(
            `UPDATE medicine_logs ml
             JOIN medicine_schedules ms ON ml.schedule_id = ms.id
             JOIN medicines m ON ms.medicine_id = m.id
             SET ml.care_space_id = ?
             WHERE m.elderly_id = ?`,
            [targetSpaceId, req.user.id]
          );
          await pool.execute(
            'UPDATE memories SET care_space_id = ? WHERE created_by = ?',
            [targetSpaceId, req.user.id]
          );
        } catch (transErr) {
          console.error('[Care Space Migration Warning]:', transErr.message);
        }
      }
    }

    res.json({
      success: true,
      care_space_id: targetSpaceId,
      name: spaces[0].name,
      family_code: `CARE-${targetSpaceId}`
    });
  } catch (err) {
    console.error('Join care space error:', err);
    res.status(500).json({ error: 'Internal error' });
  }
});

// GET /api/care-spaces/current/elderly-list
router.get('/current/elderly-list', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }
  try {
    const [rows] = await pool.execute(`
      SELECT 
        u.id, 
        u.first_name, 
        u.last_name, 
        u.email, 
        u.phone,
        ep.date_of_birth,
        ep.care_level,
        ep.medical_notes,
        ep.blood_group,
        ep.allergies,
        ep.chronic_conditions,
        ep.emergency_contact_name,
        ep.emergency_contact_phone,
        ep.primary_doctor_name,
        ep.primary_doctor_phone,
        cs.name as care_space_name
      FROM care_space_members m
      JOIN users u ON m.user_id = u.id AND u.role = 'Elderly'
      JOIN care_spaces cs ON m.care_space_id = cs.id
      LEFT JOIN elderly_profiles ep ON u.id = ep.user_id
      WHERE m.care_space_id = ?
      ORDER BY u.id ASC
    `, [req.user.care_space_id]);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

// GET /api/care-spaces/current/reminders
router.get('/current/reminders', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }
  const elderlyId = req.query.elderly_id ? parseInt(req.query.elderly_id, 10) : null;
  try {
    let query = 'SELECT * FROM care_space_reminders WHERE care_space_id = ? AND is_active = TRUE';
    const params = [req.user.care_space_id];
    if (elderlyId) {
      query += ' AND (elderly_id = ? OR elderly_id IS NULL)';
      params.push(elderlyId);
    }
    query += ' ORDER BY id DESC';
    const [rows] = await pool.execute(query, params);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

// POST /api/care-spaces/current/reminders
router.post('/current/reminders', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }
  const { title, time_of_day, repeat_type, elderly_id } = req.body;
  if (!title) return res.status(400).json({ error: 'Title required' });

  try {
    const [result] = await pool.execute(
      'INSERT INTO care_space_reminders (care_space_id, title, time_of_day, repeat_type, elderly_id, created_by) VALUES (?, ?, ?, ?, ?, ?)',
      [req.user.care_space_id, title, time_of_day || '09:00 AM', repeat_type || 'daily', elderly_id || null, req.user.id]
    );
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

// DELETE /api/care-spaces/current/reminders/:id
router.delete('/current/reminders/:id', auth, async (req, res) => {
  try {
    await pool.execute(
      'UPDATE care_space_reminders SET is_active = FALSE WHERE id = ? AND care_space_id = ?',
      [req.params.id, req.user.care_space_id]
    );
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
