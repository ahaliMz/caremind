const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const aiClient = require('../aiClient');
const { sendAlertPushToCaregivers, sendReminderSyncToElderly } = require('../firebase');
const { parseTzOffset, getLocalDayBounds } = require('../utils/timeUtils');

const router = express.Router();

const QUESTION_MARKERS = [
  '?', 'কি ', ' কি', 'কী', 'কোথায়', 'কোথায়', 'কবে', 'কখন', 'কে ', ' কে',
  'কার ', 'কোন ', 'কত', 'কেন', 'কীভাবে', 'কিভাবে', 'কেমন', 'বলো', 'বলুন',
  'জানাও', 'জানতে চাই', 'দেখাও', 'বলেন', 'where', 'what', 'when', 'who',
  'whose', 'which', 'how', 'why', 'tell me', 'show me', 'find', 'is my', 'are my', 'do i'
];

const SAVE_PHRASES = [
  'সেভ করে রাখ', 'সেভ করে দাও', 'সেভ কর', 'সেভ রাখ', 'সেভ দাও', 'সংরক্ষণ কর',
  'সংরক্ষণ করে রাখ', 'মনে রাখ', 'মনে রেখো', 'লিখে রাখ', 'নোট কর', 'নোট করে রাখ',
  'মেমোরিতে রাখ', 'মেমোরি সেভ', 'save this', 'save memory', 'remember this',
  'remember that', 'note this', 'keep this in memory', 'write this down'
];

const REMINDER_PHRASES = [
  'মনে করিয়ে দাও', 'মনে করিয়ে দাও', 'মনে করিয়ে দিও', 'মনে করিয়ে দিও',
  'মনে করে দিও', 'রিমাইন্ডার দাও', 'রিমাইন্ডার সেট', 'অ্যালার্ম দাও', 'অ্যালার্ম সেট',
  'remind me', 'set a reminder', 'set reminder', 'add reminder', 'set an alarm'
];

const CALL_PHRASES = [
  'কল দাও', 'কল কর', 'ফোন দাও', 'ফোন কর', 'কল লাগাও', 'ডেকে দাও',
  'call caregiver', 'call my caregiver', 'call doctor', 'call my doctor',
  'call son', 'call my son', 'call daughter', 'call family', 'বাঁচাও',
  'অসুস্থ লাগছে', 'খুব খারাপ লাগছে', 'পড়ে গেছি', 'পড়ে গেছি', 'help me', 'emergency'
];

function bnToAsciiDigits(str) {
  const map = { '০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4', '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9' };
  return String(str || '').replace(/[০-৯]/g, ch => map[ch] || ch);
}

function normalizeBnToken(word) {
  let w = String(word || '').toLowerCase().trim();
  for (const suffix of ['গুলো', 'গুলি', 'টায়', 'টার', 'টির', 'ের', 'তে', 'কে', 'টা', 'টি']) {
    if (w.length > suffix.length + 1 && w.endsWith(suffix)) {
      return w.slice(0, -suffix.length);
    }
  }
  if (w.length > 2 && (w.endsWith('ে') || w.endsWith('র'))) {
    return w.slice(0, -1);
  }
  return w;
}

function hasQuestionForm(text) {
  const lower = ` ${text.toLowerCase()} `;
  return QUESTION_MARKERS.some(m => lower.includes(m));
}

function stripMemoryCommand(raw) {
  let clean = String(raw || '').trim();
  const trailingPatterns = [
    /[,\s।-]*(?:এই\s*)?(?:মেমোরি(?:টা|টি)?|তথ্য(?:টা|টি)?|কথা(?:টা|টি)?|এটা|এটি)?\s*(?:দয়া করে\s*)?(?:সেভ করে রাখ(?:ো|ুন)?|সেভ করে দাও|সেভ কর(?:ো|ুন)?|সংরক্ষণ কর(?:ো|ুন)?|মনে রাখ(?:ো|ুন)?|লিখে রাখ(?:ো|ুন)?|নোট কর(?:ো|ুন)?|save (?:this|it|memory)|remember (?:this|it))[\s।.!]*$/i,
    /^(?:দয়া করে\s*)?(?:সেভ কর(?:ো|ুন)?|মনে রাখ(?:ো|ুন)?|লিখে রাখ(?:ো|ুন)?|remember that|note that|save that)\s*[:,-]?\s*/i,
  ];
  for (const re of trailingPatterns) {
    clean = clean.replace(re, '').trim();
  }
  return clean.length >= 3 ? clean : String(raw || '').trim();
}

