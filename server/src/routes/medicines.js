const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');
const requireOwned = require('../middleware/requireOwned');
const { sendAlertPushToCaregivers, sendReminderSyncToElderly } = require('../firebase');
const { parseTzOffset, getLocalDayBounds, toUtcDateTimeSql } = require('../utils/timeUtils');

const router = express.Router();

// A dose may still be logged if its time passed less than this long before the schedule
// was created (e.g. caregiver adds the 9:00 dose at 9:10 and the patient takes it now).
const NEW_SCHEDULE_GRACE_SECONDS = 30 * 60;

function isBeforeScheduleCreated(scheduledForUtcSql, createdEpochSeconds) {
  const created = Number(createdEpochSeconds);
  if (!Number.isFinite(created) || created <= 0) return false;
  const scheduledEpoch = Date.parse(`${String(scheduledForUtcSql).replace(' ', 'T')}Z`) / 1000;
  return scheduledEpoch < created - NEW_SCHEDULE_GRACE_SECONDS;
}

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
 * Ensures every medicine_schedule for a care space / elderly has a medicine_logs row for today (in local timezone)
 */
async function ensureTodayMedicineLogs(careSpaceId, targetElderlyId = null, overrideTzOffset = null) {
  try {
    let query = `
      SELECT ms.id as schedule_id, ms.time_of_day, m.care_space_id, m.elderly_id,
             COALESCE(m.tz_offset_minutes, 360) as tz_offset_minutes,
             UNIX_TIMESTAMP(ms.created_at) as sched_created_epoch
      FROM medicine_schedules ms
      JOIN medicines m ON ms.medicine_id = m.id
      WHERE m.care_space_id = ?
    `;
    const params = [careSpaceId];
    if (targetElderlyId) {
      query += ` AND m.elderly_id = ?`;
      params.push(targetElderlyId);
    }

    const [schedules] = await pool.execute(query, params);
    if (schedules.length === 0) return;

    const [recentLogs] = await pool.execute(
      `SELECT schedule_id, DATE_FORMAT(scheduled_for, '%Y-%m-%d %H:%i:%s') as scheduled_str
       FROM medicine_logs
       WHERE care_space_id = ?
         AND scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 36 HOUR)`,
      [careSpaceId]
    );

    for (const row of schedules) {
      const tz = overrideTzOffset !== null ? overrideTzOffset : parseTzOffset(row.tz_offset_minutes, 360);
      const bounds = getLocalDayBounds(tz);
      const exists = recentLogs.some(
        l => l.schedule_id === row.schedule_id &&
             l.scheduled_str >= bounds.startUtcSql &&
             l.scheduled_str < bounds.endUtcSql
      );
      if (!exists) {
        const scheduledForUtc = toUtcDateTimeSql(bounds.localDateStr, row.time_of_day, tz);
        // A dose whose time had already passed when the schedule was created was never
        // expected to be taken today; creating it would instantly raise a false "missed" alert.
        if (isBeforeScheduleCreated(scheduledForUtc, row.sched_created_epoch)) continue;
        await pool.execute(
          `INSERT IGNORE INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status)
           VALUES (?, ?, ?, 'Pending')`,
          [row.care_space_id, row.schedule_id, scheduledForUtc]
        );
      }
    }
  } catch (err) {
    console.warn('[Ensure Today Med Logs Error]:', err.message);
  }
}

