// Mood check-ins: the elderly person's own "how do I feel today", from the daily
// card or from what they say to the assistant. A gentle caregiver alert goes out
// when low mood repeats.
const pool = require('../db');
const { sendAlertPushToCaregivers } = require('../firebase');

const MOODS = ['good', 'okay', 'low'];
const SOURCES = ['checkin', 'chat'];

/** Low mood on at least this many of the last LOW_WINDOW_DAYS days alerts the family. */
const LOW_DAYS_FOR_ALERT = 2;
const LOW_WINDOW_DAYS = 3;

/** YYYY-MM-DD in the person's own time zone. */
function localDate(tzOffsetMinutes, from = Date.now()) {
  return new Date(from + tzOffsetMinutes * 60000).toISOString().slice(0, 10);
}

function shiftDate(isoDate, days) {
  const d = new Date(`${isoDate}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

/** The latest mood of each day (several check-ins a day: the last one counts).
 *  Rows carry local_date as 'YYYY-MM-DD' (formatted in SQL, never a JS Date, so the
 *  server's own time zone cannot shift the day). */
function latestPerDay(rows) {
  const byDay = new Map();
  for (const r of rows) {
    const day = String(r.local_date).slice(0, 10);
    const prev = byDay.get(day);
    if (!prev || Number(r.id) > Number(prev.id)) byDay.set(day, { id: r.id, mood: r.mood });
  }
  return byDay;
}

/**
 * Saves a mood and, for low mood that keeps coming back, tells the caregivers once
 * a day. Returns { id, alerted }.
 */
async function recordMood({ careSpaceId, elderlyId, mood, note = null, source = 'checkin', tzOffsetMinutes = 360 }) {
  if (!MOODS.includes(mood)) throw new Error(`invalid mood ${mood}`);
  const today = localDate(tzOffsetMinutes);
  const cleanNote = note ? String(note).trim().slice(0, 500) || null : null;
  const [ins] = await pool.execute(
    'INSERT INTO mood_checkins (care_space_id, elderly_id, mood, note, source, local_date) VALUES (?, ?, ?, ?, ?, ?)',
    [careSpaceId, elderlyId, mood, cleanNote, SOURCES.includes(source) ? source : 'checkin', today]
  );
  let alerted = false;
  if (mood === 'low') {
    alerted = await alertIfLowRepeats({ careSpaceId, elderlyId, today, rowId: ins.insertId });
  }
  return { id: ins.insertId, alerted };
}

async function alertIfLowRepeats({ careSpaceId, elderlyId, today, rowId }) {
  const since = shiftDate(today, -(LOW_WINDOW_DAYS - 1));
  const [rows] = await pool.execute(
    `SELECT id, mood, DATE_FORMAT(local_date, '%Y-%m-%d') AS local_date, alert_sent
     FROM mood_checkins WHERE care_space_id = ? AND elderly_id = ? AND local_date >= ?`,
    [careSpaceId, elderlyId, since]
  );
  // One alert a day is enough; the family is already told.
  if (rows.some(r => Number(r.alert_sent) === 1 && r.local_date === today)) {
    return false;
  }
  const lowDays = [...latestPerDay(rows).values()].filter(d => d.mood === 'low').length;
  if (lowDays < LOW_DAYS_FOR_ALERT) return false;

  await pool.execute('UPDATE mood_checkins SET alert_sent = 1 WHERE id = ?', [rowId]);
  const [u] = await pool.execute('SELECT first_name, last_name FROM users WHERE id = ? LIMIT 1', [elderlyId]);
  const name = u.length ? `${u[0].first_name || ''} ${u[0].last_name || ''}`.trim() : 'প্রবীণ সদস্য';
  const title = '💙 মনের খোঁজ নিন';
  const body = `${name} কয়েক দিন ধরে মন খারাপের কথা বলছেন। সময় করে একটু ফোন করে খোঁজ নিন।`;
  const [caregivers] = await pool.execute(
    `SELECT m.user_id FROM care_space_members m JOIN users u ON m.user_id = u.id
     WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
    [careSpaceId]
  );
  for (const cg of caregivers) {
    await pool.execute('INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)', [cg.user_id, title, body]);
  }
  sendAlertPushToCaregivers(careSpaceId, {
    type: 'MOOD_LOW_ALERT',
    title,
    body,
    data: { elderly_id: String(elderlyId) },
  }).catch(() => {});
  return true;
}

/** What the assistant says back to a check-in. */
function moodReply(mood, isEn) {
  const replies = {
    good: {
      bn: 'শুনে খুব ভালো লাগলো! আজকের দিনটা সুন্দর কাটুক। 😊',
      en: "That's lovely to hear! I hope you have a wonderful day. 😊",
    },
    okay: {
      bn: 'ঠিক আছে। একটু হাঁটলে বা পছন্দের গান শুনলে মনটা হয়তো আরও ভালো লাগবে। কিছু লাগলে আমাকে বলবেন।',
      en: 'Alright. A short walk or a favourite song might lift your mood a little. Tell me if you need anything.',
    },
    low: {
      bn: 'আপনার মন খারাপ শুনে খারাপ লাগলো। আমি আপনার পাশেই আছি। চাইলে পরিবারের কাউকে ফোন করতে পারেন, বা আমার সাথে একটু গল্প করতে পারেন।',
      en: "I'm sorry you're feeling low. I'm right here with you. You can call someone from your family, or just talk with me for a while.",
    },
  };
  return replies[mood][isEn ? 'en' : 'bn'];
}

module.exports = { MOODS, localDate, shiftDate, latestPerDay, recordMood, moodReply, LOW_DAYS_FOR_ALERT, LOW_WINDOW_DAYS };
