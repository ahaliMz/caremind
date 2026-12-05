const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const aiClient = require('../aiClient');
const { sendAlertPushToCaregivers, sendReminderSyncToElderly, sendSosAlarmToCaregivers } = require('../firebase');
const { parseTzOffset, getLocalDayBounds, toUtcDateTimeSql } = require('../utils/timeUtils');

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
  'মেমোরিতে রাখ', 'মেমোরি সেভ', 'যোগ কর', 'অ্যাড কর', 'save this', 'save memory',
  'remember this', 'remember that', 'note this', 'keep this in memory', 'write this down'
];

const MEDICINE_KEYWORDS = [
  'ওষুধ', 'মেডিসিন', 'ট্যাবলেট', 'ক্যাপসুল', 'সিরাপ', 'ডোজ', 'ইনসুলিন',
  'medicine', 'tablet', 'capsule', 'pill', 'syrup', 'insulin', 'dose', 'mg', 'ml'
];

const MEDICINE_ADD_VERBS = [
  'সেভ', 'সংরক্ষণ', 'যোগ', 'রাখ', 'অ্যাড', 'লিখ', 'শিডিউল', 'নতুন',
  'add', 'save', 'create', 'schedule', 'new'
];

const MEDICINE_TAKEN_PHRASES = [
  'ওষুধ খেয়েছি', 'ওষুধ খেয়েছি', 'ওষুধ খাওয়া হয়েছে', 'ওষুধ খাওয়া হয়েছে',
  'ওষুধ খাওয়া শেষ', 'ওষুধ খাওয়া শেষ', 'খেয়ে ফেলেছি', 'খেয়ে ফেলেছি',
  'খেয়ে নিয়েছি', 'খেয়ে নিয়েছি', 'ওষুধ নিয়েছি', 'ওষুধ নিয়েছি',
  'took my medicine', 'took medicine', 'medicine taken', 'i took', 'taken my dose'
];

const REMINDER_PHRASES = [
  'মনে করিয়ে দাও', 'মনে করিয়ে দাও', 'মনে করিয়ে দিও', 'মনে করিয়ে দিও',
  'মনে করে দিও', 'রিমাইন্ডার দাও', 'রিমাইন্ডার সেট', 'রিমাইন্ডার যোগ',
  'রিমাইন্ডার অ্যাড', 'রিমাইন্ডার সেভ', 'অ্যালার্ম দাও', 'অ্যালার্ম সেট',
  'অ্যালার্ম যোগ', 'অ্যালার্ম সেভ',
  'remind me', 'set a reminder', 'set reminder', 'add reminder', 'save reminder', 'set an alarm'
];

const REMINDER_CANCEL_PHRASES = [
  'রিমাইন্ডার বন্ধ', 'রিমাইন্ডার মুছে', 'রিমাইন্ডার ডিলিট', 'রিমাইন্ডার বাদ',
  'cancel reminder', 'delete reminder', 'remove reminder', 'stop reminder'
];

const SOS_TRIGGER_PHRASES = [
  'জরুরি অ্যালার্ট পাঠাও', 'ইমারজেন্সি অ্যালার্ট', 'এসওএস পাঠাও', 'সাহায্য পাঠাও',
  'বাঁচাও', 'অসুস্থ লাগছে', 'পড়ে গেছি', 'পড়ে গেছি',
  'send sos', 'send emergency alert', 'trigger sos', 'emergency alert'
];

const CALL_PHRASES = [
  'কল দাও', 'কল কর', 'ফোন দাও', 'ফোন কর', 'কল লাগাও', 'ডেকে দাও',
  'call caregiver', 'call my caregiver', 'call doctor', 'call my doctor',
  'call son', 'call my son', 'call daughter', 'call family'
];

function bnToAsciiDigits(str) {
  const map = { '০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4', '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9' };
  return String(str || '').replace(/[০-৯]/g, ch => map[ch] || ch);
}