function parseReminderFallback(raw) {
  const textNorm = bnToAsciiDigits(raw);
  const lower = textNorm.toLowerCase();
  let hour = 9;
  let minute = 0;

  if (lower.includes('সকাল') || lower.includes('morning')) hour = 8;
  else if (lower.includes('দুপুর') || lower.includes('noon')) hour = 13;
  else if (lower.includes('বিকাল') || lower.includes('বিকেল') || lower.includes('সন্ধ্যা') || lower.includes('evening')) hour = 17;
  else if (lower.includes('রাত') || lower.includes('night')) hour = 21;

  const match = lower.match(/(\d{1,2})(?::(\d{2}))?\s*(am|pm|টায়|টা)?/i);
  if (match) {
    let h = parseInt(match[1], 10);
    const m = match[2] ? parseInt(match[2], 10) : 0;
    const ampm = match[3] ? match[3].toLowerCase() : null;
    if (ampm === 'pm' && h < 12) h += 12;
    else if (ampm === 'am' && h === 12) h = 0;
    else if ((lower.includes('বিকাল') || lower.includes('বিকেল') || lower.includes('সন্ধ্যা') || lower.includes('রাত')) && h < 12) h += 12;
    else if (lower.includes('দুপুর') && h < 6) h += 12;

    if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
      hour = h;
      minute = m;
    }
  }

  const repeatType = (lower.includes('প্রতিদিন') || lower.includes('রোজ') || lower.includes('daily') || lower.includes('every day'))
    ? 'daily'
    : 'daily';

  let title = String(raw || '').trim();
  title = title
    .replace(/(?:দয়া করে\s*)?(?:আমাকে\s*)?(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত)?\s*[০-৯0-9]{1,2}(?::[০-৯0-9]{2})?\s*(?:am|pm|টায়|টা)?\s*(?:সময়|দিকে|নাগাদ)?/gi, ' ')
    .replace(/(?:প্রতিদিন|রোজ|daily|every day)/gi, ' ')
    .replace(/(?:মনে করিয়ে দাও|মনে করিয়ে দাও|মনে করিয়ে দিও|রিমাইন্ডার দাও|রিমাইন্ডার সেট কর(?:ো|ুন)?|অ্যালার্ম দাও|remind me(?: to)?|set (?:a )?reminder(?: to)?)/gi, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  if (title.length < 3) title = String(raw || '').trim();

  return {
    title: title.slice(0, 120),
    time_of_day: `${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}`,
    repeat_type: repeatType,
  };
}

function classifyUtterance(raw) {
  const lower = raw.toLowerCase();
  const isQ = hasQuestionForm(raw);

  // 1. Call / Help command (not asking "what is phone number")
  if (CALL_PHRASES.some(p => lower.includes(p)) && !lower.includes('নম্বর') && !lower.includes('নাম্বার') && !lower.includes('number')) {
    return 'call_help';
  }

  // 2. Voice Reminder creation
  if (REMINDER_PHRASES.some(p => lower.includes(p)) && !(isQ && (lower.includes('কী কী') || lower.includes('কি কি') || lower.includes('what reminders')))) {
    return 'create_reminder';
  }

  // 3. Explicit Save Memory command
  if (SAVE_PHRASES.some(p => lower.includes(p))) {
    return 'save_memory';
  }

  // 4. Natural declarative statement (Elderly telling AI a memory without explicitly saying "save")
  const declarativeMarkers = [
    'এসেছিল', 'এসেছিলেন', 'রেখেছি', 'রাখলাম', 'রেখেছে', 'গিয়েছিলাম', 'গিয়েছিলাম',
    'দিয়েছে', 'দিয়েছে', 'বলেছে', 'বলেছেন', 'থাকে', 'থাকেন', 'আমার নাম',
    'visited', 'came to see', 'i put ', 'i kept ', 'kept my ', 'left my ', 'is in the ', 'is on the '
  ];
  const wordCount = raw.trim().split(/\s+/).length;
  if (!isQ && wordCount >= 3 && declarativeMarkers.some(m => lower.includes(m))) {
    return 'save_memory';
  }

  return 'question';
}

