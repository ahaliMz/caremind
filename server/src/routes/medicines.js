const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');
const requireOwned = require('../middleware/requireOwned');

const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    const [medicines] = await pool.execute('SELECT * FROM medicines WHERE care_space_id = ?', [req.user.care_space_id]);
    res.json(medicines);
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.post('/', auth, requireRole(['Caregiver']), async (req, res) => {
  const { name, dosage, instructions, elderly_id } = req.body;
  if (!name || !elderly_id) return res.status(400).json({ error: 'name and elderly_id required' });

  try {
    const [result] = await pool.execute(
      'INSERT INTO medicines (care_space_id, elderly_id, name, dosage, instructions) VALUES (?, ?, ?, ?, ?)',
      [req.user.care_space_id, elderly_id, name, dosage, instructions || '']
    );
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.get('/today', auth, async (req, res) => {
  let targetElderlyId = req.user.id;
  if (req.user.role === 'Caregiver') {
    if (req.query.elderly_id) {
      targetElderlyId = parseInt(req.query.elderly_id, 10);
    } else {
      const [members] = await pool.execute(`
        SELECT u.id FROM care_space_members m
        JOIN users u ON m.user_id = u.id
        WHERE m.care_space_id = ? AND u.role = 'Elderly' LIMIT 1
      `, [req.user.care_space_id]);
      if (members.length > 0) {
        targetElderlyId = members[0].id;
      }
    }
  }

  try {
    const [logs] = await pool.execute(`
      SELECT ml.*, m.name as medicine_name, m.dosage, ms.time_of_day
      FROM medicine_logs ml
      JOIN medicine_schedules ms ON ml.schedule_id = ms.id
      JOIN medicines m ON ms.medicine_id = m.id
      WHERE ml.care_space_id = ? AND m.elderly_id = ? AND DATE(ml.scheduled_for) = CURDATE()
      ORDER BY ms.time_of_day ASC
    `, [req.user.care_space_id, targetElderlyId]);
    res.json(logs);
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.post('/logs/:id/confirm', auth, requireOwned('medicine_logs'), async (req, res) => {
  const { status } = req.body;
  if (!['Taken', 'Taken Late', 'Skipped'].includes(status)) {
    return res.status(400).json({ error: 'Invalid status' });
  }

  try {
    await pool.execute(
      'UPDATE medicine_logs SET status = ?, action_time = NOW(), action_by = ? WHERE id = ?',
      [status, req.user.id, req.row.id]
    );
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

module.exports = router;
