const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');
const requireOwned = require('../middleware/requireOwned');
const { sendAlertPushToCaregivers } = require('../firebase');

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

/**
 * Auto-escalates pending medication logs that are overdue by more than 45 minutes to 'Missed'
 * and alerts caregivers and doctors.
 */
async function autoEscalateMissedDoses(careSpaceId, targetElderlyId = null) {
  try {
    let query = `
      SELECT ml.id, m.name as medicine_name, m.dosage, u.first_name, u.last_name
      FROM medicine_logs ml
      JOIN medicine_schedules ms ON ml.schedule_id = ms.id
      JOIN medicines m ON ms.medicine_id = m.id
      JOIN users u ON m.elderly_id = u.id
      WHERE ml.care_space_id = ?
        AND ml.status = 'Pending'
        AND ml.scheduled_for < DATE_SUB(NOW(), INTERVAL 45 MINUTE)
        AND DATE(ml.scheduled_for) = CURDATE()
    `;
    const params = [careSpaceId];
    if (targetElderlyId) {
      query += ` AND m.elderly_id = ?`;
      params.push(targetElderlyId);
    }

    const [overdueLogs] = await pool.execute(query, params);
    if (overdueLogs.length === 0) return 0;

    for (const log of overdueLogs) {
      await pool.execute('UPDATE medicine_logs SET status = "Missed" WHERE id = ?', [log.id]);

      const [caregivers] = await pool.execute(
        `SELECT m.user_id FROM care_space_members m
         JOIN users u ON m.user_id = u.id
         WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
        [careSpaceId]
      );

      const patientName = `${log.first_name || ''} ${log.last_name || ''}`.trim() || 'প্রবীণ সদস্য';
      const notifTitle = '⚠️ ওষুধ গ্রহণের সময় অতিক্রান্ত (Missed Dose Alert)';
      const notifBody = `${patientName}-এর "${log.medicine_name}" (${log.dosage || '১ ডোজ'}) সেবনের নির্ধারিত সময় ৪৫ মিনিট পূর্বে অতিক্রান্ত হয়েছে।`;

      for (const cg of caregivers) {
        await pool.execute(
          'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
          [cg.user_id, notifTitle, notifBody]
        );
      }

      // Send FCM push so caregiver gets notified in Background & Terminated states too
      sendAlertPushToCaregivers(careSpaceId, {
        type: 'MISSED_DOSE_ALERT',
        title: notifTitle,
        body: notifBody,
        data: { log_id: log.id },
      }).catch(() => {});
    }

    return overdueLogs.length;
  } catch (err) {
    console.warn('[Auto Escalate Missed Doses Error]:', err.message);
    return 0;
  }
}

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
    // Automatically check and escalate missed doses
    await autoEscalateMissedDoses(req.user.care_space_id, targetElderlyId);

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

router.post('/escalate-missed', auth, async (req, res) => {
  try {
    const targetElderlyId = req.body.elderly_id ? parseInt(req.body.elderly_id, 10) : null;
    const escalatedCount = await autoEscalateMissedDoses(req.user.care_space_id, targetElderlyId);
    res.json({ success: true, escalated_count: escalatedCount });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.post('/logs/:id/confirm', auth, requireRole(['Elderly', 'Caregiver', 'Admin']), requireOwned('medicine_logs'), async (req, res) => {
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

module.exports = { router, autoEscalateMissedDoses };