async function fetchCareContacts(careSpaceId, elderlyId) {
  const contacts = [];
  const seenPhones = new Set();
  const pushContact = (name, roleLabel, phone) => {
    const clean = String(phone || '').trim();
    if (!clean || seenPhones.has(clean)) return;
    seenPhones.add(clean);
    contacts.push({ name: name || roleLabel, role: roleLabel, phone: clean });
  };

  try {
    const [profiles] = await pool.execute(
      `SELECT emergency_contact_name, emergency_contact_phone, primary_doctor_name, primary_doctor_phone,
              blood_group, allergies, chronic_conditions, medical_notes
       FROM elderly_profiles WHERE user_id = ? LIMIT 1`,
      [elderlyId]
    );
    const [caregivers] = await pool.execute(
      `SELECT u.first_name, u.last_name, u.phone, u.role
       FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.role = 'Caregiver'`,
      [careSpaceId]
    );
    for (const cg of caregivers) {
      pushContact(`${cg.first_name || ''} ${cg.last_name || ''}`.trim() || 'Caregiver', 'Caregiver', cg.phone);
    }
    const profile = profiles[0] || null;
    if (profile) {
      pushContact(profile.emergency_contact_name || 'Emergency Contact', 'Emergency', profile.emergency_contact_phone);
      pushContact(profile.primary_doctor_name || 'Doctor', 'Doctor', profile.primary_doctor_phone);
    }
    return { contacts, profile };
  } catch (_) {
    return { contacts, profile: null };
  }
}

