const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const { parseTzOffset, getLocalDayBounds } = require('../utils/timeUtils');

const router = express.Router();

/** The same facts as the Bangla summary, for the app in English. */
function englishSummary({ name, totalDoses, takenDoses, lateDoses, missedDoses, topics, sosCount, memoryCount }) {
  const count = (n, one, many) => `${n} ${Number(n) === 1 ? one : many}`;
  const out = [];
  if (totalDoses === 0) out.push('No medicine was scheduled for today.');
  else if (takenDoses === totalDoses && lateDoses === 0) out.push(`${name} took all ${count(totalDoses, 'dose', 'doses')} on time today.`);
  else {
    out.push(`${takenDoses} of ${count(totalDoses, 'dose', 'doses')} taken today.`);
    if (lateDoses > 0) out.push(`${count(lateDoses, 'was', 'were')} taken late.`);
    if (missedDoses > 0) out.push(`${count(missedDoses, 'was', 'were')} missed.`);
  }
  if (topics.length > 0) out.push(`Repeated questions about ${topics.map(t => `"${t}"`).join(', ')} raised a confusion alert.`);
  if (sosCount > 0) out.push(`${count(sosCount, 'SOS alert was', 'SOS alerts were')} sent today.`);
  if (memoryCount > 0) out.push(`${count(memoryCount, 'new memory was', 'new memories were')} saved.`);
  return out.join(' ');
}

async function generateSummaryForElderly(careSpaceId, elderlyId, tzOffsetMinutes = 360) {
  const { localDateStr, startUtcSql, endUtcSql } = getLocalDayBounds(tzOffsetMinutes);

  // 1. Fetch elderly user details
  const [userRows] = await pool.execute(
    'SELECT first_name FROM users WHERE id = ?',
    [elderlyId]
  );
  const elderlyName = (userRows[0] && userRows[0].first_name) || 'প্রবীণ সদস্য';

  // 2. Fetch today's medicine logs (local calendar bounds in UTC)
  const [logs] = await pool.execute(`
    SELECT ml.status, ml.scheduled_for, ml.action_time, m.name as medicine_name
    FROM medicine_logs ml
    JOIN medicine_schedules ms ON ml.schedule_id = ms.id
    JOIN medicines m ON ms.medicine_id = m.id
    WHERE ml.care_space_id = ? AND m.elderly_id = ?
      AND ml.scheduled_for >= ? AND ml.scheduled_for < ?
  `, [careSpaceId, elderlyId, startUtcSql, endUtcSql]);

  const totalDoses = logs.length;
  const takenDoses = logs.filter(l => l.status === 'Taken' || l.status === 'Taken Late').length;
  const lateDoses = logs.filter(l => l.status === 'Taken Late').length;
  const missedDoses = logs.filter(l => l.status === 'Missed').length;

  // 3. Fetch today's confusion events
  const [confusions] = await pool.execute(`
    SELECT topic_name, question_count
    FROM confusion_events
    WHERE care_space_id = ? AND elderly_id = ?
      AND created_at >= ? AND created_at < ?
  `, [careSpaceId, elderlyId, startUtcSql, endUtcSql]);
  const confusionCount = confusions.length;

  // 4. Fetch today's SOS alerts scoped to this elderly member
  const [alerts] = await pool.execute(`
    SELECT COUNT(*) as count
    FROM emergency_alerts
    WHERE care_space_id = ? AND triggered_by = ?
      AND created_at >= ? AND created_at < ?
  `, [careSpaceId, elderlyId, startUtcSql, endUtcSql]);
  const sosCount = alerts[0].count;

  // 5. Fetch today's new memories (created by elderly OR attributed to them by caregiver)
  const [memories] = await pool.execute(`
    SELECT COUNT(*) as count
    FROM memories
    WHERE care_space_id = ? AND COALESCE(elderly_id, created_by) = ?
      AND created_at >= ? AND created_at < ?
  `, [careSpaceId, elderlyId, startUtcSql, endUtcSql]);
  const memoryCount = memories[0].count;

  // 6. Template NLG (Bangla) - Zero Hallucination, completely grounded in DB records
  const sentences = [];

  // Medicine sentence
  if (totalDoses > 0) {
    if (takenDoses === totalDoses && lateDoses === 0) {
      sentences.push(`আজকে ${elderlyName}-এর নির্ধারিত ${totalDoses}টি ওষুধের সবকটি সময়মতো সম্পন্ন হয়েছে।`);
    } else {
      sentences.push(`আজকে ${totalDoses}টি ওষুধের মধ্যে ${takenDoses}টি সম্পন্ন হয়েছে।`);
      if (lateDoses > 0) {
        sentences.push(`এর মধ্যে ${lateDoses}টি ওষুধ নির্ধারিত সময়ের দেরিতে গ্রহণ করা হয়েছে।`);
      }
      if (missedDoses > 0) {
        sentences.push(`${missedDoses}টি ওষুধ মিস হয়েছে।`);
      }
    }
  } else {
    sentences.push(`আজকের জন্য কোনো ওষুধের শিডিউল নির্ধারিত ছিল না।`);
  }

  // Confusion sentence
  if (confusionCount > 0) {
    const topics = confusions.map(c => `"${c.topic_name}"`).join(', ');
    sentences.push(`আজ ${topics} নিয়ে বারবার প্রশ্ন করায় বিভ্রান্তির অ্যালার্ট রেকর্ড করা হয়েছে।`);
  }

  // SOS sentence
  if (sosCount > 0) {
    sentences.push(`আজকে ${sosCount}টি জরুরি SOS অ্যালার্ট ট্রিগার হয়েছিল।`);
  }

  // Memories sentence
  if (memoryCount > 0) {
    sentences.push(`আজ নতুন ${memoryCount}টি স্মৃতি মেমোরি ব্যাংকে সংরক্ষিত হয়েছে।`);
  }

  const summaryText = sentences.join(' ');
  const summaryTextEn = englishSummary({
    name: elderlyName, totalDoses, takenDoses, lateDoses, missedDoses,
    topics: confusions.map(c => c.topic_name), sosCount, memoryCount,
  });

  // 7. Store / Update in daily_summaries table (using local calendar date)
  await pool.execute(`
    INSERT INTO daily_summaries (care_space_id, elderly_id, summary_date, summary_text, doses_taken, doses_total, doses_late, confusion_count, sos_count)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE 
      summary_text = VALUES(summary_text),
      doses_taken = VALUES(doses_taken),
      doses_total = VALUES(doses_total),
      doses_late = VALUES(doses_late),
      confusion_count = VALUES(confusion_count),
      sos_count = VALUES(sos_count),
      updated_at = NOW()
  `, [careSpaceId, elderlyId, localDateStr, summaryText, takenDoses, totalDoses, lateDoses, confusionCount, sosCount]);

  return {
    care_space_id: careSpaceId,
    elderly_id: elderlyId,
    summary_date: localDateStr,
    summary_text: summaryText,
    summary_text_en: summaryTextEn,
    doses_taken: takenDoses,
    doses_total: totalDoses,
    doses_late: lateDoses,
    confusion_count: confusionCount,
    sos_count: sosCount
  };
}