router.post('/', auth, requireRole(['Elderly', 'Caregiver', 'Admin']), async (req, res) => {
  const { name, dosage, instructions, elderly_id, schedule_times, time_of_day, tz_offset_minutes } = req.body;
  const resolvedElderlyId = req.user.role === 'Elderly' ? req.user.id : elderly_id;
  if (!name || !resolvedElderlyId) return res.status(400).json({ error: 'name and elderly_id required' });

  const parsedElderlyId = parseInt(resolvedElderlyId, 10);
  if (!Number.isFinite(parsedElderlyId)) {
    return res.status(400).json({ error: 'Valid elderly_id required' });
  }
  const tzOffset = parseTzOffset(tz_offset_minutes, 360);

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
      'INSERT INTO medicines (care_space_id, elderly_id, name, dosage, instructions, tz_offset_minutes) VALUES (?, ?, ?, ?, ?, ?)',
      [req.user.care_space_id, parsedElderlyId, String(name).trim(), dosage || '', instructions || '', tzOffset]
    );
    const medicineId = result.insertId;
    const { localDateStr } = getLocalDayBounds(tzOffset);

    const createdSchedules = [];
    const nowEpoch = Date.now() / 1000;
    for (const timeSql of normalizedTimes) {
      const [schedRes] = await connection.execute(
        'INSERT INTO medicine_schedules (medicine_id, time_of_day) VALUES (?, ?)',
        [medicineId, timeSql]
      );
      const scheduledForUtc = toUtcDateTimeSql(localDateStr, timeSql, tzOffset);
      let logId = null;
      if (!isBeforeScheduleCreated(scheduledForUtc, nowEpoch)) {
        const [logRes] = await connection.execute(
          `INSERT IGNORE INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status)
           VALUES (?, ?, ?, 'Pending')`,
          [req.user.care_space_id, schedRes.insertId, scheduledForUtc]
        );
        logId = logRes.insertId || null;
      }
      createdSchedules.push({
        schedule_id: schedRes.insertId,
        log_id: logId,
        time_of_day: timeSql.slice(0, 5),
      });
    }

    await connection.commit();

    // Sync newly scheduled medicine alarms silently to Elderly device(s)
    sendReminderSyncToElderly(req.user.care_space_id, parsedElderlyId, {
      action: 'MEDICINE_ADD',
      medicine_id: medicineId,
      medicine_name: String(name).trim(),
      dosage: dosage || '',
      schedules: JSON.stringify(createdSchedules),
    }).catch(() => {});

    res.json({ success: true, id: medicineId, schedules: normalizedTimes, created_schedules: createdSchedules });
  } catch (err) {
    try { await connection.rollback(); } catch (_) {}
    console.error('[POST /medicines Error]:', err);
    res.status(500).json({ error: 'Internal error' });
  } finally {
    connection.release();
  }
});