function normalizeBnToken(word) {
  const w = String(word || '').toLowerCase().trim();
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
    /[,\s।-]*(?:এই\s*)?(?:মেমোরি(?:টা|টি)?|তথ্য(?:টা|টি)?|কথা(?:টা|টি)?|এটা|এটি)?\s*(?:দয়া করে\s*)?(?:সেভ করে রাখ(?:ো|ুন)?|সেভ করে দাও|সেভ কর(?:ো|ুন)?|সংরক্ষণ কর(?:ো|ুন)?|মনে রাখ(?:ো|ুন)?|লিখে রাখ(?:ো|ুন)?|নোট কর(?:ো|ুন)?|যোগ কর(?:ো|ুন)?|save (?:this|it|memory)|remember (?:this|it))[\s।.!]*$/i,
    /^(?:দয়া করে\s*)?(?:সেভ কর(?:ো|ুন)?|মনে রাখ(?:ো|ুন)?|লিখে রাখ(?:ো|ুন)?|remember that|note that|save that)\s*[:,-]?\s*/i,
  ];
  for (const re of trailingPatterns) {
    clean = clean.replace(re, '').trim();
  }
  return clean.length >= 3 ? clean : String(raw || '').trim();
}

function extractTimesFromText(raw) {
  const norm = bnToAsciiDigits(raw).toLowerCase();
  const times = [];
  const regex = /(?:(সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|morning|noon|afternoon|evening|night)\s*)?(\d{1,2})(?::(\d{2}))?\s*(am|pm|টায়|টা)?/gi;
  let match;
  while ((match = regex.exec(norm)) !== null) {
    const period = match[1] ? match[1].toLowerCase() : '';
    let h = parseInt(match[2], 10);
    const m = match[3] ? parseInt(match[3], 10) : 0;
    const ampm = match[4] ? match[4].toLowerCase() : '';
    const hasTimeSignal = Boolean(period || match[3] || ampm);
    if (!hasTimeSignal) continue;
    // Skip numbers obviously belonging to mg/ml dosage like "500mg"
    const afterIdx = match.index + match[0].length;
    const tail = norm.slice(afterIdx, afterIdx + 4);
    if (/^(mg|ml|g|gm|mcg)/.test(tail.trim())) continue;

    if (ampm === 'pm' && h < 12) h += 12;
    else if (ampm === 'am' && h === 12) h = 0;
    else if (['বিকাল', 'বিকেল', 'সন্ধ্যা', 'রাত', 'evening', 'night', 'afternoon'].includes(period) && h < 12) h += 12;
    else if (['দুপুর', 'noon'].includes(period) && h < 6) h += 12;
    else if (!ampm && !period) {
      if ((norm.includes('বিকাল') || norm.includes('বিকেল') || norm.includes('সন্ধ্যা') || norm.includes('রাত')) && h < 12) h += 12;
    }

    if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
      const sql = `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}:00`;
      if (!times.includes(sql)) times.push(sql);
    }
  }
  if (times.length === 0) {
    if (norm.includes('সকাল') || norm.includes('morning')) times.push('08:00:00');
    else if (norm.includes('দুপুর') || norm.includes('noon')) times.push('13:00:00');
    else if (norm.includes('বিকাল') || norm.includes('বিকেল') || norm.includes('সন্ধ্যা')) times.push('17:00:00');
    else if (norm.includes('রাত') || norm.includes('night')) times.push('21:00:00');
  }
  return times;
}

function parseMedicineVoiceCommand(raw) {
  const norm = bnToAsciiDigits(raw);
  const times = extractTimesFromText(norm);
  if (times.length === 0) times.push('09:00:00');

  // Remove time phrases BEFORE matching dosage so "৯টা" never gets mistaken for a unit counter
  const withoutTimes = norm.replace(
    /(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|morning|noon|afternoon|evening|night)?\s*\d{1,2}(?::\d{2})?\s*(?:am|pm|টায়|টা)/gi,
    ' '
  );

  let dosage = '';
  const doseMatch = withoutTimes.match(
    /(\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|ট্যাবলেট|ক্যাপসুল|চামচ|ফোঁটা)|[০-৯0-9]+\s*(?:টি|টা)\s*(?:ট্যাবলেট|ক্যাপসুল|চামচ|পিল|ওষুধ)?)/i
  );
  if (doseMatch) {
    dosage = doseMatch[1].trim();
  }

  let name = withoutTimes
    .replace(/(\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|টি|টা|ট্যাবলেট|ক্যাপসুল|চামচ|ফোঁটা))/gi, ' ')
    .replace(/(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|morning|noon|afternoon|evening|night)/gi, ' ')
    .replace(/(?:দয়া করে|আমার|রোগীর|জন্য|প্রতিদিন|রোজ|নতুন|একটা|একটি|নামের|ওষুধ(?:টা|টি)?|মেডিসিন(?:টা|টি)?|ট্যাবলেট|ক্যাপসুল|খাওয়ার|খাবার|সেবনের|সেভ করে রাখ(?:ো|ুন)?|সেভ করে দাও|সেভ কর(?:ো|ুন)?|সংরক্ষণ কর(?:ো|ুন)?|যোগ কর(?:ো|ুন)?|অ্যাড কর(?:ো|ুন)?|add medicine|save medicine|schedule medicine|medicine|at|and|ও|এবং|সময়|দিকে)/gi, ' ')
    .replace(/[,।.!?:-]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();

  if (name.length < 2) name = 'Prescribed Medicine';
  return {
    name: name.slice(0, 100),
    dosage: dosage || '১টি ডোজ',
    times,
  };
}

