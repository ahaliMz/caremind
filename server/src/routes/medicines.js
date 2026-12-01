const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');
const requireOwned = require('../middleware/requireOwned');
const { sendAlertPushToCaregivers } = require('../firebase');

const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    const [medicines] = await pool.execute(
      `SELECT m.*, u.first_name as elderly_first_name, u.last_name as elderly_last_name
       FROM medicines m
       LEFT JOIN users u ON m.elderly_id = u.id
       WHERE m.care_space_id = ?
       ORDER BY m.id DESC`,
      [req.user.care_space_id]
    );

    if (medicines.length > 0) {
      const medIds = medicines.map(m => m.id);
      const placeholders = medIds.map(() => '?').join(',');
      const [schedules] = await pool.execute(
        `SELECT id, medicine_id, TIME_FORMAT(time_of_day, '%H:%i') as time_of_day
         FROM medicine_schedules
         WHERE medicine_id IN (${placeholders})
         ORDER BY time_of_day ASC`,
        medIds
      );
      const schedMap = {};
      for (const s of schedules) {
        if (!schedMap[s.medicine_id]) schedMap[s.medicine_id] = [];
        schedMap[s.medicine_id].push(s);
      }
      for (const m of medicines) {
        m.schedules = schedMap[m.id] || [];
      }
    }

    res.json(medicines);
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

/**
 * Ensures every medicine_schedule for a care space / elderly has a medicine_logs row for today
 */
async function ensureTodayMedicineLogs(careSpaceId, targetElderlyId = null) {
  try {
    let query = `
      SELECT ms.id as schedule_id, ms.time_of_day, m.care_space_id, m.elderly_id
      FROM medicine_schedules ms
      JOIN medicines m ON ms.medicine_id = m.id
      WHERE m.care_space_id = ?
        AND NOT EXISTS (
          SELECT 1 FROM medicine_logs ml
          WHERE ml.schedule_id = ms.id
            AND DATE(ml.scheduled_for) = CURDATE()
        )
    `;
    const params = [careSpaceId];
    if (targetElderlyId) {
      query += ` AND m.elderly_id = ?`;
      params.push(targetElderlyId);
    }

    const [missing] = await pool.execute(query, params);
    for (const row of missing) {
      await pool.execute(
        `INSERT INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status)
         VALUES (?, ?, TIMESTAMP(CURDATE(), ?), 'Pending')`,
        [row.care_space_id, row.schedule_id, row.time_of_day]
      );
    }
  } catch (err) {
    console.warn('[Ensure Today Med Logs Error]:', err.message);
  }
}

router.post('/', auth, requireRole(['Caregiver', 'Admin']), async (req, res) => {
  const { name, dosage, instructions, elderly_id, schedule_times, time_of_day } = req.body;
  if (!name || !elderly_id) return res.status(400).json({ error: 'name and elderly_id required' });

  const parsedElderlyId = parseInt(elderly_id, 10);
  if (!Number.isFinite(parsedElderlyId)) {
    return res.status(400).json({ error: 'Valid elderly_id required' });
  }

  // Normalize schedule times array ("HH:mm" or "HH:mm:ss")
  let times = [];
  if (Array.isArray(schedule_times) && schedule_times.length > 0) {
    times = schedule_times.map(t => String(t).trim()).filter(Boolean);
  } else if (time_of_day) {
    times = [String(time_of_day).trim()];
  } else {
    times = ['09:00'];
  }

  const normalizedTimes = [];
  for (const t of times) {
    const match = t.match(/^(\d{1,2}):(\d{2})(?::\d{2})?(?:\s*(AM|PM))?$/i);
    if (match) {
      let h = parseInt(match[1], 10);
      const m = parseInt(match[2], 10);
      const ampm = match[3] ? match[3].toUpperCase() : null;
      if (ampm === 'PM' && h < 12) h += 12;
      if (ampm === 'AM' && h === 12) h = 0;
      if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
        normalizedTimes.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:00`);
      }
    }
  }
  if (normalizedTimes.length === 0) normalizedTimes.push('09:00:00');

  const connection = await pool.getConnection();
  try {
    // Verify target elderly belongs to the Care Space
    const [memberCheck] = await connection.execute(
      `SELECT u.id FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.id = ? AND u.role = 'Elderly'`,
      [req.user.care_space_id, parsedElderlyId]
    );
    if (memberCheck.length === 0) {
      return res.status(403).json({ error: 'Elderly member does not belong to your care space' });
    }

    await connection.beginTransaction();

    const [result] = await connection.execute(
      'INSERT INTO medicines (care_space_id, elderly_id, name, dosage, instructions) VALUES (?, ?, ?, ?, ?)',
      [req.user.care_space_id, parsedElderlyId, String(name).trim(), dosage || '', instructions || '']
    );
    const medicineId = result.insertId;

    for (const timeSql of normalizedTimes) {
      const [schedRes] = await connection.execute(
        'INSERT INTO medicine_schedules (medicine_id, time_of_day) VALUES (?, ?)',
        [medicineId, timeSql]
      );
      await connection.execute(
        `INSERT INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status)
         VALUES (?, ?, TIMESTAMP(CURDATE(), ?), 'Pending')`,
        [req.user.care_space_id, schedRes.insertId, timeSql]
      );
    }

    await connection.commit();
    res.json({ success: true, id: medicineId, schedules: normalizedTimes });
  } catch (err) {
    try { await connection.rollback(); } catch (_) {}
    console.error('[POST /medicines Error]:', err);
    res.status(500).json({ error: 'Internal error' });
  } finally {
    connection.release();
  }
});

router.delete('/:id', auth, requireRole(['Caregiver', 'Admin']), requireOwned('medicines'), async (req, res) => {
  try {
    await pool.execute('DELETE FROM medicines WHERE id = ?', [req.row.id]);
    res.json({ success: true });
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
    // Generate today's missing schedule logs & escalate missed doses
    await ensureTodayMedicineLogs(req.user.care_space_id, targetElderlyId);
    await autoEscalateMissedDoses(req.user.care_space_id, targetElderlyId);

    const [logs] = await pool.execute(`
      SELECT ml.*, m.name as medicine_name, m.dosage, TIME_FORMAT(ms.time_of_day, '%H:%i') as time_of_day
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

module.exports = { router, autoEscalateMissedDoses, ensureTodayMedicineLogs };