router.patch('/:id', auth, requireRole(['Elderly', 'Caregiver', 'Admin']), requireOwned('medicines'), async (req, res) => {
  if (req.user.role === 'Elderly' && req.row.elderly_id && req.row.elderly_id !== req.user.id) {
    return res.status(403).json({ error: 'Forbidden' });
  }

  const { name, dosage, instructions, time_of_day, schedule_id, tz_offset_minutes } = req.body;
  const cleanName = name !== undefined ? String(name).trim() : req.row.name;
  const cleanDosage = dosage !== undefined ? String(dosage).trim() : (req.row.dosage || '');
  const cleanInstructions = instructions !== undefined ? String(instructions).trim() : (req.row.instructions || '');

  if (!cleanName) {
    return res.status(400).json({ error: 'Medicine name cannot be empty' });
  }

  let normalizedTimeSql = null;
  if (time_of_day !== undefined && String(time_of_day).trim()) {
    const match = String(time_of_day).trim().match(/^(\d{1,2}):(\d{2})(?::\d{2})?(?:\s*(AM|PM))?$/i);
    if (match) {
      let h = parseInt(match[1], 10);
      const m = parseInt(match[2], 10);
      const ampm = match[3] ? match[3].toUpperCase() : null;
      if (ampm === 'PM' && h < 12) h += 12;
      if (ampm === 'AM' && h === 12) h = 0;
      if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
        normalizedTimeSql = `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:00`;
      }
    }
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    await connection.execute(
      'UPDATE medicines SET name = ?, dosage = ?, instructions = ? WHERE id = ?',
      [cleanName, cleanDosage, cleanInstructions, req.row.id]
    );

    let updatedScheduleId = schedule_id ? parseInt(schedule_id, 10) : null;
    if (normalizedTimeSql) {
      if (!updatedScheduleId) {
        const [schedRows] = await connection.execute(
          'SELECT id FROM medicine_schedules WHERE medicine_id = ? ORDER BY id ASC LIMIT 1',
          [req.row.id]
        );
        if (schedRows.length > 0) updatedScheduleId = schedRows[0].id;
      }

      if (updatedScheduleId) {
        await connection.execute(
          'UPDATE medicine_schedules SET time_of_day = ? WHERE id = ? AND medicine_id = ?',
          [normalizedTimeSql, updatedScheduleId, req.row.id]
        );
        const tzOffset = parseTzOffset(tz_offset_minutes !== undefined ? tz_offset_minutes : req.row.tz_offset_minutes, 360);
        const { localDateStr, startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
        const newScheduledForUtc = toUtcDateTimeSql(localDateStr, normalizedTimeSql, tzOffset);
        await connection.execute(
          `UPDATE medicine_logs SET scheduled_for = ?
           WHERE schedule_id = ? AND status = 'Pending' AND scheduled_for >= ? AND scheduled_for < ?`,
          [newScheduledForUtc, updatedScheduleId, startUtcSql, endUtcSql]
        );
      }
    }

    const [scheds] = await connection.execute(
      `SELECT id as schedule_id, TIME_FORMAT(time_of_day, '%H:%i') as time_of_day FROM medicine_schedules WHERE medicine_id = ?`,
      [req.row.id]
    );

    await connection.commit();

    sendReminderSyncToElderly(req.user.care_space_id, req.row.elderly_id || null, {
      action: 'MEDICINE_ADD',
      medicine_id: req.row.id,
      medicine_name: cleanName,
      dosage: cleanDosage,
      schedules: JSON.stringify(scheds),
    }).catch(() => {});

    res.json({
      success: true,
      medicine: { id: req.row.id, name: cleanName, dosage: cleanDosage, instructions: cleanInstructions },
      schedules: scheds,
    });
  } catch (err) {
    try { await connection.rollback(); } catch (_) {}
    console.error('[PATCH /medicines Error]:', err);
    res.status(500).json({ error: 'Internal error' });
  } finally {
    connection.release();
  }
});

router.delete('/:id', auth, requireRole(['Elderly', 'Caregiver', 'Admin']), requireOwned('medicines'), async (req, res) => {
  if (req.user.role === 'Elderly' && req.row.elderly_id && req.row.elderly_id !== req.user.id) {
    return res.status(403).json({ error: 'Forbidden' });
  }
  try {
    const [schedsToCancel] = await pool.execute(
      'SELECT id as schedule_id FROM medicine_schedules WHERE medicine_id = ?',
      [req.row.id]
    );
    await pool.execute('DELETE FROM medicines WHERE id = ?', [req.row.id]);

    if (schedsToCancel.length > 0) {
      sendReminderSyncToElderly(req.user.care_space_id, req.row.elderly_id || null, {
        action: 'MEDICINE_CANCEL',
        schedule_ids: JSON.stringify(schedsToCancel.map(r => r.schedule_id)),
      }).catch(() => {});
    }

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
        AND ml.scheduled_for < DATE_SUB(UTC_TIMESTAMP(), INTERVAL 45 MINUTE)
        AND ml.scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 24 HOUR)
    `;
    const params = [careSpaceId];
    if (targetElderlyId) {
      query += ` AND m.elderly_id = ?`;
      params.push(targetElderlyId);
    }

    const [overdueLogs] = await pool.execute(query, params);
    if (overdueLogs.length === 0) return 0;

    const [caregivers] = await pool.execute(
      `SELECT m.user_id FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
      [careSpaceId]
    );

    let escalated = 0;
    for (const log of overdueLogs) {
      // Only flip rows that are STILL pending: the patient may have tapped "Taken" a moment
      // ago, and a concurrent run (scheduler + app refresh) must not alert twice.
      const [upd] = await pool.execute(
        "UPDATE medicine_logs SET status = 'Missed' WHERE id = ? AND status = 'Pending'",
        [log.id]
      );
      if (!upd.affectedRows) continue;
      escalated++;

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

    return escalated;
  } catch (err) {
    console.warn('[Auto Escalate Missed Doses Error]:', err.message);
    return 0;
  }
}