// GET /api/summaries/today
router.get('/today', auth, async (req, res) => {
  const careSpaceId = req.user.care_space_id;
  const tzOffset = parseTzOffset(req.query.tz_offset_minutes, 360);
  try {
    // Find target elderly in this care space
    let targetElderlyId = req.user.id;
    if (req.user.role !== 'Elderly') {
      if (req.query.elderly_id) {
        const parsedId = parseInt(req.query.elderly_id, 10);
        if (!Number.isFinite(parsedId)) {
          return res.status(400).json({ error: 'Invalid elderly_id' });
        }
        const [memberCheck] = await pool.execute(
          `SELECT u.id FROM care_space_members m
           JOIN users u ON m.user_id = u.id
           WHERE m.care_space_id = ? AND u.id = ? AND u.role = 'Elderly'`,
          [careSpaceId, parsedId]
        );
        if (memberCheck.length === 0) {
          return res.status(403).json({ error: 'Elderly member does not belong to your care space' });
        }
        targetElderlyId = parsedId;
      } else {
        const [members] = await pool.execute(`
          SELECT u.id FROM care_space_members m
          JOIN users u ON m.user_id = u.id
          WHERE m.care_space_id = ? AND u.role = 'Elderly' LIMIT 1
        `, [careSpaceId]);
        if (members.length > 0) {
          targetElderlyId = members[0].id;
        }
      }
    }

    // Always compute fresh summary so doses/alerts/memories updated moments ago are reflected immediately
    const freshSummary = await generateSummaryForElderly(careSpaceId, targetElderlyId, tzOffset);
    res.json({ success: true, summary: freshSummary });
  } catch (err) {
    console.error('[Summary Route Error]:', err);
    res.status(500).json({ error: 'Internal error generating summary' });
  }
});

// POST /api/cron/daily-summary
router.post('/cron/daily-summary', async (req, res) => {
  // The response contains every patient's summary, so the endpoint stays closed unless a
  // real secret is configured. Secrets in the query string are not accepted (they get logged).
  const expectedSecret = process.env.CRON_SECRET;
  if (!expectedSecret || expectedSecret.length < 16) {
    return res.status(503).json({ error: 'Cron endpoint disabled: CRON_SECRET is not configured' });
  }
  const provided = String(req.headers['x-cron-secret'] || '');
  const bearer = String(req.headers.authorization || '').replace(/^Bearer\s+/i, '');
  const crypto = require('crypto');
  const safeEq = (a, b) => a.length === b.length && crypto.timingSafeEqual(Buffer.from(a), Buffer.from(b));
  if (!safeEq(provided, expectedSecret) && !safeEq(bearer, expectedSecret)) {
    return res.status(401).json({ error: 'Unauthorized cron request' });
  }

  try {
    // Generate for all care space elderly members
    const [elderlyMembers] = await pool.execute(`
      SELECT m.care_space_id, u.id as elderly_id
      FROM care_space_members m
      JOIN users u ON m.user_id = u.id
      WHERE u.role = 'Elderly'
    `);

    const results = [];
    for (const mem of elderlyMembers) {
      const s = await generateSummaryForElderly(mem.care_space_id, mem.elderly_id);
      results.push(s);
    }

    res.json({ success: true, count: results.length, summaries: results });
  } catch (err) {
    console.error('[Cron Summary Error]:', err);
    res.status(500).json({ error: 'Failed executing daily summary cron' });
  }
});

module.exports = router;
module.exports.englishSummary = englishSummary;
module.exports.generateSummaryForElderly = generateSummaryForElderly;
