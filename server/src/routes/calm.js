// Calming and reality orientation for the elderly person: who and where they are
// with, the people they can call, and a record of breathing sessions (for the
// family's engagement view).
const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');

const router = express.Router();

const SESSION_KINDS = ['breathing'];
const MAX_CYCLES = 20;
const MAX_SECONDS = 30 * 60;

function onlyElderly(req, res) {
  if (req.user.role !== 'Elderly') {
    res.status(403).json({ error: 'Only the elderly person uses the calm space.' });
    return false;
  }
  if (!req.user.care_space_id) {
    res.status(409).json({ error: 'Join a care space first.' });
    return false;
  }
  return true;
}

// GET /api/calm/orientation -> { name, family: [{ name, kind: family|emergency|doctor, phone }] }
router.get('/orientation', auth, async (req, res) => {
  if (!onlyElderly(req, res)) return;
  try {
    const [[me]] = await pool.execute('SELECT first_name, last_name FROM users WHERE id = ?', [req.user.id]);
    const [caregivers] = await pool.execute(
      `SELECT u.first_name, u.last_name, u.phone FROM care_space_members m JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.role = 'Caregiver' ORDER BY u.id ASC`,
      [req.user.care_space_id]
    );
    const [profiles] = await pool.execute(
      `SELECT emergency_contact_name, emergency_contact_phone, primary_doctor_name, primary_doctor_phone
       FROM elderly_profiles WHERE user_id = ? LIMIT 1`,
      [req.user.id]
    );
    const family = [];
    const seenPhones = new Set();
    const add = (name, kind, phone) => {
      const cleanName = String(name || '').trim();
      const cleanPhone = String(phone || '').trim();
      if (!cleanName && !cleanPhone) return;
      if (cleanPhone && seenPhones.has(cleanPhone)) return;
      if (cleanPhone) seenPhones.add(cleanPhone);
      family.push({ name: cleanName || cleanPhone, kind, phone: cleanPhone || null });
    };
    for (const c of caregivers) add(`${c.first_name || ''} ${c.last_name || ''}`, 'family', c.phone);
    const p = profiles[0];
    if (p) {
      add(p.emergency_contact_name, 'emergency', p.emergency_contact_phone);
      add(p.primary_doctor_name, 'doctor', p.primary_doctor_phone);
    }
    res.json({ name: me ? `${me.first_name || ''} ${me.last_name || ''}`.trim() : '', family });
  } catch (err) {
    console.error('[GET /calm/orientation]', err);
    res.status(500).json({ error: 'Could not read orientation details' });
  }
});

// POST /api/calm/sessions { kind: 'breathing', cycles, seconds, completed }
router.post('/sessions', auth, async (req, res) => {
  if (!onlyElderly(req, res)) return;
  const { kind, cycles, seconds, completed } = req.body || {};
  const c = Number(cycles);
  const s = Number(seconds);
  if (!SESSION_KINDS.includes(kind) || !Number.isInteger(c) || c < 0 || c > MAX_CYCLES
    || !Number.isInteger(s) || s < 0 || s > MAX_SECONDS) {
    return res.status(400).json({ error: 'kind, cycles (0-20) and seconds (0-1800) are required' });
  }
  try {
    const [ins] = await pool.execute(
      'INSERT INTO calm_sessions (care_space_id, elderly_id, kind, cycles, seconds, completed) VALUES (?, ?, ?, ?, ?, ?)',
      [req.user.care_space_id, req.user.id, kind, c, s, completed ? 1 : 0]
    );
    res.status(201).json({ success: true, id: ins.insertId });
  } catch (err) {
    console.error('[POST /calm/sessions]', err);
    res.status(500).json({ error: 'Could not save the session' });
  }
});

module.exports = router;