/**
 * Doses still 'Pending' more than 24 hours after their time (the server was asleep
 * when they should have been escalated) become 'Missed', so reports tell the truth.
 * Nobody is alerted: news of a dose from days ago helps no one. auto_closed keeps
 * them out of the alert centre.
 */
async function closeStalePendingDoses() {
  try {
    const [upd] = await pool.execute(
      `UPDATE medicine_logs SET status = 'Missed', auto_closed = 1
       WHERE status = 'Pending' AND scheduled_for < DATE_SUB(UTC_TIMESTAMP(), INTERVAL 24 HOUR)`
    );
    return upd.affectedRows || 0;
  } catch (err) {
    console.warn('[Close Stale Doses Error]:', err.message);
    return 0;
  }
}

router.get('/today', auth, async (req, res) => {
  let targetElderlyId = req.user.id;
  if (req.user.role !== 'Elderly') {
    // Caregivers, doctors and admins look at one elderly member of their care space.
    const requested = req.query.elderly_id ? parseInt(req.query.elderly_id, 10) : null;
    const [members] = await pool.execute(`
      SELECT u.id FROM care_space_members m
      JOIN users u ON m.user_id = u.id
      WHERE m.care_space_id = ? AND u.role = 'Elderly'
      ORDER BY u.id ASC
    `, [req.user.care_space_id]);
    if (requested && members.some(m => m.id === requested)) {
      targetElderlyId = requested;
    } else if (members.length > 0) {
      targetElderlyId = members[0].id;
    }
  }

  try {
    const tzOffset = parseTzOffset(req.query.tz_offset_minutes, 360);
    // Generate today's missing schedule logs & escalate missed doses
    await ensureTodayMedicineLogs(req.user.care_space_id, targetElderlyId, req.query.tz_offset_minutes !== undefined ? tzOffset : null);
    await autoEscalateMissedDoses(req.user.care_space_id, targetElderlyId);

    const { startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
    const [logs] = await pool.execute(`
      SELECT ml.*, ms.medicine_id, m.name as medicine_name, m.dosage, m.instructions, TIME_FORMAT(ms.time_of_day, '%H:%i') as time_of_day
      FROM medicine_logs ml
      JOIN medicine_schedules ms ON ml.schedule_id = ms.id
      JOIN medicines m ON ms.medicine_id = m.id
      WHERE ml.care_space_id = ? AND m.elderly_id = ?
        AND ml.scheduled_for >= ? AND ml.scheduled_for < ?
      ORDER BY ms.time_of_day ASC
    `, [req.user.care_space_id, targetElderlyId, startUtcSql, endUtcSql]);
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
  const { status } = req.body || {};
  if (!['Taken', 'Taken Late', 'Skipped'].includes(status)) {
    return res.status(400).json({ error: 'Invalid status' });
  }

  try {
    if (req.user.role === 'Elderly') {
      // An elderly user can only record their own doses.
      const [own] = await pool.execute(
        `SELECT m.elderly_id FROM medicine_schedules ms JOIN medicines m ON ms.medicine_id = m.id WHERE ms.id = ?`,
        [req.row.schedule_id]
      );
      if (own.length > 0 && own[0].elderly_id && own[0].elderly_id !== req.user.id) {
        return res.status(403).json({ error: 'Forbidden' });
      }
    }
    await pool.execute(
      'UPDATE medicine_logs SET status = ?, action_time = NOW(), action_by = ? WHERE id = ?',
      [status, req.user.id, req.row.id]
    );
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

module.exports = { router, autoEscalateMissedDoses, closeStalePendingDoses, ensureTodayMedicineLogs };
