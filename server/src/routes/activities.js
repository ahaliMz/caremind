// What keeps the elderly person active: brain exercises are recorded here, and
// the family sees how often the calm space, old stories and brain exercises
// were used.
const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const { parseTzOffset } = require('../utils/timeUtils');
const { localDate, shiftDate } = require('../utils/mood');
const { resolveElderly } = require('../utils/resolveElderly');

const router = express.Router();

const MAX_QUESTIONS = 50;
const MAX_SECONDS = 2 * 60 * 60;

// POST /api/activities/brain { total, correct, seconds }
router.post('/brain', auth, async (req, res) => {
  if (req.user.role !== 'Elderly') {
    return res.status(403).json({ error: 'Only the elderly person does brain exercises.' });
  }
  if (!req.user.care_space_id) return res.status(409).json({ error: 'Join a care space first.' });
  const total = Number(req.body?.total);
  const correct = Number(req.body?.correct);
  const seconds = Number(req.body?.seconds);
  if (!Number.isInteger(total) || total < 1 || total > MAX_QUESTIONS
    || !Number.isInteger(correct) || correct < 0 || correct > total
    || !Number.isInteger(seconds) || seconds < 0 || seconds > MAX_SECONDS) {
    return res.status(400).json({ error: 'total (1-50), correct (0-total) and seconds (0-7200) are required' });
  }
  try {
    const [ins] = await pool.execute(
      'INSERT INTO brain_sessions (care_space_id, elderly_id, total, correct, seconds) VALUES (?, ?, ?, ?, ?)',
      [req.user.care_space_id, req.user.id, total, correct, seconds]
    );
    res.status(201).json({ success: true, id: ins.insertId });
  } catch (err) {
    console.error('[POST /activities/brain]', err);
    res.status(500).json({ error: 'Could not save the exercise' });
  }
});

// GET /api/activities?elderly_id=&days=7|30&tz_offset_minutes=
// On how many of the last days each activity was used (the person's own days).
router.get('/', auth, async (req, res) => {
  const days = Math.max(1, Math.min(60, parseInt(req.query.days, 10) || 7));
  const tz = parseTzOffset(req.query.tz_offset_minutes, 360);
  try {
    const elderly = await resolveElderly(req);
    if (!elderly) return res.status(404).json({ error: 'No elderly member found' });
    const since = shiftDate(localDate(tz), -(days - 1));
    const day = "DATE_FORMAT(DATE_ADD(created_at, INTERVAL ? MINUTE), '%Y-%m-%d')";
    const person = [req.user.care_space_id, elderly.id];
    const [[calm]] = await pool.execute(
      `SELECT COUNT(DISTINCT ${day}) AS days, COUNT(*) AS sessions FROM calm_sessions
       WHERE care_space_id = ? AND elderly_id = ? AND ${day} >= ?`,
      [tz, ...person, tz, since]
    );
    // A chat answered by the reminiscence talk, whatever the person said in it.
    const [[stories]] = await pool.execute(
      `SELECT COUNT(DISTINCT ${day}) AS days FROM ai_questions
       WHERE care_space_id = ? AND user_id = ? AND ${day} >= ? AND intent = 'awaiting_reminiscence_reply'`,
      [tz, ...person, tz, since]
    );
    const [[brain]] = await pool.execute(
      `SELECT COUNT(DISTINCT ${day}) AS days, COUNT(*) AS sessions,
              COALESCE(SUM(correct), 0) AS correct, COALESCE(SUM(total), 0) AS total
       FROM brain_sessions WHERE care_space_id = ? AND elderly_id = ? AND ${day} >= ?`,
      [tz, ...person, tz, since]
    );
    res.json({
      days,
      calm: { days: Number(calm.days), sessions: Number(calm.sessions) },
      stories: { days: Number(stories.days) },
      brain: {
        days: Number(brain.days),
        sessions: Number(brain.sessions),
        correct: Number(brain.correct),
        total: Number(brain.total),
      },
    });
  } catch (err) {
    console.error('[GET /activities]', err);
    res.status(500).json({ error: 'Could not read activities' });
  }
});

module.exports = router;
