const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const { parseTzOffset } = require('../utils/timeUtils');
const { MOODS, localDate, shiftDate, latestPerDay, recordMood, moodReply } = require('../utils/mood');

const router = express.Router();

/**
 * Which elderly person a request is about: the person themself, or for family,
 * doctors and admins an elderly member of their care space (?elderly_id=, else
 * the first one). Returns null when there is none they may see.
 */
async function resolveElderly(req) {
  if (req.user.role === 'Elderly') return { id: req.user.id };
  const wanted = parseInt(req.query.elderly_id, 10);
  const [rows] = await pool.execute(
    `SELECT u.id, u.first_name, u.last_name FROM care_space_members m JOIN users u ON m.user_id = u.id
     WHERE m.care_space_id = ? AND u.role = 'Elderly' ORDER BY u.id ASC`,
    [req.user.care_space_id]
  );
  if (rows.length === 0) return null;
  const match = Number.isFinite(wanted) ? rows.find(r => Number(r.id) === wanted) : rows[0];
  return match ? { id: Number(match.id) } : null;
}

// POST /api/moods  { mood: good|okay|low, note?, tz_offset_minutes?, lang? }
// Only the elderly person reports their own mood.
router.post('/', auth, async (req, res) => {
  if (req.user.role !== 'Elderly') {
    return res.status(403).json({ error: 'Only the elderly person can check in their own mood.' });
  }
  const { mood, note, tz_offset_minutes, lang = 'bn' } = req.body || {};
  if (!MOODS.includes(mood)) return res.status(400).json({ error: 'mood must be good, okay or low' });
  if (note !== undefined && note !== null && typeof note !== 'string') {
    return res.status(400).json({ error: 'note must be text' });
  }
  if (!req.user.care_space_id) return res.status(409).json({ error: 'Join a care space first.' });
  const tz = parseTzOffset(tz_offset_minutes, 360);
  try {
    const result = await recordMood({
      careSpaceId: req.user.care_space_id,
      elderlyId: req.user.id,
      mood,
      note,
      source: 'checkin',
      tzOffsetMinutes: tz,
    });
    const isEn = String(lang).toLowerCase().startsWith('en');
    let contacts = [];
    if (mood === 'low') {
      // People to call, offered under a low-mood reply.
      const [cg] = await pool.execute(
        `SELECT u.first_name, u.last_name, u.phone FROM care_space_members m JOIN users u ON m.user_id = u.id
         WHERE m.care_space_id = ? AND u.role = 'Caregiver' AND u.phone IS NOT NULL AND u.phone <> '' ORDER BY u.id ASC LIMIT 2`,
        [req.user.care_space_id]
      );
      contacts = cg.map(c => ({ name: `${c.first_name || ''} ${c.last_name || ''}`.trim(), phone: c.phone }));
    }
    res.status(201).json({
      success: true,
      id: result.id,
      mood,
      local_date: localDate(tz),
      reply: moodReply(mood, isEn),
      contacts,
      caregivers_alerted: result.alerted,
    });
  } catch (err) {
    console.error('[POST /moods]', err);
    res.status(500).json({ error: 'Could not save the mood' });
  }
});

// GET /api/moods/today?tz_offset_minutes=  (elderly person: was today's check-in done?)
router.get('/today', auth, async (req, res) => {
  if (req.user.role !== 'Elderly') return res.status(403).json({ error: 'Forbidden' });
  const today = localDate(parseTzOffset(req.query.tz_offset_minutes, 360));
  try {
    const [rows] = await pool.execute(
      `SELECT mood FROM mood_checkins WHERE care_space_id = ? AND elderly_id = ? AND local_date = ? AND source = 'checkin'
       ORDER BY id DESC LIMIT 1`,
      [req.user.care_space_id, req.user.id, today]
    );
    res.json({ checked_in: rows.length > 0, mood: rows[0]?.mood || null, local_date: today });
  } catch (err) {
    console.error('[GET /moods/today]', err);
    res.status(500).json({ error: 'Could not read today\'s mood' });
  }
});

// GET /api/moods?elderly_id=&days=7|30&tz_offset_minutes=
// One entry per day (the day's latest mood, or null), totals and the latest check-in.
router.get('/', auth, async (req, res) => {
  const days = Math.max(1, Math.min(60, parseInt(req.query.days, 10) || 7));
  const tz = parseTzOffset(req.query.tz_offset_minutes, 360);
  try {
    const elderly = await resolveElderly(req);
    if (!elderly) return res.status(404).json({ error: 'No elderly member found' });
    const today = localDate(tz);
    const since = shiftDate(today, -(days - 1));
    const [rows] = await pool.execute(
      `SELECT id, mood, note, source, DATE_FORMAT(local_date, '%Y-%m-%d') AS local_date, created_at
       FROM mood_checkins WHERE care_space_id = ? AND elderly_id = ? AND local_date >= ? ORDER BY id ASC`,
      [req.user.care_space_id, elderly.id, since]
    );
    const perDay = latestPerDay(rows);
    const series = [];
    const totals = { good: 0, okay: 0, low: 0 };
    for (let i = 0; i < days; i++) {
      const date = shiftDate(since, i);
      const day = perDay.get(date);
      series.push({ date, mood: day ? day.mood : null });
      if (day) totals[day.mood] += 1;
    }
    // Low days in a row up to today, for "low for N days" on the caregiver screen.
    let lowStreak = 0;
    for (let i = series.length - 1; i >= 0 && series[i].mood === 'low'; i--) lowStreak++;
    const [u] = await pool.execute('SELECT first_name, last_name FROM users WHERE id = ? LIMIT 1', [elderly.id]);
    const latest = rows.length ? rows[rows.length - 1] : null;
    res.json({
      elderly: { id: elderly.id, name: u.length ? `${u[0].first_name || ''} ${u[0].last_name || ''}`.trim() : '' },
      days: series,
      totals,
      low_streak: lowStreak,
      latest: latest ? { mood: latest.mood, note: latest.note, source: latest.source, date: latest.local_date } : null,
    });
  } catch (err) {
    console.error('[GET /moods]', err);
    res.status(500).json({ error: 'Could not read moods' });
  }
});

module.exports = router;