function parseReminderFallback(raw) {
  const norm = bnToAsciiDigits(raw);
  const lower = norm.toLowerCase();
  const times = extractTimesFromText(norm);
  const timeStr = (times[0] || '09:00:00').slice(0, 5);
  const repeatType = (lower.includes('প্রতিদিন') || lower.includes('রোজ') || lower.includes('daily') || lower.includes('every day'))
    ? 'daily'
    : 'daily';

  let title = String(raw || '').trim()
    .replace(/(?:দয়া করে\s*)?(?:আমাকে\s*)?(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত)?\s*[০-৯0-9]{1,2}(?::[০-৯0-9]{2})?\s*(?:am|pm|টায়|টা)?\s*(?:সময়|দিকে|নাগাদ)?/gi, ' ')
    .replace(/(?:প্রতিদিন|রোজ|daily|every day)/gi, ' ')
    .replace(/(?:মনে করিয়ে দাও|মনে করিয়ে দাও|মনে করিয়ে দিও|মনে করে দিও|রিমাইন্ডার দাও|রিমাইন্ডার সেট কর(?:ো|ুন)?|অ্যালার্ম দাও|remind me(?: to)?|set (?:a )?reminder(?: to)?)/gi, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  if (title.length < 3) title = String(raw || '').trim();

  return { title: title.slice(0, 120), time_of_day: timeStr, repeat_type: repeatType };
}

function detectNavigationTarget(raw) {
  const lower = raw.toLowerCase();
  const showWords = ['দেখাও', 'খোলো', 'যাও', 'ওপেন', 'নিয়ে যাও', 'নিয়ে যাও', 'open', 'show', 'go to', 'view'];
  if (!showWords.some(w => lower.includes(w))) return null;
  if (lower.includes('টাইমলাইন') || lower.includes('স্মৃতি') || lower.includes('মেমোরি') || lower.includes('timeline') || lower.includes('memories')) {
    return 'timeline';
  }
  if (lower.includes('ওষুধ') || lower.includes('মেডিসিন') || lower.includes('medicine')) {
    return 'medicines';
  }
  if (lower.includes('মেডিকেল কার্ড') || lower.includes('হেলথ কার্ড') || lower.includes('medical card') || lower.includes('medical id')) {
    return 'medical_card';
  }
  if (lower.includes('অ্যালার্ট') || lower.includes('alert')) {
    return 'alerts';
  }
  if (lower.includes('প্রোফাইল') || lower.includes('profile')) {
    return 'profile';
  }
  if (lower.includes('রিপোর্ট') || lower.includes('report')) {
    return 'report';
  }
  return null;
}

function classifyUtterance(raw) {
  const lower = raw.toLowerCase();
  const isQ = hasQuestionForm(raw);

  // 1. Trigger emergency SOS alert directly by voice
  if (SOS_TRIGGER_PHRASES.some(p => lower.includes(p))) {
    return 'trigger_sos';
  }

  // 2. Call Caregiver / Doctor
  if (CALL_PHRASES.some(p => lower.includes(p)) && !lower.includes('নম্বর') && !lower.includes('নাম্বার') && !lower.includes('number')) {
    return 'call_help';
  }

  // 3. Mark pending medicine as taken
  if (!isQ && MEDICINE_TAKEN_PHRASES.some(p => lower.includes(p))) {
    return 'mark_medicine_taken';
  }

  // 4. Add/Save a new medicine schedule by voice
  const hasMedWord = MEDICINE_KEYWORDS.some(k => lower.includes(k));
  const hasAddVerb = MEDICINE_ADD_VERBS.some(v => lower.includes(v));
  if (hasMedWord && hasAddVerb) {
    return 'add_medicine';
  }

  // 5. Cancel/delete reminder
  if (REMINDER_CANCEL_PHRASES.some(p => lower.includes(p))) {
    return 'cancel_reminder';
  }

  // 6. Create health reminder
  if (REMINDER_PHRASES.some(p => lower.includes(p)) && !(isQ && (lower.includes('কী কী') || lower.includes('কি কি') || lower.includes('what reminders')))) {
    return 'create_reminder';
  }

  // 7. Navigate to app screens
  if (detectNavigationTarget(raw)) {
    return 'navigate_screen';
  }

  // 8. Save memory (explicit OR natural declarative statement)
  if (SAVE_PHRASES.some(p => lower.includes(p))) {
    return 'save_memory';
  }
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

async function resolveTargetElderlyId(req) {
  if (req.user.role === 'Elderly') return req.user.id;
  const reqId = req.body.elderly_id ? parseInt(req.body.elderly_id, 10) : null;
  if (reqId && Number.isFinite(reqId)) {
    const [chk] = await pool.execute(
      `SELECT u.id FROM care_space_members m JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.id = ? AND u.role = 'Elderly'`,
      [req.user.care_space_id, reqId]
    );
    if (chk.length > 0) return reqId;
  }
  const [members] = await pool.execute(
    `SELECT u.id FROM care_space_members m JOIN users u ON m.user_id = u.id
     WHERE m.care_space_id = ? AND u.role = 'Elderly' ORDER BY u.id ASC LIMIT 1`,
    [req.user.care_space_id]
  );
  return members.length > 0 ? members[0].id : req.user.id;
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
    const targetElderlyId = await resolveTargetElderlyId(req);
    const commandType = classifyUtterance(rawText);

    // =========================================================================
    // 1. VOICE SOS TRIGGER
    // =========================================================================
    if (commandType === 'trigger_sos') {
      const connection = await pool.getConnection();
      let alertId = null;
      let patientName = 'প্রবীণ সদস্য';
      let patientPhone = '';
      try {
        await connection.beginTransaction();
        const [aRes] = await connection.execute(
          'INSERT INTO emergency_alerts (care_space_id, triggered_by, status) VALUES (?, ?, ?)',
          [careSpaceId, targetElderlyId, 'Active']
        );
        alertId = aRes.insertId;
        const [uRows] = await connection.execute('SELECT first_name, last_name, phone FROM users WHERE id = ?', [targetElderlyId]);
        if (uRows.length > 0) {
          patientName = `${uRows[0].first_name || ''} ${uRows[0].last_name || ''}`.trim() || patientName;
          patientPhone = uRows[0].phone || '';
        }
        const [recipients] = await connection.execute(
          `SELECT m.user_id FROM care_space_members m JOIN users u ON m.user_id = u.id
           WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
          [careSpaceId]
        );
        for (const r of recipients) {
          await connection.execute('INSERT INTO alert_recipients (alert_id, user_id) VALUES (?, ?)', [alertId, r.user_id]);
          await connection.execute(
            'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
            [r.user_id, 'জরুরী অবস্থা (Emergency)', `${patientName} ভয়েসের মাধ্যমে জরুরি SOS অ্যালার্ট পাঠিয়েছেন!`]
          );
        }
        await connection.commit();
        sendSosAlarmToCaregivers(careSpaceId, { alertId, patientName, patientPhone }).catch(() => {});
      } catch (_) {
        try { await connection.rollback(); } catch (_) {}
      } finally {
        connection.release();
      }

      const { contacts } = await fetchCareContacts(careSpaceId, targetElderlyId);
      const answer = isEn
        ? 'Emergency SOS alert has been sent to your caregiver and family! You can also tap Call below.'
        : 'আপনার পরিবার ও কেয়ারগিভারের কাছে জরুরি SOS অ্যালার্ট পাঠানো হয়েছে! চাইলে নিচের বাটনে চাপ দিয়ে সরাসরি কলও করতে পারেন।';

      return res.json({
        success: true,
        intent: 'trigger_sos',
        action_taken: 'sos_triggered',
        alert_id: alertId,
        contacts,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 2. VOICE ADD MEDICINE SCHEDULE (Elderly or Caregiver by voice!)
    // =========================================================================
    if (commandType === 'add_medicine') {
      const parsedMed = parseMedicineVoiceCommand(rawText);
      const connection = await pool.getConnection();
      try {
        await connection.beginTransaction();
        const [medRes] = await connection.execute(
          'INSERT INTO medicines (care_space_id, elderly_id, name, dosage, instructions, tz_offset_minutes) VALUES (?, ?, ?, ?, ?, ?)',
          [careSpaceId, targetElderlyId, parsedMed.name, parsedMed.dosage, 'Added via Voice AI', tzOffset]
        );
        const medicineId = medRes.insertId;
        const { localDateStr } = getLocalDayBounds(tzOffset);
        const createdSchedules = [];
        for (const timeSql of parsedMed.times) {
          const [schedRes] = await connection.execute(
            'INSERT INTO medicine_schedules (medicine_id, time_of_day) VALUES (?, ?)',
            [medicineId, timeSql]
          );
          const scheduledForUtc = toUtcDateTimeSql(localDateStr, timeSql, tzOffset);
          const [logRes] = await connection.execute(
            `INSERT INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status) VALUES (?, ?, ?, 'Pending')`,
            [careSpaceId, schedRes.insertId, scheduledForUtc]
          );
          createdSchedules.push({ schedule_id: schedRes.insertId, log_id: logRes.insertId, time_of_day: timeSql.slice(0, 5) });
        }
        await connection.commit();

        sendReminderSyncToElderly(careSpaceId, targetElderlyId, {
          action: 'MEDICINE_ADD',
          medicine_id: medicineId,
          medicine_name: parsedMed.name,
          dosage: parsedMed.dosage,
          schedules: JSON.stringify(createdSchedules),
        }).catch(() => {});

        const timesLabel = createdSchedules.map(s => s.time_of_day).join(', ');
        const answer = isEn
          ? `Medicine "${parsedMed.name}" (${parsedMed.dosage}) has been saved for ${timesLabel}.`
          : `ওষুধ "${parsedMed.name}" (${parsedMed.dosage}) প্রতিদিন ${timesLabel} সময়ের জন্য সেভ ও অ্যালার্ম সেট করা হয়েছে।`;

        return res.json({
          success: true,
          intent: 'add_medicine',
          action_taken: 'medicine_added',
          created_medicine: {
            id: medicineId,
            name: parsedMed.name,
            dosage: parsedMed.dosage,
            schedules: createdSchedules,
          },
          answer,
          is_grounded: true,
        });
      } catch (err) {
        try { await connection.rollback(); } catch (_) {}
        throw err;
      } finally {
        connection.release();
      }
    }

    // =========================================================================
    // 3. VOICE MARK MEDICINE AS TAKEN
    // =========================================================================
    if (commandType === 'mark_medicine_taken') {
      const { startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
      const [pendingLogs] = await pool.execute(
        `SELECT ml.id, m.name, m.dosage, TIME_FORMAT(ms.time_of_day, '%H:%i') as time_of_day
         FROM medicine_logs ml
         JOIN medicine_schedules ms ON ml.schedule_id = ms.id
         JOIN medicines m ON ms.medicine_id = m.id
         WHERE ml.care_space_id = ? AND m.elderly_id = ? AND ml.status = 'Pending'
           AND ml.scheduled_for >= ? AND ml.scheduled_for < ?
         ORDER BY ms.time_of_day ASC`,
        [careSpaceId, targetElderlyId, startUtcSql, endUtcSql]
      );

      if (pendingLogs.length === 0) {
        return res.json({
          success: true,
          intent: 'mark_medicine_taken',
          action_taken: 'no_pending_medicine',
          answer: isEn
            ? 'All scheduled medicines for today are already marked as taken!'
            : 'আজকের নির্ধারিত সবগুলো ওষুধ আগেই খাওয়া সম্পন্ন হয়েছে।',
          is_grounded: true,
        });
      }

      const lower = rawText.toLowerCase();
      const matchedLog = pendingLogs.find(l => lower.includes(String(l.name || '').toLowerCase())) || pendingLogs[0];
      await pool.execute(
        'UPDATE medicine_logs SET status = ?, action_time = NOW(), action_by = ? WHERE id = ?',
        ['Taken', userId, matchedLog.id]
      );

      const answer = isEn
        ? `Great! Marked "${matchedLog.name}" (${matchedLog.time_of_day}) as taken.`
        : `দারুণ! "${matchedLog.name}" (${matchedLog.time_of_day}) ওষুধ খাওয়া সম্পন্ন হিসেবে রেকর্ড করেছি।`;

      return res.json({
        success: true,
        intent: 'mark_medicine_taken',
        action_taken: 'medicine_taken',
        updated_log_id: matchedLog.id,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 4. VOICE SAVE MEMORY (Auto-save without manual form)
    // =========================================================================
    if (commandType === 'save_memory') {
      const cleanMemory = stripMemoryCommand(rawText);
      const [ins] = await pool.execute(
        'INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, extraction_status) VALUES (?, ?, ?, ?, ?, ?)',
        [careSpaceId, userId, targetElderlyId, cleanMemory, 'Other', 'pending']
      );
      const memoryId = ins.insertId;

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
        ? `Got it! I have saved this memory: "${cleanMemory}"`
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
    // 5. VOICE CANCEL REMINDER
    // =========================================================================
    if (commandType === 'cancel_reminder') {
      const [rems] = await pool.execute(
        `SELECT id, title FROM care_space_reminders
         WHERE care_space_id = ? AND is_active = TRUE AND (elderly_id = ? OR elderly_id IS NULL)
         ORDER BY id DESC`,
        [careSpaceId, targetElderlyId]
      );
      if (rems.length > 0) {
        const qTokens = rawText.toLowerCase().split(/\s+/).filter(w => w.length > 1);
        const match = rems.find(r => qTokens.some(t => String(r.title || '').toLowerCase().includes(t))) || rems[0];
        await pool.execute('UPDATE care_space_reminders SET is_active = FALSE WHERE id = ?', [match.id]);
        sendReminderSyncToElderly(careSpaceId, targetElderlyId, { action: 'CANCEL', reminder_id: match.id }).catch(() => {});
        return res.json({
          success: true,
          intent: 'cancel_reminder',
          action_taken: 'reminder_cancelled',
          cancelled_reminder_id: match.id,
          answer: isEn
            ? `Cancelled reminder "${match.title}".`
            : `"${match.title}" রিমাইন্ডারটি বন্ধ করে দেওয়া হয়েছে।`,
          is_grounded: true,
        });
      }
    }

    // =========================================================================
    // 6. VOICE REMINDER CREATION
    // =========================================================================
    if (commandType === 'create_reminder') {
      const fallbackParsed = parseReminderFallback(rawText);
      const title = fallbackParsed.title;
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
    // 7. VOICE APP NAVIGATION
    // =========================================================================
    if (commandType === 'navigate_screen') {
      const target = detectNavigationTarget(rawText);
      const labelsBn = {
        timeline: 'আপনার স্মৃতির টাইমলাইন খুলে দিচ্ছি।',
        medicines: 'আজকের ওষুধের তালিকা খুলে দিচ্ছি।',
        medical_card: 'জরুরি মেডিকেল কার্ড খুলে দিচ্ছি।',
        alerts: 'অ্যালার্ট কেন্দ্র খুলে দিচ্ছি।',
        profile: 'প্রোফাইল পাতা খুলে দিচ্ছি।',
        report: 'ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট খুলে দিচ্ছি।',
      };
      return res.json({
        success: true,
        intent: 'navigate_screen',
        action_taken: 'navigate',
        navigate_to: target,
        answer: isEn ? `Opening ${target} for you.` : (labelsBn[target] || 'পাতাটি খুলে দিচ্ছি।'),
        is_grounded: true,
      });
    }

    // =========================================================================
    // 8. VOICE CALL CAREGIVER / DOCTOR
    // =========================================================================
    const { contacts, profile } = await fetchCareContacts(careSpaceId, targetElderlyId);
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
    // 9. STRUCTURED CARE Q&A (Medicines, Reminders, Summary, Doctor/Profile)
    // =========================================================================
    const qLower = rawText.toLowerCase();

    // 9A. Daily Summary Query
    if (['সামারি', 'সারাংশ', 'সারাদিন', 'আজকের অবস্থা', 'summary', 'today status'].some(k => qLower.includes(k))) {
      const [sumRows] = await pool.execute(
        'SELECT summary_text FROM daily_summaries WHERE care_space_id = ? AND elderly_id = ? ORDER BY summary_date DESC LIMIT 1',
        [careSpaceId, targetElderlyId]
      );
      if (sumRows.length > 0 && sumRows[0].summary_text) {
        return res.json({ success: true, intent: 'daily_summary', answer: sumRows[0].summary_text, is_grounded: true });
      }
    }

    // 9B. Medicines Query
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
        [careSpaceId, targetElderlyId, startUtcSql, endUtcSql]
      );
      if (medLogs.length > 0) {
        const pending = medLogs.filter(l => l.status === 'Pending');
        let answer;
        if (pending.length > 0) {
          const listStr = pending.slice(0, 4).map(p => `${p.name} (${p.dosage || '১টি'} - ${p.time_of_day})`).join(', ');
          answer = isEn
            ? `Upcoming medicines today: ${listStr}.`
            : `আজকের বাকি থাকা ওষুধগুলো হলো: ${listStr}।`;
        } else {
          answer = isEn
            ? `All ${medLogs.length} scheduled medicines for today have already been taken.`
            : `আজকের নির্ধারিত সবগুলো (${medLogs.length}টি) ওষুধ খাওয়া সম্পন্ন হয়েছে।`;
        }
        return res.json({ success: true, intent: 'medication', answer, is_grounded: true });
      }
    }

    // 9C. Reminders Query
    if (['রিমাইন্ডার', 'রুটিন', 'reminder', 'routine'].some(k => qLower.includes(k))) {
      const [rems] = await pool.execute(
        `SELECT title, time_of_day FROM care_space_reminders
         WHERE care_space_id = ? AND is_active = TRUE AND (elderly_id = ? OR elderly_id IS NULL)
         ORDER BY time_of_day ASC LIMIT 5`,
        [careSpaceId, targetElderlyId]
      );
      if (rems.length > 0) {
        const listStr = rems.map(r => `${r.title} (${r.time_of_day})`).join(', ');
        const answer = isEn ? `Active reminders: ${listStr}.` : `আজকের রিমাইন্ডারগুলো হলো: ${listStr}।`;
        return res.json({ success: true, intent: 'reminder_query', answer, is_grounded: true });
      }
    }

    // 9D. Profile / Doctor / Blood Group / Emergency Contact Query
    if (['ডাক্তার', 'ব্লাড', 'রক্ত', 'অ্যালার্জি', 'জরুরি', 'ফোন', 'নম্বর', 'নাম্বার', 'কেয়ারগিভার', 'doctor', 'blood', 'allergy', 'phone', 'contact', 'caregiver'].some(k => qLower.includes(k))) {
      const parts = [];
      if (qLower.includes('ডাক্তার') || qLower.includes('doctor')) {
        if (profile?.primary_doctor_name || profile?.primary_doctor_phone) {
          parts.push(isEn
            ? `Doctor: ${profile.primary_doctor_name || 'assigned doctor'}${profile.primary_doctor_phone ? ` (${profile.primary_doctor_phone})` : ''}.`
            : `চিকিৎসকের নাম ${profile.primary_doctor_name || 'সংরক্ষিত'}${profile.primary_doctor_phone ? `, ফোন: ${profile.primary_doctor_phone}` : ''}।`);
        }
      }
      if (qLower.includes('ব্লাড') || qLower.includes('রক্ত') || qLower.includes('blood')) {
        if (profile?.blood_group) {
          parts.push(isEn ? `Blood group: ${profile.blood_group}.` : `রক্তের গ্রুপ হলো ${profile.blood_group}।`);
        }
      }
      if (qLower.includes('অ্যালার্জি') || qLower.includes('allergy')) {
        if (profile?.allergies) {
          parts.push(isEn ? `Allergies: ${profile.allergies}.` : `অ্যালার্জি: ${profile.allergies}।`);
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
    // 10. GROUNDED MEMORY Q&A + PHOTO + CONFUSION DETECTION
    // =========================================================================
    const [memories] = await pool.execute(
      `SELECT id, raw_text, category, created_at
       FROM memories
       WHERE care_space_id = ? AND (elderly_id = ? OR elderly_id IS NULL)
       ORDER BY id DESC LIMIT 200`,
      [careSpaceId, targetElderlyId]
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
    const intent = aiResult.intent || 'question';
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

    let matchedImageData = null;
    if (isGrounded && matchedMemoryId) {
      try {
        const [imgRows] = await pool.execute('SELECT image_data FROM memories WHERE id = ? LIMIT 1', [matchedMemoryId]);
        if (imgRows.length > 0 && imgRows[0].image_data) {
          matchedImageData = imgRows[0].image_data;
        }
      } catch (_) {}
    }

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
