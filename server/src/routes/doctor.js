const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');

const router = express.Router();

/**
 * GET /api/doctor/overview
 * Scoped to doctor's care space memberships.
 * Returns clinical adherence %, confusion events count, last SOS, and notes.
 */
router.get('/overview', auth, requireRole(['Doctor']), async (req, res) => {
  try {
    // 1. Get care spaces doctor belongs to
    const [spaces] = await pool.execute(
      `SELECT cs.id, cs.name 
       FROM care_spaces cs
       JOIN care_space_members csm ON cs.id = csm.care_space_id
       WHERE csm.user_id = ?`,
      [req.user.id]
    );

    if (spaces.length === 0) {
      return res.status(403).json({ error: 'Doctor does not belong to any care space' });
    }

    // Use requested space or first space
    const requestedSpaceId = req.query.care_space_id ? parseInt(req.query.care_space_id) : spaces[0].id;
    const isMember = spaces.some(s => s.id === requestedSpaceId);
    if (!isMember) {
      return res.status(403).json({ error: 'Unauthorized access to this care space' });
    }

    const careSpaceId = requestedSpaceId;

    // 2. Elderly profile
    const [elderlyRows] = await pool.execute(
      `SELECT u.id, u.first_name, u.last_name, u.email, ep.care_level, ep.medical_notes, ep.date_of_birth
       FROM users u
       JOIN elderly_profiles ep ON u.id = ep.user_id
       WHERE ep.care_space_id = ?
       LIMIT 1`,
      [careSpaceId]
    );
    const elderly = elderlyRows.length > 0 ? elderlyRows[0] : null;

    // 3. Adherence rate last 7 days
    const [adherenceRows] = await pool.execute(
      `SELECT 
         COUNT(*) as total_doses,
         SUM(CASE WHEN status IN ('Taken', 'Taken Late') THEN 1 ELSE 0 END) as taken_doses,
         SUM(CASE WHEN status = 'Taken Late' THEN 1 ELSE 0 END) as late_doses,
         SUM(CASE WHEN status = 'Missed' THEN 1 ELSE 0 END) as missed_doses
       FROM medicine_logs
       WHERE care_space_id = ?
         AND scheduled_for >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
         AND scheduled_for <= NOW()`,
      [careSpaceId]
    );

    const totalDoses = adherenceRows[0].total_doses || 0;
    const takenDoses = adherenceRows[0].taken_doses || 0;
    const lateDoses = adherenceRows[0].late_doses || 0;
    const missedDoses = adherenceRows[0].missed_doses || 0;
    const adherencePercent = totalDoses > 0 ? Math.round((takenDoses / totalDoses) * 100) : 100;

    // 4. Confusion events last 7 days
    const [confusionRows] = await pool.execute(
      `SELECT COUNT(*) as confusion_count 
       FROM confusion_events
       WHERE care_space_id = ? 
         AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)`,
      [careSpaceId]
    );
    const confusionCount = confusionRows[0].confusion_count || 0;

    // 5. Last SOS alert
    const [sosRows] = await pool.execute(
      `SELECT id, status, resolution_notes, created_at 
       FROM emergency_alerts
       WHERE care_space_id = ?
       ORDER BY created_at DESC 
       LIMIT 1`,
      [careSpaceId]
    );
    const lastSos = sosRows.length > 0 ? sosRows[0] : null;

    // 6. Memory count
    const [memoryRows] = await pool.execute(
      `SELECT COUNT(*) as count FROM memories WHERE care_space_id = ?`,
      [careSpaceId]
    );
    const memoryCount = memoryRows[0].count || 0;

    // 7. Recent clinical notes
    const [notes] = await pool.execute(
      `SELECT dn.id, dn.note_text, dn.created_at, u.first_name, u.last_name
       FROM doctor_notes dn
       JOIN users u ON dn.doctor_id = u.id
       WHERE dn.care_space_id = ?
       ORDER BY dn.created_at DESC
       LIMIT 10`,
      [careSpaceId]
    );

    // 8. Active medicines list
    const [medicines] = await pool.execute(
      `SELECT id, name, dosage, instructions FROM medicines WHERE care_space_id = ?`,
      [careSpaceId]
    );

    res.json({
      care_space: spaces.find(s => s.id === careSpaceId),
      available_spaces: spaces,
      elderly,
      metrics: {
        adherence_percent: adherencePercent,
        total_doses: totalDoses,
        taken_doses: takenDoses,
        late_doses: lateDoses,
        missed_doses: missedDoses,
        confusion_count_7d: confusionCount,
        memory_count: memoryCount,
        last_sos: lastSos
      },
      notes,
      medicines
    });
  } catch (err) {
    console.error('[Doctor Overview Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * POST /api/doctor/notes
 * Role: Doctor only.
 */
router.post('/notes', auth, requireRole(['Doctor']), async (req, res) => {
  const { care_space_id, elderly_id, note_text } = req.body;
  if (!care_space_id || !elderly_id || !note_text) {
    return res.status(400).json({ error: 'care_space_id, elderly_id, and note_text are required' });
  }

  try {
    // Verify membership
    const [memberships] = await pool.execute(
      'SELECT id FROM care_space_members WHERE care_space_id = ? AND user_id = ?',
      [care_space_id, req.user.id]
    );
    if (memberships.length === 0) {
      return res.status(403).json({ error: 'Unauthorized for this care space' });
    }

    const [result] = await pool.execute(
      'INSERT INTO doctor_notes (care_space_id, doctor_id, elderly_id, note_text) VALUES (?, ?, ?, ?)',
      [care_space_id, req.user.id, elderly_id, note_text]
    );

    res.json({ success: true, id: result.insertId });
  } catch (err) {
    console.error('[Doctor Note Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
