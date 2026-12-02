const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const aiClient = require('../aiClient');
const { sendAlertPushToCaregivers } = require('../firebase');

const router = express.Router();

router.post('/', auth, async (req, res) => {
  const { question } = req.body;
  if (!question || typeof question !== 'string' || !question.trim()) {
    return res.status(400).json({ error: 'question is required' });
  }

  const careSpaceId = req.user.care_space_id;
  const userId = req.user.id;

  try {
    // 1. Fetch recent memories & active prompt templates
    const [memories] = await pool.execute(
      'SELECT id, raw_text, category, created_at FROM memories WHERE care_space_id = ? ORDER BY id DESC LIMIT 50',
      [careSpaceId]
    );

    let templatesMap = null;
    try {
      const [tplRows] = await pool.execute('SELECT template_key, template_text FROM ai_prompt_templates');
      if (tplRows.length > 0) {
        templatesMap = {};
        for (const t of tplRows) {
          templatesMap[t.template_key] = t.template_text;
        }
      }
    } catch (_) {}

    // 2. Query AI Engine
    const aiResult = await aiClient.ask(careSpaceId, question.trim(), memories, templatesMap);

    // 3. If AI Engine is offline or failed, gracefully fallback to keyword search
    if (aiResult.fallback || !aiResult.success) {
      res.setHeader('X-AI-Fallback', '1');

      const qLower = question.toLowerCase();
      const tokens = qLower
        .replace(/[.,/#!$%^&*;:{}=\-_`~()?'"“”]/g, '')
        .split(/\s+/)
        .filter(t => t.length > 2);

      let bestMatch = null;
      let maxScore = 0;

      for (const m of memories) {
        const textLower = (m.raw_text || '').toLowerCase();
        let score = 0;
        for (const token of tokens) {
          if (textLower.includes(token)) score++;
        }
        if (score > maxScore) {
          maxScore = score;
          bestMatch = m;
        }
      }

      let answer;
      let isGrounded = true;

      if (bestMatch && maxScore > 0) {
        answer = `সাধারণ খোঁজ অনুযায়ী: ${bestMatch.raw_text}`;
      } else {
        answer = 'এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।';
        isGrounded = false;
      }

      // Persist fallback question record
      try {
        const [qRes] = await pool.execute(
          'INSERT INTO ai_questions (care_space_id, user_id, question_text, intent, answer_text, is_grounded) VALUES (?, ?, ?, ?, ?, ?)',
          [careSpaceId, userId, question.trim(), 'question_fallback', answer, isGrounded ? 1 : 0]
        );
        if (bestMatch) {
          await pool.execute(
            'INSERT INTO ai_question_matches (question_id, memory_id, bm25_score, cosine_score, retrieved_by, hybrid_score, rank_position) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [qRes.insertId, bestMatch.id, maxScore, 0, 'BM25', maxScore, 1]
          );
        }
      } catch (dbErr) {
        console.error('[DB Log Error] Failed logging fallback question:', dbErr.message);
      }

      return res.json({
        success: true,
        answer,
        intent: 'question',
        is_grounded: isGrounded,
        fallback: true
      });
    }

    // 4. Successful AI Engine Response
    const answer = aiResult.answer || 'এই তথ্য আমার কাছে নেই। নতুন করে বলে রাখুন।';
    const isGrounded = aiResult.is_grounded !== false;
    const intent = aiResult.intent || 'question';

    let questionId = null;
    try {
      const [qRes] = await pool.execute(
        'INSERT INTO ai_questions (care_space_id, user_id, question_text, intent, answer_text, is_grounded) VALUES (?, ?, ?, ?, ?, ?)',
        [careSpaceId, userId, question.trim(), intent, answer, isGrounded ? 1 : 0]
      );

      questionId = qRes.insertId;
      if (Array.isArray(aiResult.matches)) {
        for (let i = 0; i < aiResult.matches.length; i++) {
          const match = aiResult.matches[i];
          if (match.memory_id) {
            await pool.execute(
              'INSERT INTO ai_question_matches (question_id, memory_id, bm25_score, cosine_score, retrieved_by, hybrid_score, rank_position) VALUES (?, ?, ?, ?, ?, ?, ?)',
              [
                questionId,
                match.memory_id,
                match.bm25_score || 0,
                match.cosine_score || 0,
                match.retrieved_by || 'BM25',
                match.hybrid_score || 0,
                i + 1
              ]
            );
          }
        }
      }
    } catch (dbErr) {
      console.error('[DB Log Error] Failed logging AI question:', dbErr.message);
    }

    // 5. Confusion Detection (Module 5 — only monitor Elderly accounts)
    let confusionInfo = { detected: false };
    if (req.user.role === 'Elderly') {
    try {
      const [pastQuestions] = await pool.execute(
        'SELECT question_text FROM ai_questions WHERE care_space_id = ? AND user_id = ? ' +
        (questionId ? 'AND id != ? ' : '') +
        'AND created_at >= NOW() - INTERVAL 24 HOUR ORDER BY id DESC LIMIT 50',
        questionId ? [careSpaceId, userId, questionId] : [careSpaceId, userId]
      );

      const tzOffset = Number.isFinite(Number(req.body.tz_offset_minutes)) ? parseInt(req.body.tz_offset_minutes, 10) : 360;
      const confusionRes = await aiClient.detectConfusion(
        question.trim(),
        pastQuestions.map(q => q.question_text),
        tzOffset
      );

      if (confusionRes.success && confusionRes.is_confusion) {
        const confCategory = confusionRes.disorientation_type || confusionRes.category || 'General Disorientation';
        const confUrgency = confusionRes.urgency_level || confusionRes.urgency || 'Moderate';
        const actionProtocol = confusionRes.action_protocol || (confusionRes.is_sundowning
          ? 'রুমের বাতি উজ্জ্বল করে দিন, শান্ত ও পরিচিত কণ্ঠে কথা বলুন এবং প্রিয় স্মৃতিচারণমূলক গান বাজান।'
          : '');

        confusionInfo = {
          detected: true,
          topic: confusionRes.topic,
          count: confusionRes.count,
          is_sundowning: confusionRes.is_sundowning || false,
          category: confCategory,
          urgency: confUrgency,
          clinical_notes: confusionRes.clinical_notes || '',
          action_protocol: actionProtocol
        };

        const [existing] = await pool.execute(
          'SELECT id FROM confusion_events WHERE care_space_id = ? AND elderly_id = ? AND topic_name = ? AND created_at >= NOW() - INTERVAL 6 HOUR',
          [careSpaceId, userId, confusionRes.topic]
        );

        if (existing.length === 0) {
          const detailsPayload = JSON.stringify({
            matched_questions: confusionRes.matched_questions || [],
            is_sundowning: confusionRes.is_sundowning || false,
            category: confCategory,
            urgency: confUrgency,
            clinical_notes: confusionRes.clinical_notes || '',
            action_protocol: actionProtocol
          });

          await pool.execute(
            'INSERT INTO confusion_events (care_space_id, elderly_id, topic_name, question_count, status, details) VALUES (?, ?, ?, ?, "Active", ?)',
            [
              careSpaceId,
              userId,
              confusionRes.topic,
              confusionRes.count,
              detailsPayload
            ]
          );

          // Notify caregivers
          const [caregivers] = await pool.execute(
            `SELECT m.user_id FROM care_space_members m 
             JOIN users u ON m.user_id = u.id 
             WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
            [careSpaceId]
          );

          const notifTitle = confusionRes.is_sundowning
            ? '⚠️ সানডাউনিং সিন্ড্রোম সতর্কতা (Sundowning Alert)'
            : 'সম্ভাব্য বিভ্রান্তি অ্যালার্ট (Confusion Alert)';
          let notifBody = `প্রবীণ সদস্য গত ২৪ ঘণ্টায় "${confusionRes.topic}" নিয়ে ${confusionRes.count} বার প্রশ্ন করেছেন।`;
          if (confusionRes.action_protocol) {
            notifBody += `\n[জরুরি পরামর্শ]: ${confusionRes.action_protocol}`;
          }

          for (const cg of caregivers) {
            await pool.execute(
              'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
              [
                cg.user_id,
                notifTitle,
                notifBody
              ]
            );
          }

          // Push FCM notification to Caregivers across Foreground, Background & Killed states
          sendAlertPushToCaregivers(careSpaceId, {
            type: 'CONFUSION_ALERT',
            title: notifTitle,
            body: notifBody,
            data: {
              topic: confusionRes.topic,
              is_sundowning: confusionRes.is_sundowning ? '1' : '0',
            },
          }).catch(() => {});
        }
      }
    } catch (confErr) {
      console.error('[Confusion Detection Error]:', confErr.message);
    }
    }

    return res.json({
      success: true,
      answer,
      intent,
      matches: aiResult.matches || [],
      is_grounded: isGrounded,
      fallback: false,
      confusion: confusionInfo
    });
  } catch (err) {
    console.error('[Ask Route Error]:', err);
    res.status(500).json({ error: 'Internal server error processing question' });
  }
});

module.exports = router;