router.post('/', auth, async (req, res) => {
  const { question, lang = 'bn', tz_offset_minutes } = req.body;
  if (!question || typeof question !== 'string' || !question.trim()) {
    return res.status(400).json({ error: 'question is required' });
  }

  const rawText = question.trim();
  const isEn = String(lang).toLowerCase().startsWith('en');
  const careSpaceId = req.user.care_space_id;
  const userId = req.user.id;
  const tzOffset = parseTzOffset(tz_offset_minutes, 360);

  try {
    const commandType = classifyUtterance(rawText);

    // =========================================================================
    // A. VOICE SAVE MEMORY (Auto-save spoken statements without manual forms)
    // =========================================================================
    if (commandType === 'save_memory') {
      const cleanMemory = stripMemoryCommand(rawText);
      const targetElderlyId = req.user.role === 'Elderly' ? userId : null;
      const [ins] = await pool.execute(
        'INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, extraction_status) VALUES (?, ?, ?, ?, ?, ?)',
        [careSpaceId, userId, targetElderlyId, cleanMemory, 'Other', 'pending']
      );
      const memoryId = ins.insertId;

      // Classify & embed asynchronously so recall works immediately
      (async () => {
        try {
          const [uRes, eRes] = await Promise.all([aiClient.understand(cleanMemory), aiClient.embed(cleanMemory)]);
          if (uRes.success && uRes.category) {
            await pool.execute('UPDATE memories SET category = ?, extraction_status = ? WHERE id = ?', [uRes.category, 'completed', memoryId]);
          }
          if (eRes.success && Array.isArray(eRes.vector)) {
            const buf = Buffer.from(new Float32Array(eRes.vector).buffer);
            await pool.execute(
              `INSERT INTO memory_embeddings (memory_id, vector_blob, model_name, dim)
               VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE vector_blob = VALUES(vector_blob), updated_at = NOW()`,
              [memoryId, buf, eRes.model_name || 'LightBengaliEmbedder', eRes.dim || 384]
            );
          }
        } catch (_) {}
      })();

      const answer = isEn
        ? `Got it! I have saved this memory for you: "${cleanMemory}"`
        : `ঠিক আছে, আমি আপনার এই কথাটি স্মৃতি হিসেবে সেভ করে রেখেছি: "${cleanMemory}"`;

      return res.json({
        success: true,
        intent: 'save_memory',
        action_taken: 'memory_saved',
        saved_memory_id: memoryId,
        saved_text: cleanMemory,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // B. VOICE REMINDER CREATION (Speak to schedule an alarm/reminder)
    // =========================================================================
    if (commandType === 'create_reminder') {
      const fallbackParsed = parseReminderFallback(rawText);
      let title = fallbackParsed.title;
      let timeStr = fallbackParsed.time_of_day;
      let repeatType = fallbackParsed.repeat_type;

      try {
        const aiRem = await aiClient.remindParse(rawText);
        if (aiRem.success && aiRem.when_iso) {
          const dt = new Date(aiRem.when_iso);
          if (!Number.isNaN(dt.getTime()) && !bnToAsciiDigits(rawText).match(/\d/) && !rawText.includes('সকাল') && !rawText.includes('রাত')) {
            timeStr = `${String(dt.getHours()).padStart(2, '0')}:${String(dt.getMinutes()).padStart(2, '0')}`;
          }
          if (aiRem.rrule === 'FREQ=DAILY') repeatType = 'daily';
        }
      } catch (_) {}

      const targetElderlyId = req.user.role === 'Elderly' ? userId : null;
      const [remIns] = await pool.execute(
        'INSERT INTO care_space_reminders (care_space_id, title, time_of_day, repeat_type, elderly_id, created_by, tz_offset_minutes) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [careSpaceId, title, timeStr, repeatType, targetElderlyId, userId, tzOffset]
      );
      const reminderId = remIns.insertId;

      sendReminderSyncToElderly(careSpaceId, targetElderlyId, {
        action: 'ADD',
        reminder_id: reminderId,
        title,
        time_of_day: timeStr,
        repeat_type: repeatType,
      }).catch(() => {});

      const answer = isEn
        ? `Done! I scheduled a daily reminder "${title}" for ${timeStr}.`
        : `ঠিক আছে! আমি ${timeStr} সময়ের জন্য "${title}" রিমাইন্ডার সেট করে দিয়েছি।`;

      return res.json({
        success: true,
        intent: 'create_reminder',
        action_taken: 'reminder_created',
        created_reminder: { id: reminderId, title, time_of_day: timeStr, repeat_type: repeatType },
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // C. VOICE CALL / URGENT HELP REQUEST
    // =========================================================================
    const { contacts, profile } = await fetchCareContacts(careSpaceId, userId);
    if (commandType === 'call_help') {
      const answer = contacts.length > 0
        ? (isEn
            ? `I found ${contacts[0].name} (${contacts[0].phone}). Tap the Call button below to dial right away.`
            : `${contacts[0].name}-এর নম্বর (${contacts[0].phone}) পাওয়া গেছে। নিচের কল বাটনে চাপ দিয়ে এখনই কথা বলুন।`)
        : (isEn
            ? 'No emergency phone number is saved yet. Please tap the red SOS button on your home screen.'
            : 'জরুরি ফোন নম্বর এখনো সেভ করা নেই। হোম স্ক্রিনের লাল SOS বাটনে চাপ দিন।');

      return res.json({
        success: true,
        intent: 'call_help',
        action_taken: 'offer_call',
        contacts,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // D. STRUCTURED CARE Q&A (Medicines, Reminders, Doctor/Profile/Contacts)
    // =========================================================================
    const qLower = rawText.toLowerCase();

    // D1. Medicines Query
    if (['ওষুধ', 'মেডিসিন', 'ট্যাবলেট', 'ডোজ', 'ক্যাপসুল', 'medicine', 'tablet', 'dose', 'pill'].some(k => qLower.includes(k))) {
      const { startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
      const [medLogs] = await pool.execute(
        `SELECT ml.status, m.name, m.dosage, TIME_FORMAT(ms.time_of_day, '%H:%i') as time_of_day
         FROM medicine_logs ml
         JOIN medicine_schedules ms ON ml.schedule_id = ms.id
         JOIN medicines m ON ms.medicine_id = m.id
         WHERE ml.care_space_id = ? AND m.elderly_id = ?
           AND ml.scheduled_for >= ? AND ml.scheduled_for < ?
         ORDER BY ms.time_of_day ASC`,
        [careSpaceId, userId, startUtcSql, endUtcSql]
      );
      if (medLogs.length > 0) {
        const pending = medLogs.filter(l => l.status === 'Pending');
        let answer;
        if (pending.length > 0) {
          const listStr = pending.slice(0, 3).map(p => `${p.name} (${p.dosage || '১টি'} - ${p.time_of_day})`).join(', ');
          answer = isEn
            ? `Your upcoming medicines today: ${listStr}.`
            : `আজকের বাকি থাকা ওষুধগুলো হলো: ${listStr}।`;
        } else {
          answer = isEn
            ? `All ${medLogs.length} scheduled medicines for today have already been taken.`
            : `আজকের নির্ধারিত সবগুলো (${medLogs.length}টি) ওষুধ খাওয়া সম্পন্ন হয়েছে।`;
        }
        return res.json({ success: true, intent: 'medication', answer, is_grounded: true });
      }
    }

    // D2. Reminders Query
    if (['রিমাইন্ডার', 'রুটিন', 'reminder', 'routine'].some(k => qLower.includes(k))) {
      const [rems] = await pool.execute(
        `SELECT title, time_of_day FROM care_space_reminders
         WHERE care_space_id = ? AND is_active = TRUE AND (elderly_id = ? OR elderly_id IS NULL)
         ORDER BY time_of_day ASC LIMIT 5`,
        [careSpaceId, userId]
      );
      if (rems.length > 0) {
        const listStr = rems.map(r => `${r.title} (${r.time_of_day})`).join(', ');
        const answer = isEn ? `Your active reminders: ${listStr}.` : `আপনার আজকের রিমাইন্ডারগুলো হলো: ${listStr}।`;
        return res.json({ success: true, intent: 'reminder_query', answer, is_grounded: true });
      }
    }

    // D3. Profile / Doctor / Blood Group / Emergency Contact Query
    if (['ডাক্তার', 'ব্লাড', 'রক্ত', 'অ্যালার্জি', 'জরুরি', 'ফোন', 'নম্বর', 'নাম্বার', 'কেয়ারগিভার', 'doctor', 'blood', 'allergy', 'phone', 'contact', 'caregiver'].some(k => qLower.includes(k))) {
      const parts = [];
      if (qLower.includes('ডাক্তার') || qLower.includes('doctor')) {
        if (profile?.primary_doctor_name || profile?.primary_doctor_phone) {
          parts.push(isEn
            ? `Your doctor is ${profile.primary_doctor_name || 'assigned doctor'}${profile.primary_doctor_phone ? ` (${profile.primary_doctor_phone})` : ''}.`
            : `আপনার চিকিৎসকের নাম ${profile.primary_doctor_name || 'সংরক্ষিত'}${profile.primary_doctor_phone ? `, ফোন: ${profile.primary_doctor_phone}` : ''}।`);
        }
      }
      if (qLower.includes('ব্লাড') || qLower.includes('রক্ত') || qLower.includes('blood')) {
        if (profile?.blood_group) {
          parts.push(isEn ? `Your blood group is ${profile.blood_group}.` : `আপনার রক্তের গ্রুপ হলো ${profile.blood_group}।`);
        }
      }
      if (qLower.includes('অ্যালার্জি') || qLower.includes('allergy')) {
        if (profile?.allergies) {
          parts.push(isEn ? `Recorded allergies: ${profile.allergies}.` : `আপনার অ্যালার্জি: ${profile.allergies}।`);
        }
      }
      if (parts.length === 0 && contacts.length > 0) {
        const c = contacts[0];
        parts.push(isEn ? `${c.name} (${c.role}): ${c.phone}` : `${c.name}-এর নম্বর: ${c.phone}।`);
      }
      if (parts.length > 0) {
        return res.json({
          success: true,
          intent: 'care_profile',
          answer: parts.join(' '),
          contacts,
          is_grounded: true,
        });
      }
    }

    // =========================================================================
    // E. GROUNDED MEMORY Q&A (Scoped to Elderly + Image Attachment + Confusion)
    // =========================================================================
    const [memories] = await pool.execute(
      `SELECT id, raw_text, category, created_at
       FROM memories
       WHERE care_space_id = ? AND (elderly_id = ? OR elderly_id IS NULL)
       ORDER BY id DESC LIMIT 200`,
      [careSpaceId, userId]
    );

    let templatesMap = null;
    try {
      const [tplRows] = await pool.execute('SELECT template_key, template_text FROM ai_prompt_templates');
      if (tplRows.length > 0) {
        templatesMap = {};
        for (const t of tplRows) templatesMap[t.template_key] = t.template_text;
      }
    } catch (_) {}

    const aiResult = await aiClient.ask(careSpaceId, rawText, memories, templatesMap, isEn ? 'en' : 'bn');

    let answer;
    let isGrounded = true;
    let intent = aiResult.intent || 'question';
    let matches = aiResult.matches || [];
    let matchedMemoryId = matches[0]?.memory_id || null;

    if (aiResult.fallback || !aiResult.success) {
      res.setHeader('X-AI-Fallback', '1');
      const stopWords = new Set(['আমার', 'আমি', 'কি', 'কী', 'কোথায়', 'কোথায়', 'কখন', 'কবে', 'কে', 'কার', 'বলো', 'আছে', 'ছিল', 'where', 'what', 'when', 'who', 'is', 'my']);
      const qTokens = rawText
        .replace(/[.,/#!$%^&*;:{}=\-_`~()?'"“”।]/g, ' ')
        .split(/\s+/)
        .map(normalizeBnToken)
        .filter(t => t.length > 1 && !stopWords.has(t));

      let bestMatch = null;
      let maxScore = 0;
      for (const m of memories) {
        const mTokens = new Set(
          String(m.raw_text || '')
            .replace(/[.,/#!$%^&*;:{}=\-_`~()?'"“”।]/g, ' ')
            .split(/\s+/)
            .map(normalizeBnToken)
            .filter(t => t.length > 1)
        );
        let score = 0;
        for (const token of qTokens) {
          if (mTokens.has(token) || String(m.raw_text || '').toLowerCase().includes(token)) {
            score++;
          }
        }
        if (score > maxScore) {
          maxScore = score;
          bestMatch = m;
        }
      }

      if (bestMatch && maxScore > 0) {
        answer = isEn
          ? `According to your saved memory: ${bestMatch.raw_text}`
          : `সংরক্ষিত তথ্য অনুযায়ী: ${bestMatch.raw_text}`;
        matchedMemoryId = bestMatch.id;
        matches = [{ memory_id: bestMatch.id, raw_text: bestMatch.raw_text, bm25_score: maxScore, cosine_score: 0, hybrid_score: maxScore, retrieved_by: 'BM25' }];
      } else {
        answer = isEn
          ? "I don't have that information yet. You can tell me to save it anytime."
          : 'এই তথ্য আমার কাছে নেই। আপনি চাইলে এখনই আমাকে বলে সেভ করে রাখতে পারেন।';
        isGrounded = false;
      }
    } else {
      answer = aiResult.answer || (isEn ? "I don't have that information yet." : 'এই তথ্য আমার কাছে নেই।');
      isGrounded = aiResult.is_grounded !== false;
    }

    // Attach image_data if matched memory has a photo
    let matchedImageData = null;
    if (isGrounded && matchedMemoryId) {
      try {
        const [imgRows] = await pool.execute('SELECT image_data FROM memories WHERE id = ? LIMIT 1', [matchedMemoryId]);
        if (imgRows.length > 0 && imgRows[0].image_data) {
          matchedImageData = imgRows[0].image_data;
        }
      } catch (_) {}
    }

    // Log question & matches
    let questionId = null;
    try {
      const [qRes] = await pool.execute(
        'INSERT INTO ai_questions (care_space_id, user_id, question_text, intent, answer_text, is_grounded) VALUES (?, ?, ?, ?, ?, ?)',
        [careSpaceId, userId, rawText, intent, answer, isGrounded ? 1 : 0]
      );
      questionId = qRes.insertId;
      for (let i = 0; i < matches.length; i++) {
        const match = matches[i];
        if (match.memory_id) {
          await pool.execute(
            'INSERT INTO ai_question_matches (question_id, memory_id, bm25_score, cosine_score, retrieved_by, hybrid_score, rank_position) VALUES (?, ?, ?, ?, ?, ?, ?)',
            [questionId, match.memory_id, match.bm25_score || 0, match.cosine_score || 0, match.retrieved_by || 'BM25', match.hybrid_score || 0, i + 1]
          );
        }
      }
    } catch (dbErr) {
      console.error('[DB Log Error] Failed logging AI question:', dbErr.message);
    }

    // Confusion Detection (only for Elderly Q&A, never for save/reminder commands)
    let confusionInfo = { detected: false };
    if (req.user.role === 'Elderly') {
      try {
        const [pastQuestions] = await pool.execute(
          'SELECT question_text FROM ai_questions WHERE care_space_id = ? AND user_id = ? ' +
          (questionId ? 'AND id != ? ' : '') +
          'AND created_at >= NOW() - INTERVAL 24 HOUR ORDER BY id DESC LIMIT 50',
          questionId ? [careSpaceId, userId, questionId] : [careSpaceId, userId]
        );

        const confusionRes = await aiClient.detectConfusion(
          rawText,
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
              'INSERT INTO confusion_events (care_space_id, elderly_id, topic_name, question_count, status, details) VALUES (?, ?, ?, ?, ?, ?)',
              [careSpaceId, userId, confusionRes.topic, confusionRes.count, 'Active', detailsPayload]
            );

            const [caregivers] = await pool.execute(
              `SELECT m.user_id FROM care_space_members m
               JOIN users u ON m.user_id = u.id
               WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
              [careSpaceId]
            );

            const alertPrefix = confusionRes.is_sundowning ? '🌆 সানডাউনিং সতর্কতা' : '⚠️ বিভ্রান্তি সতর্কতা';
            const notifTitle = `${alertPrefix} (${confUrgency} Risk)`;
            const notifBody = confusionRes.clinical_notes
              ? confusionRes.clinical_notes
              : `প্রবীণ সদস্য "${confusionRes.topic}" নিয়ে স্বল্প সময়ে ${confusionRes.count} বার প্রশ্ন করেছেন।`;

            for (const cg of caregivers) {
              await pool.execute(
                'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
                [cg.user_id, notifTitle, notifBody]
              );
            }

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
      matches,
      matched_image_data: matchedImageData,
      contacts,
      is_grounded: isGrounded,
      confusion: confusionInfo
    });
  } catch (err) {
    console.error('[Ask Endpoint Error]:', err);
    res.status(500).json({ error: 'Failed processing question' });
  }
});

module.exports = router;
