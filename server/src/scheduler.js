const pool = require('./db');
const { autoEscalateMissedDoses, closeStalePendingDoses, ensureTodayMedicineLogs } = require('./routes/medicines');
const { sendReminderDueToElderly } = require('./firebase');

/**
 * Parses "09:30", "09:30 AM", "9:30 PM", "21:15" into { hour, minute }
 */
function parseTimeOfDay(raw) {
  if (!raw) return null;
  const str = String(raw).trim().toUpperCase();
  const match = str.match(/^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$/);
  if (!match) return null;

  let hour = parseInt(match[1], 10);
  const minute = parseInt(match[2], 10);
  const ampm = match[3];

  if (ampm === 'PM' && hour < 12) hour += 12;
  if (ampm === 'AM' && hour === 12) hour = 0;

  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return { hour, minute };
}

/**
 * Computes shifted UTC Date representing user's local wall-clock time
 */
function getLocalShiftedDate(offsetMinutes = 360) {
  const safeOffset = Number.isFinite(Number(offsetMinutes)) ? Number(offsetMinutes) : 360;
  return new Date(Date.now() + safeOffset * 60 * 1000);
}

async function processDueHealthReminders() {
  try {
    const [reminders] = await pool.execute(
      `SELECT id, care_space_id, title, time_of_day, repeat_type, elderly_id, tz_offset_minutes, last_triggered_date, created_at
       FROM care_space_reminders
       WHERE is_active = TRUE`
    );

    for (const r of reminders) {
      const parsed = parseTimeOfDay(r.time_of_day);
      if (!parsed) continue;

      const offset = r.tz_offset_minutes ?? 360;
      const localNow = getLocalShiftedDate(offset);
      const localDate = localNow.toISOString().split('T')[0];

      if (r.last_triggered_date === localDate) continue;

      if (r.repeat_type === 'weekly' && r.created_at) {
        const createdLocal = new Date(new Date(r.created_at).getTime() + offset * 60 * 1000);
        if (createdLocal.getUTCDay() !== localNow.getUTCDay()) {
          continue;
        }
      }

      const currentMinutes = localNow.getUTCHours() * 60 + localNow.getUTCMinutes();
      const targetMinutes = parsed.hour * 60 + parsed.minute;

      // Fire if we are within [targetMinutes, targetMinutes + 2]
      if (currentMinutes >= targetMinutes && currentMinutes <= targetMinutes + 2) {
        const newActive = r.repeat_type === 'once' ? 0 : 1;
        await pool.execute(
          'UPDATE care_space_reminders SET last_triggered_date = ?, is_active = ? WHERE id = ?',
          [localDate, newActive, r.id]
        );

        await sendReminderDueToElderly(r.care_space_id, r.elderly_id, {
          type: 'HEALTH_REMINDER_DUE',
          title: '⏰ স্বাস্থ্য রিমাইন্ডার (Health Reminder)',
          body: r.title,
          channelId: 'caremind_reminders_channel_v2',
          data: {
            reminder_id: r.id,
            title: r.title,
            time_of_day: r.time_of_day,
          },
        });
      }
    }
  } catch (err) {
    console.warn('[Scheduler Health Reminders Error]:', err.message);
  }
}

async function processDueMedicineReminders() {
  try {
    // Generate today's pending medicine logs across all active spaces first
    const [allSpaces] = await pool.execute('SELECT DISTINCT care_space_id FROM medicines');
    for (const s of allSpaces) {
      await ensureTodayMedicineLogs(s.care_space_id, null);
    }

    const [dueLogs] = await pool.execute(
      `SELECT ml.id, ml.care_space_id, m.elderly_id, m.name as medicine_name, m.dosage
       FROM medicine_logs ml
       JOIN medicine_schedules ms ON ml.schedule_id = ms.id
       JOIN medicines m ON ms.medicine_id = m.id
       WHERE ml.status = 'Pending'
         AND (ml.reminder_sent IS NULL OR ml.reminder_sent = 0)
         AND ml.scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 24 HOUR)
         AND TIMESTAMPDIFF(MINUTE, ml.scheduled_for, UTC_TIMESTAMP()) BETWEEN 0 AND 2`
    );

    for (const log of dueLogs) {
      await pool.execute('UPDATE medicine_logs SET reminder_sent = 1 WHERE id = ?', [log.id]);
      await sendReminderDueToElderly(log.care_space_id, log.elderly_id, {
        type: 'MEDICINE_REMINDER_DUE',
        title: `💊 ওষুধ খাবার সময়: ${log.medicine_name}`,
        body: `দয়া করে আপনার নির্ধারিত ডোজ (${log.dosage || '১টি'}) গ্রহণ করুন।`,
        channelId: 'caremind_medicines_channel_v2',
        data: {
          log_id: log.id,
          medicine_name: log.medicine_name,
        },
      });
    }
  } catch (err) {
    console.warn('[Scheduler Medicine Reminders Error]:', err.message);
  }
}

async function processMissedDosesAcrossSpaces() {
  try {
    const [spaces] = await pool.execute(
      `SELECT DISTINCT care_space_id
       FROM medicine_logs
       WHERE status = 'Pending'
         AND scheduled_for < DATE_SUB(UTC_TIMESTAMP(), INTERVAL 45 MINUTE)
         AND scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 24 HOUR)`
    );

    for (const row of spaces) {
      await autoEscalateMissedDoses(row.care_space_id, null);
    }
  } catch (err) {
    console.warn('[Scheduler Missed Dose Error]:', err.message);
  }
}

let schedulerInterval = null;

function startBackgroundScheduler() {
  if (schedulerInterval) return;

  const runTick = async () => {
    await processDueHealthReminders();
    await processDueMedicineReminders();
    await processMissedDosesAcrossSpaces();
    await closeStalePendingDoses();
  };

  // Run once shortly after startup, then every 60 seconds
  setTimeout(runTick, 10000);
  schedulerInterval = setInterval(runTick, 60 * 1000);
  console.log('[Scheduler] Background reminder & missed-dose scheduler started (60s interval).');
}

module.exports = { startBackgroundScheduler };
