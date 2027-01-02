const express = require('express');
const pool = require('../db');
const { recordMood, latestPerDay, shiftDate, localDate } = require('../utils/mood');
const { generateSummaryForElderly } = require('./summaries');
const { getFamilyCode } = require('../utils/familyCode');
const reminisce = require('../utils/reminisce');
const auth = require('../middleware/auth');
const aiClient = require('../aiClient');
const { sendAlertPushToCaregivers, sendReminderSyncToElderly, sendSosAlarmToCaregivers } = require('../firebase');
const { parseTzOffset, getLocalDayBounds, toUtcDateTimeSql } = require('../utils/timeUtils');

const router = express.Router();

const nfc = (s) => String(s || '').normalize('NFC');

/**
 * True when `term` occurs in `text` at the START of a word. Plain substring matching
 * made "জাপানি" (Japanese) match "পানি" (water) and "মাইক্রোফোন" match "ফোন".
 * Suffixes after the term are allowed so inflected Bengali words still match
 * (e.g. "মাথাব্যথায়" matches "মাথাব্যথা").
 */
function hasWord(text, term) {
  const t = nfc(text).toLowerCase();
  const k = nfc(term).toLowerCase().trim();
  if (!k) return false;
  let i = t.indexOf(k);
  while (i !== -1) {
    const prev = i === 0 ? '' : t[i - 1];
    if (!prev || !/[\u0980-\u09FFa-z0-9]/i.test(prev)) return true;
    i = t.indexOf(k, i + 1);
  }
  return false;
}

// First-person / "where is" questions are about the user's own life and must be answered
// from their saved memories only, never from Wikipedia.
const PERSONAL_TERMS = ['আমার', 'আমি', 'আমাকে', 'আমায়', 'আমাদের', 'কোথায়', 'কোথায়', 'রেখেছি', 'my', 'mine', 'where'];
function isPersonalQuestion(text) {
  return PERSONAL_TERMS.some(k => hasWord(text, k));
}

// Words that refer to the patient (relation / honorific) rather than to the content.
const TARGET_WORDS = 'সাহেব|সাহেবা|ভাই|ভাইয়া|আপা|দাদু|দাদি|দাদা|নানু|নানি|নানা|চাচা|চাচী|খালা|খালু|মামা|মামী|ফুফু|আব্বা|আব্বু|আম্মা|আম্মু|বাবা|মা|রোগী|পেশেন্ট';
const BN_B = '(?<![\\w\\u0980-\\u09FF])';
const BN_E = '(?![\\w\\u0980-\\u09FF])';

/**
 * Removes the part of a command that says WHO it is for ("রহিম সাহেবের জন্য",
 * "আব্বাকে", "for Rahim"), so a caregiver's command saves "তাঁর পাসপোর্ট আলমারিতে"
 * instead of "রহিম সাহেবের জন্য মনে রাখো: ...", and medicine names / reminder titles
 * do not contain the patient's name.
 */
function stripTargetPhrases(text, patientName = '', { leadingOnly = false } = {}) {
  const words = nfc(TARGET_WORDS);
  let t = nfc(text).trim();
  const first = String(patientName || '').trim().split(/\s+/)[0] || '';
  const nameAlt = first.length >= 2 ? `|${first.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}` : '';
  // "<name> সাহেবের জন্য", "আব্বার জন্য", "Rahim-এর জন্য" (only when it names a person)
  t = t.replace(
    new RegExp(`${leadingOnly ? '^\\s*' : BN_B}(?:[^\\s:,।]+\\s+)?(?:${words}${nameAlt})(?:-?এর|ের|র)?\\s+জন্য${BN_E}\\s*[:,-]?\\s*`, 'giu'),
    ' '
  );
  // Memories keep everything after a leading "for <person>" part: in
  // "ছেলে আব্বাকে ডাক্তারের কাছে নিয়ে যাবে" the person is content, not the target.
  if (leadingOnly) return t.replace(/\s+/g, ' ').trim();
  // "<name> সাহেবকে", "আব্বাকে", "দাদুকে"
  t = t.replace(new RegExp(`${BN_B}(?:[^\\s:,।]+\\s+)?(?:${words})(?:কে|কেও)${BN_E}`, 'giu'), ' ');
  if (first.length >= 2) {
    t = t.replace(new RegExp(`${BN_B}${first.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}(?:'s|-?এর|-?ের|-?কে|-?র)?${BN_E}`, 'giu'), ' ');
  }
  t = t.replace(/\bfor (?:my )?(?:father|mother|dad|mom|grandpa|grandma|grandfather|grandmother|the patient)\b/gi, ' ');
  // "remind dad to walk" / "remind Rahim to walk" (name already removed above) -> "remind me to walk",
  // so the reminder title is the task alone.
  t = t.replace(/\s+/g, ' ');
  t = t.replace(/\bremind\s+(?:him|her|them|(?:my\s+)?(?:father|mother|dad|daddy|mom|mum|papa|mama|abba|abbu|amma|ammu|grandpa|grandma|grandfather|grandmother|granny|nana|nani|dada|dadi|the patient))\b/gi, 'remind me');
  t = t.replace(/\bremind\s+(?=to\b|about\b)/gi, 'remind me ');
  return t.replace(/\s+/g, ' ').replace(/^[\s:,।-]+/, '').trim();
}

/** "প্রেসার মাপার কথা" -> "প্রেসার মাপা"; "হাঁটতে যাওয়ার কথা" -> "হাঁটতে যাওয়া". */
function tidyReminderTitle(title) {
  let t = nfc(title).trim();
  t = t.replace(new RegExp(`(\\S+?)র\\s+${nfc('কথা')}$`, 'u'), '$1');
  t = t.replace(new RegExp(`\\s+${nfc('কথা')}$`, 'u'), '');
  // Verbal nouns in the genitive at the end: "নামাজ পড়ার" -> "নামাজ পড়া",
  // "ঘুমানোর" -> "ঘুমানো", "ব্যাংকে যাওয়ার" -> "ব্যাংকে যাওয়া". Only known verb stems, so
  // nouns such as "বাজার" are left alone.
  t = t.replace(new RegExp(nfc('(ানো|ওয়া|য়া|পড়া|করা|দেখা|মাপা|হাঁটা|ধরা|নেওয়া|দেওয়া|খোলা|পরা|ধোয়া|খাওয়া|যাওয়া)র$'), 'u'), '$1');
  // English leftovers once the time is cut out: "drink water at" -> "drink water".
  t = t.replace(/\s+(?:at|on|by|from|every|daily)\s*$/iu, '');
  t = t.replace(/^(?:to|that)\s+/iu, '');
  return t.trim();
}

// Voice commands that mutate Care Space / Elderly data.
const MUTATING_COMMANDS = new Set([
  'add_medicine', 'mark_medicine_taken', 'skip_medicine', 'delete_medicine', 'edit_medicine',
  'delete_memory', 'edit_memory', 'save_memory', 'cancel_reminder', 'edit_reminder', 'create_reminder',
  'record_mood', 'log_calm', 'ack_alerts', 'update_profile',
]);

// Bilingual / phonetic aliases for common medicines so Bengali speech input ("এমলোডিপিন")
// matches English prescriptions ("Amlodipine") and vice versa.
const MED_ALIASES = [
  ['নাপা', 'napa'],
  ['প্যারাসিটামল', 'paracetamol'],
  ['এমলোডিপিন', 'অ্যামলোডিপিন', 'amlodipine'],
  ['মেটফরমিন', 'মেটফর্মিন', 'metformin'],
  ['লোসারটান', 'লসারটান', 'losartan'],
  ['সেকলো', 'seclo'],
  ['ওমিপ্রাজল', 'অমিপ্রাজল', 'omeprazole'],
  ['ইনসুলিন', 'insulin'],
  ['ভিটামিন', 'vitamin'],
  ['এসপিরিন', 'aspirin'],
  ['অ্যাটোরভাস্ট্যাটিন', 'atorvastatin'],
  ['সারজেল', 'sergel'],
  ['ম্যাক্সপ্রো', 'maxpro'],
].map(group => group.map(w => nfc(w).toLowerCase()));

function expandMedicineSearchText(raw) {
  let out = nfc(raw).toLowerCase();
  for (const group of MED_ALIASES) {
    if (group.some(alias => out.includes(alias))) {
      out += ` ${group.join(' ')}`;
    }
  }
  return out;
}

function medicineMatchesText(medName, rawText) {
  const nameLower = nfc(medName).toLowerCase().trim();
  if (!nameLower) return false;
  const expandedQuery = expandMedicineSearchText(rawText);
  const firstWord = nameLower.split(/\s+/)[0];
  if (expandedQuery.includes(nameLower) || (firstWord.length >= 3 && hasWord(expandedQuery, firstWord))) {
    return true;
  }
  const expandedName = expandMedicineSearchText(nameLower);
  return MED_ALIASES.some(group => group.some(a => expandedName.includes(a)) && group.some(a => expandedQuery.includes(a)));
}

// Generic command words that must not be used to decide WHICH item a voice command refers to.
const PICK_STOPWORDS = new Set([
  'আমার', 'আমি', 'এই', 'ওই', 'সেই', 'টা', 'টি', 'দাও', 'দিন', 'দিও', 'কর', 'করো', 'করুন', 'করে', 'ফেলো', 'ফেলুন',
  'মুছে', 'মুছ', 'ডিলিট', 'বাদ', 'বন্ধ', 'বাতিল', 'এডিট', 'আপডেট', 'বদলে', 'পরিবর্তন', 'লেখো', 'লিখো',
  'ওষুধ', 'ওষুধট', 'ওষুধের', 'মেডিসিন', 'স্মৃতি', 'মেমোরি', 'রিমাইন্ডার', 'অ্যালার্ম', 'কথা', 'মনে', 'করানো', 'করানোর',
  'সময়', 'সময়', 'টায়', 'থেকে', 'আর', 'না', 'নেই', 'হবে',
  'delete', 'remove', 'cancel', 'stop', 'edit', 'update', 'change', 'my', 'the', 'a', 'an', 'this', 'that',
  'medicine', 'medicines', 'memory', 'memories', 'reminder', 'reminders', 'alarm', 'please', 'to', 'for', 'at',
].map(s => nfc(s).toLowerCase()));

/**
 * Decides which saved item a voice command refers to, without guessing.
 * - exactly one item exists            -> that item
 * - the item's full name/text is said   -> that item (if unique)
 * - one item wins on distinctive words  -> that item
 * otherwise returns item=null so the caller asks the user to be specific
 * (never silently falls back to "the most recent one").
 */
function pickReferencedItem(items, getText, rawText) {
  if (!Array.isArray(items) || items.length === 0) return { item: null };
  if (items.length === 1) return { item: items[0] };
  const lower = expandMedicineSearchText(rawText);

  const exact = items.filter(it => {
    const t = nfc(getText(it)).toLowerCase().trim();
    return t.length > 1 && lower.includes(t);
  });
  if (exact.length === 1) return { item: exact[0] };

  const tokens = lower
    .replace(/[.,!?।:;"'()\-]/g, ' ')
    .split(/\s+/)
    .map(w => nfc(normalizeBnToken(w)))
    .filter(t => t.length > 1 && !PICK_STOPWORDS.has(t));
  if (tokens.length === 0) return { item: null };

  let best = null;
  let bestScore = 0;
  let tie = false;
  for (const it of items) {
    const text = expandMedicineSearchText(getText(it));
    const score = tokens.reduce((acc, t) => acc + (text.includes(t) ? 1 : 0), 0);
    if (score > bestScore) { best = it; bestScore = score; tie = false; }
    else if (score === bestScore && score > 0) tie = true;
  }
  return bestScore > 0 && !tie ? { item: best } : { item: null };
}

// ---------------------------------------------------------------------------
// Spoken numbers. Speech recognisers return "সাড়ে নয়টায়" / "দুপুর একটায়" rather than
// digits, so times are rewritten as digits before commands are parsed.
// ---------------------------------------------------------------------------
const BN_NUMBER_WORDS = [
  ['এগারো', 11], ['এগারটা', 11], ['বারো', 12], ['বারটা', 12], ['দশ', 10], ['নয়', 9], ['নটা', 9], ['আট', 8],
  ['সাত', 7], ['ছয়', 6], ['ছ', 6], ['পাঁচ', 5], ['চার', 4], ['তিন', 3], ['দুই', 2], ['দু', 2], ['এক', 1],
].map(([w, n]) => [nfc(w), n]);
const EN_NUMBER_WORDS = [
  ['eleven', 11], ['twelve', 12], ['ten', 10], ['nine', 9], ['eight', 8], ['seven', 7], ['six', 6],
  ['five', 5], ['four', 4], ['three', 3], ['two', 2], ['one', 1],
];

function normalizeSpokenNumbers(text) {
  let t = nfc(text);
  const words = BN_NUMBER_WORDS.map(([w]) => w).join('|');
  const num = w => (BN_NUMBER_WORDS.find(([x]) => x === w) || [, null])[1];
  const TA = nfc('(টায়|টার|টা)');
  // সাড়ে নয়টা -> 9:30টা, সোয়া আটটা -> 8:15টা, পৌনে আটটা -> 7:45টা
  t = t.replace(new RegExp(`${nfc('সাড়ে')}\\s*(${words})${TA}`, 'gu'), (_, w, ta) => `${num(w)}:30${ta}`);
  t = t.replace(new RegExp(`${nfc('সোয়া')}\\s*(${words})${TA}`, 'gu'), (_, w, ta) => `${num(w)}:15${ta}`);
  t = t.replace(new RegExp(`${nfc('পৌনে')}\\s*(${words})${TA}`, 'gu'), (_, w, ta) => `${(num(w) + 11) % 12 || 12}:45${ta}`);
  // Digits with the same prefixes: সাড়ে ৯টায় -> 9:30টায়
  t = bnToAsciiDigits(t)
    .replace(new RegExp(`${nfc('সাড়ে')}\\s*(\\d{1,2})${TA}`, 'gu'), '$1:30$2')
    .replace(new RegExp(`${nfc('সোয়া')}\\s*(\\d{1,2})${TA}`, 'gu'), '$1:15$2')
    .replace(new RegExp(`${nfc('পৌনে')}\\s*(\\d{1,2})${TA}`, 'gu'), (_, h, ta) => `${(Number(h) + 11) % 12 || 12}:45${ta}`);
  // নয়টায় -> 9টায়. Bare "টা/টার" is converted only after a part of the day ("রাত দশটা")
  // or before "বাজে", because "একটা ওষুধ" means "one medicine", not 1 o'clock.
  const PERIOD = nfc('(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|ভোর)(?:ে|এ)?');
  t = t.replace(new RegExp(`${BN_B}(${words})(${nfc('টায়')})`, 'gu'), (_, w, ta) => `${num(w)}${ta}`);
  t = t.replace(new RegExp(`(${PERIOD}\\s+)(${words})(${nfc('টার|টা')})`, 'gu'), (_, p, w, ta) => `${p}${num(w)}${ta}`);
  t = t.replace(new RegExp(`${BN_B}(${words})(${nfc('টা')})(?=\\s*${nfc('বাজ')})`, 'gu'), (_, w, ta) => `${num(w)}${ta}`);
  // "at nine pm" / "nine o'clock"
  t = t.replace(new RegExp(`\\b(${EN_NUMBER_WORDS.map(([w]) => w).join('|')})(\\s*(?:am|pm|a\\.m\\.|p\\.m\\.|o'clock))`, 'gi'),
    (_, w, rest) => `${EN_NUMBER_WORDS.find(([x]) => x === w.toLowerCase())[1]}${rest}`);
  return t;
}

// ---------------------------------------------------------------------------
// Memory grounding. An answer may only come from a saved memory when every key word of
// the question is in that memory. Matching on one shared generic word produced
// "আমার নাতির নাম কি" -> "মেয়ের নাম সুমি" and "আমার ঘড়ি কোথায়" -> an unrelated memory.
// ---------------------------------------------------------------------------
// English / Banglish words a patient may use for things saved in Bengali (and back).
const LEXICON = Object.entries({
  'চশমা': ['glasses', 'spectacles', 'specs', 'chosma', 'chashma', 'choshma', 'আইগ্লাস'],
  'চাবি': ['key', 'keys', 'chabi', 'chabhi', 'তালা', 'তালার', 'lock'],
  'মানিব্যাগ': ['wallet', 'purse', 'manibag', 'টাকা', 'পয়সা', 'নগদ', 'money', 'cash', 'taka', 'poysa'],
  'ঘড়ি': ['watch', 'clock', 'ghori'],
  'হাতঘড়ি': ['wristwatch'],
  'ফোন': ['phone', 'mobile', 'cellphone', 'মোবাইল', 'হ্যান্ডসেট'],
  'ওষুধ': ['medicine', 'medicines', 'tablet', 'pill', 'pills', 'oshudh', 'oshud', 'ট্যাবলেট', 'ক্যাপসুল', 'সিরাপ', 'বড়ি'],
  'পাসপোর্ট': ['passport', 'আইডি', 'nid', 'এনআইডি', 'কাগজপত্র', 'দলিল'],
  'ছাতা': ['umbrella', 'chata'],
  'লাঠি': ['stick', 'cane', 'lathi'],
  'ছেলে': ['son', 'chele', 'পুত্র'],
  'মেয়ে': ['daughter', 'meye', 'কন্যা'],
  'নাতি': ['grandson', 'nati', 'নাতনি', 'granddaughter', 'natni'],
  'নাতনি': ['granddaughter', 'natni'],
  'স্ত্রী': ['wife', 'stri'],
  'স্বামী': ['husband', 'shami'],
  'ডাক্তার': ['doctor', 'daktar', 'dr', 'চিকিৎসক', 'হাসপাতাল', 'হসপিটাল', 'ক্লিনিক'],
  'অ্যাপয়েন্টমেন্ট': ['appointment', 'এপয়েন্টমেন্ট', 'অ্যাপোয়েন্টমেন্ট', 'সিরিয়াল'],
  'রিপোর্ট': ['report', 'reports'],
  'ফাইল': ['file', 'folder', 'ফোল্ডার'],
  'চেক': ['cheque', 'check'],
  'বই': ['book', 'boi'],
  'ইনসুলিন': ['insulin'],
  'আলমারি': ['almirah', 'wardrobe', 'cupboard', 'almari', 'ড্রয়ার', 'drawer', 'তাক', 'shelf', 'কাবার্ড', 'টেবিল'],
  'চার্জার': ['charger', 'cable', 'তার', 'কেবল'],
  'নাম': ['name', 'nam'],
  'জন্মদিন': ['birthday'],
  'টাকা': ['money', 'cash', 'taka', 'পয়সা', 'মানিব্যাগ', 'wallet'],
  'ব্যাগ': ['bag'],
  'জুতা': ['shoes', 'shoe', 'juta'],
  'দাঁত': ['teeth', 'denture', 'dentures'],
  'বাসা': ['house', 'home', 'basha', 'বাড়ি', 'ঘর', 'রুম'],
}).reduce((map, [canon, alts]) => {
  // Same reduced form as groundTokens() produces for Bengali words ("মেয়ে" -> "মেয়").
  const c = nfc(normalizeBnToken(nfc(canon)));
  map.set(nfc(canon), c);
  map.set(c, c);
  for (const a of alts) {
    map.set(nfc(a).toLowerCase(), c);
    map.set(nfc(normalizeBnToken(nfc(a))), c);
  }
  return map;
}, new Map());

// Words that carry no meaning for "which memory is this about".
const GROUND_STOP = new Set([
  'আমার', 'আমি', 'আমাকে', 'আমাদের', 'তুমি', 'তোমার', 'আপনি', 'আপনার', 'সে', 'তার', 'তাঁর', 'এই', 'ওই', 'সেই',
  'কি', 'কী', 'কে', 'কার', 'কাকে', 'কোথায়', 'কই', 'কোথা', 'কবে', 'কখন', 'কয়টা', 'কয়টায়', 'কত', 'কেন', 'কোন', 'কোনটা', 'কেমন',
  'বলো', 'বলুন', 'বলতো', 'জানাও', 'মনে', 'আছে', 'আছ', 'ছিল', 'ছিলো', 'হবে', 'হয়', 'হয়েছে', 'থাকে', 'থাক', 'থাকবে',
  'রাখা', 'রেখেছি', 'রেখেছে', 'রেখেছিলাম', 'রাখছি', 'রাখলাম', 'রাখি', 'রাখো', 'করে', 'করা', 'করি', 'করছি', 'খুঁজে', 'পাচ্ছি', 'পাচ্ছি না', 'না',
  'আসবে', 'আসে', 'আসবেন', 'যাবে', 'যাব', 'খাওয়া', 'খাব', 'খেতে', 'উচিত', 'দরকার', 'টা', 'টি', 'আর', 'ও', 'এবং',
  'যে', 'তো', 'যেন', 'রে', 'গো', 'শোনো', 'শুনুন', 'আচ্ছা', 'একটু', 'খুব', 'আবার', 'এখন', 'সাথে', 'সঙ্গে', 'দেখা', 'করতে', 'হবে',
  'লাগবে', 'পারব', 'পারি', 'দিতে', 'নিতে', 'দিয়ে', 'নিয়ে', 'জন্য', 'থেকে', 'রাখলাম', 'রাখছিলাম', 'খুঁজে', 'পাচ্ছি', 'পাচ্ছিনা', 'হারিয়ে', 'গেছে',
  'জিনিস', 'জিনিসটা', 'জিনিসপত্র',
  'হয়', 'হয়েছিল', 'থাকে', 'থাকেন', 'করবো', 'দেখতে', 'কাছে',
  'where', 'what', 'when', 'who', 'whom', 'which', 'how', 'is', 'are', 'was', 'were', 'my', 'me', 'i', 'the', 'a', 'an', 'thing', 'stuff',
  'did', 'do', 'does', 'put', 'kept', 'keep', 'left', 'find', 'can', 'cant', 'please', 'tell', 'of', 'in', 'on', 'at', 'to',
  'amar', 'ami', 'kothay', 'kothai', 'koi', 'ki', 'kobe', 'ke', 'ache', 'rekhechi', 'rakhsi', 'rakhchi', 'bolo',
].flatMap(w => [nfc(w).toLowerCase(), nfc(normalizeBnToken(nfc(w)))]));

function groundTokens(text) {
  return nfc(text).toLowerCase()
    .replace(/[.,!?।:;"'“”()\-–]/g, ' ')
    .split(/\s+/)
    .filter(Boolean)
    .map(w => /^[a-z']+$/.test(w) ? w.replace(/'s$|s'$/, '') : w)
    .map(w => LEXICON.get(w) || (/^[a-z]+s$/.test(w) && LEXICON.get(w.slice(0, -1))) || LEXICON.get(nfc(normalizeBnToken(w))) || nfc(normalizeBnToken(w)))
    .filter(w => w.length > 1 && !GROUND_STOP.has(w));
}

/**
 * Picks the saved memory that answers the question, or null. A memory qualifies only
 * when it contains every key word of the question (a word may also appear inside a
 * longer memory word, e.g. "ঘড়ি" in "হাতঘড়ি"). Among qualifying memories the most
 * recent one wins (newer information replaces older).
 */
function groundMemory(question, memories) {
  const qTokens = [...new Set(groundTokens(question))];
  if (qTokens.length === 0) return null;
  let best = null;
  for (const m of memories) {
    const mTokens = new Set(groundTokens(m.raw_text || ''));
    const mJoined = [...mTokens].join(' ');
    const hits = qTokens.filter(t => mTokens.has(t) || (t.length >= 3 && mJoined.includes(t))).length;
    // Every key word must match; with 4+ words one leftover generic word is tolerated.
    const covered = hits === qTokens.length || (qTokens.length >= 4 && hits >= qTokens.length - 1);
    if (covered && (!best || Number(m.id) > Number(best.id))) best = m;
  }
  return best;
}

// ---------------------------------------------------------------------------
// Ask back when a personal question cannot be answered. Instead of only saying "I
// don't know", the assistant asks the person to tell it, and turns a short reply
// ("রাকিব") into a complete memory ("আমার ছেলের নাম রাকিব").
// ---------------------------------------------------------------------------
const DONT_KNOW_REPLIES = ['জানি না', 'জানিনা', 'মনে নেই', 'মনে নাই', 'মনে পড়ছে না', 'মনে পড়ছেনা', 'মনে করতে পারছি না', 'মনে করতে পারছিনা', 'ভুলে গেছি', 'জানা নেই', 'বলতে পারব না',
  "i don't know", 'dont know', "don't remember", "can't remember", 'cannot remember', 'forgot', 'not sure', 'no idea']
  .map(w => nfc(w).toLowerCase());

function parseUnknownQuestion(question) {
  const q = nfc(question).trim().replace(/[?？!।.]+$/u, '').trim();
  const R = (src) => new RegExp(nfc(src), 'iu');
  let m;
  if ((m = q.match(R('^(.+?)\\s+নাম\\s+(?:কি|কী)(?:\\s+ছিল)?$')))) return { kind: 'name', lang: 'bn', subject: m[1] };
  if ((m = q.match(R('^(.+?)\\s+(?:কি|কী)$')))) return { kind: 'what', lang: 'bn', subject: m[1] };
  if ((m = q.match(R('^(.+?)\\s+(?:কোথায়|কই)(?:\\s+(?:আছে|রেখেছি|রাখা আছে|রাখছি|রেখেছিলাম|থাকে))?$')))) return { kind: 'where', lang: 'bn', subject: m[1] };
  if ((m = q.match(R('^(.+?)\\s+(কবে|কখন|কয়টায়)(?:\\s+(.+))?$')))) return { kind: 'when', lang: 'bn', subject: m[1], tail: m[3] || '' };
  if ((m = q.match(R('^(.+?)\\s+কে(?:\\s+হয়)?$')))) return { kind: 'who', lang: 'bn', subject: m[1] };
  if ((m = q.match(/^what(?:'s| is) (?:my |the )?(.+?)(?:'s|s'|s)? name$/i))) return { kind: 'name', lang: 'en', subject: m[1] };
  if ((m = q.match(/^where (?:is|are|did i (?:put|keep|leave)) (?:my |the )?(.+)$/i))) return { kind: 'where', lang: 'en', subject: m[1] };
  if ((m = q.match(/^when (?:is|was|will) (?:my |the )?(.+)$/i))) return { kind: 'when', lang: 'en', subject: m[1] };
  if ((m = q.match(/^who is (.+)$/i))) return { kind: 'who', lang: 'en', subject: m[1] };
  return { kind: 'generic', lang: /[ঀ-৿]/.test(q) ? 'bn' : 'en', subject: '' };
}

/** "আমার ছেলের" -> "আপনার ছেলের"; "my son" -> "your son" (for speaking back to the user). */
function toSecondPerson(text) {
  return nfc(text)
    .replace(new RegExp(`${BN_B}${nfc('আমার')}${BN_E}`, 'gu'), nfc('আপনার'))
    .replace(new RegExp(`${BN_B}${nfc('আমাকে')}${BN_E}`, 'gu'), nfc('আপনাকে'))
    .replace(new RegExp(`${BN_B}${nfc('আমি')}${BN_E}`, 'gu'), nfc('আপনি'))
    .replace(/\bmy\b/gi, 'your')
    .replace(/\bI\b/g, 'you');
}

function buildAskBack(question, isEn) {
  const spec = parseUnknownQuestion(question);
  const s2 = toSecondPerson(spec.subject || '');
  if (isEn) {
    switch (spec.kind) {
      case 'name': return `I don't know your ${spec.subject}'s name yet. What is it? Tell me and I'll remember it for you.`;
      case 'where': return `I don't have where your ${spec.subject} is saved yet. Where did you keep it? Tell me and I'll remember it, so I can remind you next time.`;
      case 'when': return `I don't know when your ${spec.subject} is yet. If you tell me, I'll remember it for you.`;
      case 'who': return `I don't know who ${s2 || 'that'} is yet. Could you tell me? I'll remember it.`;
      default: return "I don't know that yet. If you tell me, I'll remember it for you. Would you like to tell me now?";
    }
  }
  // The canonical abstention sentence comes first (the system never invents an answer),
  // then a natural question so the person can teach it.
  const NO = 'এই তথ্য আমার কাছে নেই।';
  switch (spec.kind) {
    case 'name': return `${NO} ${s2} নাম কী, বলবেন? বলে দিলে আমি মনে রেখে দেব, পরে জিজ্ঞেস করলেই বলে দিতে পারব।`;
    case 'where': return `${NO} ${s2} কোথায় রেখেছেন, মনে পড়লে বলুন — আমি মনে রেখে দেব। খুঁজে না পেলে পরিবারের কাউকে একবার জিজ্ঞেস করে দেখতে পারেন।`;
    case 'when': return `${NO} ${[s2, 'কবে', toSecondPerson(spec.tail || '')].filter(Boolean).join(' ')}, জানলে বলে দিন — আমি মনে রেখে দেব।`;
    case 'what': return `${NO} ${s2} কী, বলবেন? আমি মনে রেখে দেব।`;
    case 'who': return `${NO} ${s2} আপনার কে হন, বলবেন? আমি মনে রেখে দেব।`;
    default: return `${NO} আপনি বলে দিলে আমি মনে রেখে দেব — বলবেন?`;
  }
}

/**
 * Turns the reply to an ask-back into a memory. Short replies are completed from the
 * original question; longer, self-contained sentences are kept as said.
 */
function composeMemoryFromReply(question, reply) {
  const r = nfc(reply).trim().replace(/[।.!]+$/u, '').trim();
  const words = r.split(/\s+/).filter(Boolean);
  const spec = parseUnknownQuestion(question || '');
  if (spec.kind === 'generic' || !spec.subject || words.length > 4) return r;
  // A reply that names its own subject ("আমার ছাতা দরজার পিছনে") is a new memory,
  // not the answer to the question that was asked.
  // ("রাকিব কে?" -> "আমার ছেলে" is still an answer, so "who" questions are excluded.)
  if (spec.kind !== 'who' && (hasWord(r, 'আমার') || /\bmy\b/i.test(r))) return r;
  // The reply already names the subject ("আমার ছেলের নাম রাকিব") -> keep it.
  const subjectKeys = groundTokens(spec.subject);
  if (subjectKeys.length && subjectKeys.every(k => groundTokens(r).includes(k))) return r;
  if (spec.lang === 'en') {
    switch (spec.kind) {
      case 'name': return `My ${spec.subject}'s name is ${r}`;
      case 'where': return `My ${spec.subject} is ${/^(in|on|at|under|inside|behind|near|beside)\b/i.test(r) ? '' : 'in '}${r}`.replace(/\s+/g, ' ');
      case 'when': return `My ${spec.subject} is ${r}`;
      default: return `${spec.subject} is ${r}`;
    }
  }
  switch (spec.kind) {
    case 'name': return `${spec.subject} নাম ${r}`;
    case 'where': return /রাখা|আছে|থাকে|রেখেছি|রাখি/u.test(r) ? `${spec.subject} ${r}` : `${spec.subject} ${r} রাখা আছে`;
    case 'when': return [spec.subject, r, spec.tail].filter(Boolean).join(' ');
    case 'who':
    case 'what': return `${spec.subject} ${r}`;
    default: return r;
  }
}

function listForPrompt(items, getText, max = 5) {
  return items.slice(0, max).map(it => `"${String(getText(it) || '').slice(0, 60)}"`).join(', ');
}

const SAVE_PHRASES = [
  'সেভ করে রাখ', 'সেভ করে দাও', 'সেভ কর', 'সেভ রাখ', 'সেভ দাও', 'সংরক্ষণ কর',
  'সংরক্ষণ করে রাখ', 'মনে রাখ', 'মনে রেখো', 'লিখে রাখ', 'নোট কর', 'নোট করে রাখ',
  'মেমোরিতে রাখ', 'মেমোরি সেভ', 'মেমোরি অ্যাড', 'মেমোরি যোগ', 'মেমোরি সেট',
  'স্মৃতি সেভ', 'স্মৃতি অ্যাড', 'স্মৃতি যোগ', 'স্মৃতি রাখ', 'স্মৃতি সেট',
  'save this', 'save memory', 'add memory', 'remember this', 'remember that',
  'note this', 'keep this in memory', 'write this down'
];

const MEDICINE_KEYWORDS = [
  'ওষুধ', 'ঔষধ', 'মেডিসিন', 'ট্যাবলেট', 'ক্যাপসুল', 'সিরাপ', 'ডোজ', 'ইনসুলিন',
  'medicine', 'tablet', 'capsule', 'pill', 'syrup', 'insulin', 'dose', 'mg', 'ml'
];

const MEDICINE_ADD_VERBS = [
  'সেভ', 'সেট', 'সেটিং', 'সংরক্ষণ', 'যোগ', 'রাখ', 'অ্যাড', 'লিখ', 'শিডিউল',
  'নতুন', 'চালু', 'বসাও', 'ঠিক', 'অ্যালার্ম', 'দাও', 'চাই', 'করতে চাই', 'করো', 'কর',
  'add', 'save', 'set', 'setup', 'configure', 'create', 'schedule', 'new', 'put'
];

const MEDICINE_QUERY_MARKERS = [
  'কি কি', 'কী কী', 'কয়টা', 'কখন', 'কোন ওষুধ', 'কোনটা', 'আছে কি', 'দেখাও', 'বলো',
  'বাকি', 'লিস্ট', 'তালিকা', 'what medicine', 'which medicine', 'when is', 'list', 'today'
];

const MEDICINE_TAKEN_PHRASES = [
  'ওষুধ খেয়েছি', 'ওষুধ খেয়েছি', 'ওষুধ খাওয়া হয়েছে', 'ওষুধ খাওয়া হয়েছে',
  'ওষুধ খাওয়া শেষ', 'ওষুধ খাওয়া শেষ', 'খেয়ে ফেলেছি', 'খেয়ে ফেলেছি',
  'খেয়ে নিয়েছি', 'খেয়ে নিয়েছি', 'ওষুধ নিয়েছি', 'ওষুধ নিয়েছি',
  'took my medicine', 'took medicine', 'medicine taken', 'i took', 'taken my dose'
];

const REMINDER_PHRASES = [
  'মনে করিয়ে দাও', 'মনে করিয়ে দাও', 'মনে করিয়ে দিও', 'মনে করিয়ে দিও',
  'মনে করে দিও', 'মনে করাও', 'জানিয়ে দিও', 'জানিয়ে দিও',
  'রিমাইন্ডার দাও', 'রিমাইন্ডার সেট', 'রিমাইন্ডার যোগ', 'রিমাইন্ডার অ্যাড',
  'রিমাইন্ডার সেভ', 'রিমাইন্ডার চাই', 'রিমাইন্ডার বানাও', 'রিমাইন্ডার করো', 'রিমাইন্ডার কর',
  'অ্যালার্ম দাও', 'অ্যালার্ম সেট', 'অ্যালার্ম যোগ', 'অ্যালার্ম সেভ', 'অ্যালার্ম বাজাও',
  'remind me', 'set a reminder', 'set reminder', 'add reminder', 'save reminder', 'set an alarm'
];

// English reminders a caregiver sets for someone else: "remind dad to walk at 5 PM",
// "remind him about the doctor", "remind Rahim to drink water".
const ENGLISH_REMIND_OTHER = /\bremind\s+(?:him|her|them|(?:my\s+)?(?:father|mother|dad|daddy|mom|mum|papa|mama|abba|abbu|amma|ammu|grandpa|grandma|grandfather|grandmother|granny|nana|nani|dada|dadi|the patient)|[a-z]+\s+(?=to\b|about\b))/i;

const REMINDER_CANCEL_PHRASES = [
  'রিমাইন্ডার বন্ধ', 'রিমাইন্ডার মুছে', 'রিমাইন্ডার ডিলিট', 'রিমাইন্ডার বাদ',
  'অ্যালার্ম বন্ধ', 'cancel reminder', 'delete reminder', 'remove reminder', 'stop reminder'
];

const SOS_TRIGGER_PHRASES = [
  'জরুরি অ্যালার্ট পাঠাও', 'ইমারজেন্সি অ্যালার্ট', 'এসওএস পাঠাও', 'সাহায্য পাঠাও',
  'বাঁচাও', 'পড়ে গেছি', 'পড়ে গেছি', 'বুকে ব্যথা', 'শ্বাসকষ্ট',
  'send sos', 'send emergency alert', 'trigger sos', 'emergency alert'
];

const CALL_PHRASES = [
  'কল দাও', 'কল কর', 'ফোন দাও', 'ফোন কর', 'কল লাগাও', 'ডেকে দাও', 'কথা বলিয়ে দাও',
  'call caregiver', 'call my caregiver', 'call doctor', 'call my doctor',
  'call son', 'call my son', 'call daughter', 'call family',
  'help me', 'please help', 'i need help', 'need help', 'সাহায্য দরকার', 'সাহায্য চাই',
];

// Unambiguous "store this" verbs ("সেভ" alone can also mean "save this medicine").
const MEMORY_COMMAND_WORDS = ['মনে রাখো', 'মনে রাখুন', 'মনে রেখো', 'মনে রাখবে', 'লিখে রাখো', 'লিখে রাখুন', 'নোট করো', 'নোট করে রাখো', 'remember that', 'remember this', 'note that', 'note this'];
// Words that mark a medicine even when the word "ওষুধ" is not said ("ভিটামিন ডি সেট করো").
const MEDICINE_HINT_WORDS = ['ভিটামিন', 'ট্যাবলেট', 'ক্যাপসুল', 'সিরাপ', 'ইনসুলিন', 'ড্রপ', 'ইনহেলার', 'vitamin', 'tablet', 'capsule', 'syrup', 'insulin', 'inhaler', 'drops'];

const CANCEL_PENDING_PHRASES = [
  'বাদ দাও', 'থাক', 'দরকার নেই', 'লাগবে না', 'বাতিল', 'না থাক',
  'cancel', 'never mind', 'nevermind', 'forget it', 'stop'
];

const DELETE_VERBS = [
  'ডিলিট', 'মুছে দাও', 'মুছে ফেল', 'বাদ দাও', 'সরিয়ে', 'সরিয়ে', 'রিমুভ',
  'delete', 'remove', 'erase'
];

const EDIT_VERBS = [
  'এডিট', 'বদলে', 'পরিবর্তন', 'আপডেট', 'চেঞ্জ', 'পাল্টে', 'পাল্টাও', 'সংশোধন', 'সময় বদল', 'সময় বদল',
  'edit', 'update', 'change', 'modify', 'rename'
];

const SKIP_MEDICINE_PHRASES = [
  'খাবো না', 'খাব না', 'খেতে পারবো না', 'স্কিপ', 'বাদ দিলাম',
  'skip medicine', 'skip dose', 'not taking'
];

function bnToAsciiDigits(str) {
  const map = { '০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4', '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9' };
  return String(str || '').replace(/[০-৯]/g, ch => map[ch] || ch);
}

function normalizeBnToken(word) {
  const w = String(word || '').toLowerCase().trim();
  for (const suffix of ['গুলো', 'গুলি', 'টায়', 'টার', 'টির', 'ের', 'তে', 'কে', 'টা', 'টি']) {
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
  const raw = String(text || '');
  if (raw.includes('?')) return true;
  // "চশমা খুঁজে পাচ্ছি না" / "I can't find my keys" ask where something is.
  if (['খুঁজে পাচ্ছি না', 'খুঁজে পাচ্ছিনা', 'পাচ্ছি না', 'হারিয়ে ফেলেছি', 'হারিয়ে গেছে', "can't find", 'cannot find', 'lost my']
    .some(p => hasWord(raw, p))) return true;
  const bnQ = /(?<![\w\u0980-\u09FF])(?:কি|কী|কোথায়|কোথায়|কবে|কখন|কে|কার|কোন|কত|কেন|কীভাবে|কিভাবে|কেমন|বলো|বলুন|জানাও|বলেন)(?![\w\u0980-\u09FF])/i;
  if (bnQ.test(raw)) return true;
  const lower = ` ${raw.toLowerCase()} `;
  return [
    'জানতে চাই', 'আছে কি', 'where', 'what', 'when', 'who', 'whose',
    'which', 'how', 'why', 'tell me', 'show me', 'find', 'is my', 'are my', 'do i'
  ].some(m => lower.includes(` ${m} `) || (m.includes(' ') && lower.includes(m)));
}

function stripMemoryCommand(raw) {
  let clean = String(raw || '').trim();
  // Conversational openers ("শোনো, ...", "আচ্ছা ...") are not part of the memory.
  clean = clean.replace(new RegExp(nfc('^(?:শোনো|শুনুন|শোন|আচ্ছা|এই যে|দেখো|দেখুন|listen|ok|okay)[,\\s]+'), 'iu'), '').trim();
  const bnVerbTail = '(?:করতে চাই|করতে চাচ্ছি|করে রাখ(?:ো|ুন)?|করে দাও|করব(?:ো)?|কর(?:ো|ুন)?|রাখ(?:ো|ুন)?|রেখ(?:ো|েন|ে দাও)|দাও)';
  const patterns = [
    new RegExp(`[,\\s।-]*(?:এই\\s*)?(?:স্মৃতি(?:টা|টি)?|মেমোরি(?:টা|টি)?|তথ্য(?:টা|টি)?|কথা(?:টা|টি)?|এটা|এটি)?\\s*(?:দয়া করে\\s*|দয়া করে\\s*|তুমি\\s*)?(?:(?:সেভ|সেট|সংরক্ষণ|মনে|লিখে|নোট|যোগ|অ্যাড)\\s*${bnVerbTail}|save (?:this|it|memory)|remember (?:this|it)|add memory)[\\s।.!]*$`, 'i'),
    new RegExp(`^(?:দয়া করে\\s*|দয়া করে\\s*|তুমি\\s*)?(?:একটা\\s*|একটি\\s*|নতুন\\s*)?(?:স্মৃতি(?:টা|টি)?|মেমোরি(?:টা|টি)?|তথ্য(?:টা|টি)?|কথা(?:টা|টি)?)?\\s*(?:(?:সেভ|সেট|সংরক্ষণ|মনে|লিখে|নোট|যোগ|অ্যাড)\\s*${bnVerbTail}|remember that|note that|save that|add memory)(?=\\s|$|[:,-।.!])\\s*[:,-]?\\s*`, 'i'),
  ];
  for (const re of patterns) {
    clean = clean.replace(re, '').trim();
  }
  const residual = clean
    .replace(/(?:একটা|একটি|নতুন|আমার|তুমি|দয়া করে|দয়া করে|করতে চাই|করতে চাচ্ছি|চাই|দাও|করো|করুন|কর|স্মৃতি(?:টা|টি)?|মেমোরি(?:টা|টি)?|তথ্য(?:টা|টি)?|কথা(?:টা|টি)?|এটা|এটি|memory|something|this|that|please)/gi, ' ')
    .replace(/[,।.!?\s-]+/g, ' ')
    .trim();
  return residual.length >= 2 ? clean : '';
}

function extractTimesFromText(raw) {
  const norm = bnToAsciiDigits(raw).toLowerCase();
  const times = [];
  const regex = /(?:(সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|morning|noon|afternoon|evening|night)\s*)?(\d{1,2})(?::(\d{2}))?\s*(am|pm|টায়|টায়|টা)?/gi;
  let match;
  while ((match = regex.exec(norm)) !== null) {
    const period = match[1] ? match[1].toLowerCase() : '';
    let h = parseInt(match[2], 10);
    const m = match[3] ? parseInt(match[3], 10) : 0;
    const ampm = match[4] ? match[4].toLowerCase() : '';
    // "টায়" (at …) is always a time; bare "টা" is also a count ("২টা ট্যাবলেট" = two
    // tablets), so it only counts as a time next to a part of the day or "বাজে".
    const isCountTa = ampm === nfc('টা') && !period && !/^\s*বাজ/u.test(norm.slice(match.index + match[0].length));
    const hasTimeSignal = Boolean(period || match[3] || (ampm && !isCountTa));
    if (!hasTimeSignal) continue;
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
  const hasExplicitTime = times.length > 0;
  if (times.length === 0) times.push('09:00:00');

  const withoutTimes = norm.replace(
    /(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|morning|noon|afternoon|evening|night)?\s*\d{1,2}(?::\d{2})?\s*(?:am|pm|টায়|টায়|টা)/gi,
    ' '
  );

  let dosage = '';
  const doseMatch = withoutTimes.match(
    /(\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|ট্যাবলেট|ক্যাপসুল|চামচ|ফোঁটা)|[০-৯0-9]+\s*(?:টি|টা)\s*(?:ট্যাবলেট|ক্যাপসুল|চামচ|পিল|ওষুধ)?)/i
  );
  if (doseMatch) {
    dosage = doseMatch[1].trim();
  }

  // Filler words are removed only as WHOLE words. Matching them anywhere turned
  // "Atorvastatin" into "orvastin" (at) and "ওমিপ্রাজল" into "মিপ্রাজল" (ও).
  const FILLER = [
    'দয়া করে', 'আমার', 'আমাদের', 'রোগীর', 'জন্য', 'প্রতিদিন', 'রোজ', 'নতুন', 'একটা', 'একটি', 'নামের', 'তুমি', 'আপনি', 'প্লিজ',
    'ওষুধ(?:টা|টি|গুলো|গুলি)?', 'ঔষধ(?:টা|টি)?', 'মেডিসিন(?:টা|টি)?', 'ট্যাবলেট(?:টা|টি)?', 'ক্যাপসুল(?:টা|টি)?',
    'খাওয়ার', 'খাবার', 'খাওয়া', 'খেতে হবে', 'সেবনের',
    'সেভ করে রাখ(?:ো|ুন)?', 'সেভ করে দাও', 'সেভ কর(?:ো|ুন)?', 'সেট করে দাও', 'সেট কর(?:ো|ুন)?', 'সেট', 'সংরক্ষণ কর(?:ো|ুন)?',
    'যোগ কর(?:ো|ুন)?', 'অ্যাড কর(?:ো|ুন)?', 'চালু কর(?:ো|ুন)?', 'ঠিক কর(?:ো|ুন)?', 'বসাও', 'অ্যালার্ম',
    'করতে চাই', 'চাই', 'দাও', 'করো', 'করুন', 'কর', 'ও', 'এবং', 'আর', 'সময়', 'সময়ে', 'দিকে', 'থেকে',
    'add medicine', 'save medicine', 'set medicine', 'schedule medicine', 'medicine', 'tablet', 'capsule',
    'please', 'want to add', 'add', 'save', 'set', 'schedule', 'at', 'for', 'my', 'and', 'every day', 'daily',
  ].map(w => nfc(w));
  const fillerRe = new RegExp(`${BN_B}(?:${FILLER.join('|')})${BN_E}`, 'giu');
  const cleanName = (text) => nfc(text)
    .replace(/(\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|টি|টা|ট্যাবলেট|ক্যাপসুল|চামচ|ফোঁটা))/giu, ' ')
    .replace(new RegExp(`${BN_B}(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত|morning|noon|afternoon|evening|night)(?:ে|এ)?${BN_E}`, 'giu'), ' ')
    .replace(fillerRe, ' ')
    .replace(fillerRe, ' ')
    .replace(/[,।.!?:-]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  // "ঘুমের ওষুধ ক্লোনাজিপাম" / "প্রেসারের ওষুধ Amlodipine": the word before "ওষুধ" is the
  // purpose, not the name. Drop it when a real name remains; keep it when it is all we have.
  const purposeRe = new RegExp(`${BN_B}\\S+(?:ের|র)\\s+(?=(?:ওষুধ|ঔষধ|মেডিসিন)(?:টা|টি)?${BN_E})`, 'giu');
  const withoutPurpose = cleanName(nfc(withoutTimes).replace(purposeRe, ' '));
  let name = withoutPurpose.length >= 2 ? withoutPurpose : cleanName(withoutTimes);

  const hasValidName = name.length >= 2;
  return {
    name: hasValidName ? name.slice(0, 100) : '',
    dosage: dosage || '১টি ডোজ',
    times,
    hasExplicitTime,
    hasValidName,
  };
}

function parseReminderFallback(raw) {
  const norm = bnToAsciiDigits(raw);
  const lower = nfc(norm).toLowerCase();
  const times = extractTimesFromText(norm);
  const hasExplicitTime = times.length > 0;
  const timeStr = (times[0] || '09:00:00').slice(0, 5);
  let repeatType = 'daily';
  if (['একবার', 'আজকের জন্য', 'শুধু আজ', 'once', 'only today'].some(k => hasWord(lower, k))) {
    repeatType = 'once';
  } else if (['সপ্তাহে', 'প্রতি সপ্তাহ', 'প্রতি রবি', 'প্রতি সোম', 'প্রতি মঙ্গল', 'প্রতি বুধ', 'প্রতি বৃহস্পতি', 'প্রতি শুক্র', 'প্রতি শনি', 'weekly', 'every week'].some(k => hasWord(lower, k))) {
    repeatType = 'weekly';
  }

  const title = String(raw || '').trim()
    .replace(/(?:দয়া করে\s*|দয়া করে\s*)?(?:আমাকে\s*|তুমি\s*)?(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত)?\s*[০-৯0-9]{1,2}(?::[০-৯0-9]{2})?\s*(?:am|pm|টায়|টায়|টা)?\s*(?:সময়|সময়ে|দিকে|নাগাদ)?/gi, ' ')
    .replace(/(?:প্রতিদিন|রোজ|একবার|আজকের জন্য|শুধু আজ|প্রতি সপ্তাহে|সপ্তাহে|daily|every day|once|weekly|every week)/gi, ' ')
    .replace(/(?:একটা|একটি|নতুন|আমার|মনে করিয়ে দাও|মনে করিয়ে দাও|মনে করিয়ে দিও|মনে করিয়ে দিও|মনে করে দিও|মনে করাও|রিমাইন্ডার দাও|রিমাইন্ডার সেট কর(?:ো|ুন)?|রিমাইন্ডার সেট|রিমাইন্ডার অ্যাড কর(?:ো|ুন)?|রিমাইন্ডার যোগ কর(?:ো|ুন)?|রিমাইন্ডার বানাও|রিমাইন্ডার চাই|রিমাইন্ডার|অ্যালার্ম দাও|অ্যালার্ম সেট|অ্যালার্ম|করতে চাই|চাই|সেট কর(?:ো|ুন)?|দাও|করো|remind me(?: to)?|set (?:a )?reminder(?: to)?|add reminder)/gi, ' ')
    .replace(/[,।.!?\s-]+/g, ' ')
    .trim();

  return {
    title: title.length >= 2 ? title.slice(0, 120) : '',
    hasValidTitle: title.length >= 2,
    time_of_day: timeStr,
    hasExplicitTime,
    repeat_type: repeatType,
  };
}

function detectNavigationTarget(raw) {
  const lower = nfc(raw).toLowerCase();
  if (['কেয়ার স্পেস বদল', 'কেয়ার স্পেস পরিবর্তন', 'স্পেস সুইচ', 'switch space', 'switch care space', 'change care space'].some(k => lower.includes(nfc(k)))
    || ((lower.includes('কেয়ার স্পেস') || lower.includes('care space')) && ['বদলাও', 'পরিবর্তন', 'সুইচ', 'switch', 'change'].some(w => lower.includes(w)))) {
    return 'switch_space';
  }
  if (['পিডিএফ', 'pdf', 'রিপোর্ট ডাউনলোড', 'download report', 'adherence pdf'].some(k => lower.includes(nfc(k)))) {
    return 'report';
  }
  const showWords = ['দেখাও', 'খোলো', 'খুলুন', 'যাও', 'ওপেন', 'শুরু কর', 'চালু কর', 'নিয়ে যাও', 'নিয়ে যাও', 'open', 'show', 'go to', 'view', 'start'];
  if (!showWords.some(w => lower.includes(w))) return null;
  if (['কাম স্পেস', 'শ্বাসের ব্যায়াম', 'শ্বাসের ব্যায়াম', 'শ্বাস প্রশ্বাস', 'calm space', 'breathing exercise', 'breathing'].some(k => lower.includes(nfc(k)))) return 'calm';
  if (['ব্রেইন', 'মস্তিষ্কের ব্যায়াম', 'মস্তিষ্কের ব্যায়াম', 'মেমোরি গেম', 'কুইজ', 'brain exercise', 'brain game', 'brain'].some(k => lower.includes(nfc(k)))) return 'brain';
  if (['ফ্যামিলি কোড', 'কানেক্ট কোড', 'সদস্যদের', 'সদস্য পাতা', 'মেম্বার পাতা', 'members page', 'members'].some(k => lower.includes(nfc(k)))) return 'members';
  if (['মুড গ্রাফ', 'মুড চার্ট', 'মুডের পাতা', 'mood chart', 'mood page', 'mood view'].some(k => lower.includes(nfc(k)))) return 'mood';
  if (['sos পাতা', 'sos পেজ', 'এসওএস পাতা', 'open sos', 'show sos'].some(k => lower.includes(nfc(k)))) return 'sos';
  if (lower.includes('টাইমলাইন') || lower.includes('timeline')) return 'timeline';
  if ((lower.includes('স্মৃতি') || lower.includes('মেমোরি') || lower.includes('memories')) && (lower.includes('খোলো') || lower.includes('ওপেন') || lower.includes('যাও') || lower.includes('open'))) {
    return 'timeline';
  }
  if (lower.includes('ওষুধ') || lower.includes('মেডিসিন') || lower.includes('medicine')) return 'medicines';
  if (lower.includes('মেডিকেল কার্ড') || lower.includes('হেলথ কার্ড') || lower.includes('medical card') || lower.includes('medical id')) return 'medical_card';
  if (lower.includes('অ্যালার্ট') || lower.includes('alert')) return 'alerts';
  if (lower.includes('রিমাইন্ডার') || lower.includes('reminder')) return 'reminders';
  if (lower.includes('প্রোফাইল') || lower.includes('profile')) return 'profile';
  if (lower.includes('রিপোর্ট') || lower.includes('report')) return 'report';
  return null;
}

function detectSmallTalk(raw, isEn, tzOffset, contacts) {
  const lower = String(raw || '').toLowerCase().trim();

  // 1. How are you
  if (['কেমন আছো', 'কেমন আছেন', 'কেমন আছ', 'কি অবস্থা', 'কী অবস্থা', 'সব কেমন', 'ভালো আছো', 'how are you', 'how r u', 'how are u'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_greeting',
      action_taken: 'chat',
      answer: isEn
        ? "I'm doing great, thank you! How are you feeling today? Tell me if you need to add a medicine, save a memory, or check anything."
        : 'আমি ভালো আছি, ধন্যবাদ! আপনি কেমন আছেন? আপনার কোনো ওষুধ সেট করতে, স্মৃতি সেভ করতে বা কিছু জানতে চাইলে আমাকে বলুন।',
    };
  }

  // 1B. What are you doing / casual chat
  if (['কি করছো', 'কী করছো', 'কি করছ', 'কী করছ', 'কি করো', 'কী করো', 'কি করছেন', 'কী করছেন', 'কি কাজ কর', 'কী কাজ কর', 'কি চলছে', 'কী চলছে', 'what are you doing', 'what r u doing', 'what u doing', "what's up", 'whats up', 'wassup'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_activity',
      action_taken: 'chat',
      answer: isEn
        ? "I'm right here listening and ready to help you! Tell me if you want to check medicines, save a memory, set a reminder, or ask anything."
        : 'আমি এখন আপনার সাথেই আছি এবং আপনার কথা শুনছি! যেকোনো কিছু জানতে, ওষুধ বা রিমাইন্ডার সেট করতে, কিংবা স্মৃতি সেভ করতে আমাকে বলতে পারেন। আপনি এখন কী করছেন?',
    };
  }

  // 1C. Care / personal AI small talk (eating, sleeping, living, creator, thanks/sorry)
  if (!lower.includes('খেয়েছি') && !MEDICINE_KEYWORDS.some(k => hasWord(lower, k)) &&
      ['খেয়েছো', 'খেয়েছেন', 'নাস্তা করেছ', 'ভাত খেয়েছ', 'have you eaten', 'did you eat'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_casual',
      action_taken: 'chat',
      answer: isEn
        ? "I'm a digital AI assistant so I don't need food, thank you for asking! I hope you've had a healthy meal and some water."
        : 'আমি তো আপনার ডিজিটাল AI সহকারী — আমার খাবারের প্রয়োজন হয় না, জিজ্ঞাসা করার জন্য ধন্যবাদ! আশা করি আপনি সময়মতো খাবার ও পানি খেয়েছেন।',
    };
  }
  if (['তুমি ঘুমাও', 'আপনি ঘুমান', 'ঘুমাও না', 'ঘুমিয়েছ', 'ঘুমিয়েছ', 'do you sleep'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_casual',
      action_taken: 'chat',
      answer: isEn
        ? "I never sleep so I'm always awake whenever you need help or a reminder!"
        : 'আমি কখনো ঘুমাই না — যাতে আপনি যখনই ডাকেন বা ওষুধের সময় হয়, সাথে সাথে পাশে থাকতে পারি!',
    };
  }
  if (['তুমি কোথায়', 'তুমি কোথায়', 'কোথায় থাকো', 'কোথায় থাকো', 'তোমার বাড়ি', 'তোমার বাড়ি', 'where do you live', 'where are you'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_casual',
      action_taken: 'chat',
      answer: isEn
        ? "I live right inside your CareMind app so I'm always just a tap away!"
        : 'আমি আপনার এই CareMind অ্যাপের ভেতরেই থাকি, যাতে দিন-রাত যেকোনো সময় আপনার সাহায্যে আসতে পারি!',
    };
  }
  if (['কে বানিয়েছে', 'কে বানিয়েছে', 'কে তৈরি করেছে', 'কে তৈরী করেছে', 'who made you', 'who created you', 'who built you'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_casual',
      action_taken: 'chat',
      answer: isEn
        ? 'I was built by the CareMind team to support seniors and their families with medicines, memories, and safety.'
        : 'আমাকে CareMind টিম তৈরি করেছে — বয়স্ক মানুষ ও তাঁদের পরিবারের দৈনন্দিন ওষুধ, স্মৃতি এবং সুরক্ষার খেয়াল রাখার জন্য।',
    };
  }
  if (['ভালোবাসি', 'ভালবাসি', 'love you'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_casual',
      action_taken: 'chat',
      answer: isEn
        ? "Thank you! I'm always here caring alongside you."
        : 'অনেক ধন্যবাদ! আমিও সবসময় আপনার খেয়াল রাখতে পাশে আছি।',
    };
  }
  if (/^(?:সরি|দুঃখিত|মাফ করবেন|sorry|my bad)[\s!.,?।]*$/i.test(lower)) {
    return {
      intent: 'small_talk_casual',
      action_taken: 'chat',
      answer: isEn
        ? 'No need to apologize! Feel free to ask or tell me anything.'
        : 'একদম চিন্তার কিছু নেই! নিশ্চিন্তে যেকোনো কথা বলতে বা সাহায্য চাইতে পারেন।',
    };
  }

  // 1C2. "আমি কোথায়?" (disoriented, often in the evening): reassure, tell the day and
  //      time, offer the calm space and family. Only when that is the whole sentence,
  //      so "আমি কোথায় রেখেছি চশমা?" stays a memory question.
  if (/^(?:আমি|আমরা)\s+(?:এখন\s+)?কোথায়(?:\s+আছি)?[\s?।!.]*$/u.test(lower)
    || /^(?:এখন\s+)?কোথায়\s+আছি[\s?।!.]*$/u.test(lower)
    || /^where\s+am\s+i(?:\s+now)?[\s?!.]*$/i.test(lower)) {
    return {
      intent: 'orientation',
      action_taken: contacts.length > 0 ? 'offer_call' : 'chat',
      contacts,
      suggested_action: 'calm',
      answer: isEn
        ? `You are safe. ${describeNow(tzOffset, true)} Your family is close by. If you like, we can do a calm breathing exercise together, or you can call someone below.`
        : `আপনি নিরাপদে আছেন। ${describeNow(tzOffset, false)} আপনার পরিবার আপনার পাশেই আছে। চাইলে আমার সাথে একটু শ্বাসের ব্যায়াম করতে পারেন, বা নিচের বাটনে চাপ দিয়ে পরিবারের কাউকে ফোন করতে পারেন।`,
    };
  }

  // 1D. Fear / loneliness / worry: calm the person first, then offer to call family.
  if (['ভয় পাচ্ছি', 'ভয় লাগছে', 'ভয় করছে', 'একা লাগছে', 'একা আছি', 'একা,', 'খুব একা', 'দুশ্চিন্তা', 'টেনশন', 'অস্থির লাগছে', 'ঘাবড়ে',
    'scared', 'afraid', 'frightened', 'lonely', 'anxious', 'worried'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_comfort',
      action_taken: contacts.length > 0 ? 'offer_call' : 'chat',
      contacts,
      // The app shows a "breathing exercise" button under this answer.
      suggested_action: 'calm',
      answer: isEn
        ? "You are safe, and I am right here with you. Take a slow, deep breath with me. If you would like to hear a familiar voice, tap Call below and I will connect you to your family."
        : 'চিন্তা করবেন না, আমি আপনার পাশেই আছি। ধীরে একটা লম্বা শ্বাস নিন। পরিচিত কারো সাথে কথা বলতে চাইলে নিচের কল বাটনে চাপ দিন, আমি পরিবারের কাউকে ফোন করিয়ে দেব।',
    };
  }

  // 2. User unwell / sad / pain
  if (['ভালো নেই', 'ভাল নেই', 'শরীর খারাপ', 'মন খারাপ', 'অসুস্থ', 'কষ্ট হচ্ছে', 'একাকী', 'মাথা ঘুরছে', 'not feeling well', 'i am sick', 'feeling sad', 'unwell'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_care',
      action_taken: contacts.length > 0 ? 'offer_call' : 'chat',
      contacts,
      answer: isEn
        ? 'I am sorry to hear that. Please rest and drink some water. If you need help, tap Call below to reach your caregiver or doctor.'
        : 'শুনে মন খারাপ হলো — দয়া করে একটু বিশ্রাম নিন ও পানি খান। বেশি খারাপ লাগলে নিচের বাটনে চাপ দিয়ে পরিবার বা ডাক্তারকে কল করুন, অথবা লাল SOS বাটনে চাপ দিন।',
    };
  }

  // 3. User says they are good
  if (['আমি ভালো আছি', 'আমি ভাল আছি', 'ভালো আছি', 'ভাল আছি', 'আলহামদুলিল্লাহ', 'সব ঠিক আছে', 'ভালো লাগছে', 'i am fine', 'i am good', 'doing good'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_well',
      action_taken: 'chat',
      answer: isEn
        ? 'Wonderful to hear that! May you stay healthy and peaceful. Let me know whenever you need help.'
        : 'শুনে খুব ভালো লাগলো! দোয়া করি সবসময় সুস্থ ও শান্তিতে থাকুন। কোনো সাহায্য লাগলে আমাকে বলবেন।',
    };
  }

  // 4. Greetings & Quick Acknowledgements
  if (/^(?:হ্যালো|হাই|সালাম|আসসালামু\s*আলাইকুম|ওয়ালাইকুম|ওহে|নমস্কার|শুভ\s*সকাল|শুভ\s*দুপুর|শুভ\s*বিকাল|শুভ\s*সন্ধ্যা|শুভ\s*রাত্রি|hello|hi|hey|good morning|good afternoon|good evening)[\s!.,?।]*$/i.test(lower)) {
    return {
      intent: 'small_talk_greeting',
      action_taken: 'chat',
      answer: isEn
        ? (/good\s*morning/i.test(lower) ? 'Good morning! ' : /good\s*night/i.test(lower) ? 'Good night! ' : /good\s*evening/i.test(lower) ? 'Good evening! ' : 'Hello! ')
          + 'How are you feeling today? I can help with medicines, memories, reminders, or calling family.'
        : (hasWord(lower, 'শুভ সকাল') ? 'শুভ সকাল! ' : hasWord(lower, 'শুভ দুপুর') ? 'শুভ দুপুর! ' : hasWord(lower, 'শুভ বিকাল') || hasWord(lower, 'শুভ বিকেল') ? 'শুভ বিকাল! '
          : hasWord(lower, 'শুভ সন্ধ্যা') ? 'শুভ সন্ধ্যা! ' : hasWord(lower, 'শুভ রাত্রি') ? 'শুভ রাত্রি! ' : /সালাম|আলাইকুম/u.test(lower) ? 'ওয়ালাইকুম আসসালাম! ' : 'হ্যালো! ')
          + 'আজ আপনার শরীর কেমন? ওষুধ, রিমাইন্ডার, মনে রাখার মতো কোনো কথা কিংবা পরিবারকে ফোন করা — যেকোনো কিছুতে আমি সাহায্য করতে পারি।',
    };
  }
  if (/^(?:ঠিক আছে|আচ্ছা|ওকে|হুম|হু|বুঝেছি|দারুণ|সাব্বাস|নাইস|গুড|বাঃ|চমৎকার|ok|okay|alright|good|nice|great|got it)[\s!.,?।]*$/i.test(lower)) {
    return {
      intent: 'small_talk_ack',
      action_taken: 'chat',
      answer: isEn
        ? 'Great! Let me know whenever you need anything else.'
        : 'বেশ! আর কোনো কিছু সেট করতে বা জানতে চাইলে আমাকে বলবেন।',
    };
  }

  // 5. Who are you
  if (['তুমি কে', 'আপনি কে', 'তোমার নাম কি', 'তোমার নাম কী', 'কে কথা বলছ', 'who are you', 'what is your name'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_identity',
      action_taken: 'chat',
      answer: isEn
        ? 'I am CareMind AI, your personal health and memory assistant. I help you track medicines, save important memories, set reminders, and contact your family.'
        : 'আমি CareMind AI — আপনার ব্যক্তিগত স্মৃতি ও স্বাস্থ্য সহকারী। আমি আপনার ওষুধের সময় মনে রাখা, জরুরি স্মৃতি সেভ করা, রিমাইন্ডার সেট করা এবং প্রয়োজনে পরিবারকে জানানোর কাজ করি।',
    };
  }

  // 6. Help / What can you do
  if (['কি করতে পার', 'কী করতে পার', 'কিভাবে ব্যবহার', 'কীভাবে ব্যবহার', 'হেল্প', 'সাহায্য চাই', 'আমাকে সাহায্য', 'help me', 'what can you do', 'how do you work'].some(p => hasWord(lower, p)) && !lower.includes('সাহায্য পাঠাও')) {
    return {
      intent: 'small_talk_help',
      action_taken: 'chat',
      contacts,
      answer: isEn
        ? 'Here is how I can help you:\n• Add Medicine: "Save Napa 500mg at 9 AM"\n• Save Memory: "My son visited yesterday, save this"\n• Set Reminder: "Remind me to walk at 5 PM"\n• Ask Anything: "Where are my glasses?" or "What are my medicines today?"\n• Call Family / SOS: "Call my caregiver" or "Send SOS"'
        : 'আমি আপনার জন্য যেসব কাজ করতে পারি:\n• ওষুধ সেট করা: বলুন "সকাল ৯টায় নাপা ৫০০mg সেট কর"\n• স্মৃতি সেভ করা: বলুন "আমার ছেলে গতকাল এসেছিল, এটা সেভ কর"\n• রিমাইন্ডার সেট করা: বলুন "বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও"\n• প্রশ্ন করা: "আমার চশমা কোথায়?" বা "আজ কি ওষুধ খাব?"\n• জরুরি কল/SOS: "কেয়ারগিভারকে কল দাও" বা "জরুরি অ্যালার্ট পাঠাও"',
    };
  }

  // 7. Thanks / Bye
  if (['ধন্যবাদ', 'থ্যাংক ইউ', 'থ্যাংকস', 'শুক্রিয়া', 'জাযাকাল্লাহ', 'thanks', 'thank you'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_thanks',
      action_taken: 'chat',
      answer: isEn
        ? "You're very welcome! I'm always here whenever you need me."
        : 'আপনাকেও অনেক ধন্যবাদ! যেকোনো প্রয়োজনে আমাকে ডাকলেই পাশে পাবেন।',
    };
  }
  if (['বিদায়', 'আল্লাহ হাফেজ', 'ভালো থেকো', 'বাই', 'bye', 'goodbye'].some(p => hasWord(lower, p))) {
    return {
      intent: 'small_talk_bye',
      action_taken: 'chat',
      answer: isEn
        ? 'Take care and stay well! Remember to take your medicines on time.'
        : 'ভালো থাকবেন, আল্লাহ হাফেজ! সময়মতো ওষুধ খাবেন ও বিশ্রাম নেবেন।',
    };
  }

  // 8. Date / Day / Time
  if (['কয়টা বাজে', 'সময় কত', 'আজ কি বার', 'আজ কী বার', 'আজকে কি বার', 'আজ কয় তারিখ', 'আজকে কত তারিখ', 'তারিখ কত', 'what time', 'what date', 'what day'].some(p => hasWord(lower, p))) {
    return {
      intent: 'date_time_query',
      action_taken: 'chat',
      answer: describeNow(tzOffset, isEn),
    };
  }

  return null;
}

/** "আজ রবিবার, তারিখ ১৩/১২/২০২৬ এবং এখন সময় রাত ৩:১৫।" in the person's time zone. */
function describeNow(tzOffset, isEn) {
  const local = new Date(Date.now() + tzOffset * 60000);
  const daysBn = ['রবিবার', 'সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার'];
  const daysEn = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  const dayIdx = local.getUTCDay();
  const hh = local.getUTCHours();
  const mm = String(local.getUTCMinutes()).padStart(2, '0');
  const dd = String(local.getUTCDate()).padStart(2, '0');
  const mo = String(local.getUTCMonth() + 1).padStart(2, '0');
  const yyyy = local.getUTCFullYear();
  const hour12 = hh % 12 || 12;
  const ampmEn = hh >= 12 ? 'PM' : 'AM';
  let periodBn = 'সকাল';
  if (hh >= 12 && hh < 16) periodBn = 'দুপুর';
  else if (hh >= 16 && hh < 18) periodBn = 'বিকাল';
  else if (hh >= 18 && hh < 20) periodBn = 'সন্ধ্যা';
  else if (hh >= 20 || hh < 5) periodBn = 'রাত';
  return isEn
    ? `Today is ${daysEn[dayIdx]}, ${dd}/${mo}/${yyyy}, and the current time is ${hour12}:${mm} ${ampmEn}.`
    : `আজ ${daysBn[dayIdx]}, তারিখ ${dd}/${mo}/${yyyy} এবং এখন সময় ${periodBn} ${hour12}:${mm}।`;
}

function detectHealthWellnessAnswer(raw, isEn, contacts) {
  const lower = String(raw || '').toLowerCase();
  const entries = [
    {
      keys: ['জ্বর', 'fever', 'গা গরম'],
      bn: 'জ্বর হলে প্রচুর পানি ও তরল খাবার খান, কপালে জলপট্টি দিন এবং ডাক্তারের পরামর্শ ছাড়া নিজে থেকে অ্যান্টিবায়োটিক খাবেন না। জ্বর ১০২°F-এর বেশি হলে বা না কমলে ডাক্তার বা কেয়ারগিভারকে কল করুন।',
      en: 'For fever, drink plenty of fluids, rest, use a cool damp cloth on your forehead, and contact your doctor or caregiver if fever stays high.',
      includeContacts: true,
    },
    {
      keys: ['মাথা ব্যথা', 'মাথাব্যথা', 'headache'],
      bn: 'মাথা ব্যথা করলে শান্ত অন্ধকার ঘরে কিছুক্ষণ চোখ বন্ধ করে বিশ্রাম নিন, এক গ্লাস পানি পান করুন এবং প্রেসার পরীক্ষা করে দেখুন। ব্যথা তীব্র হলে ডাক্তারকে জানান।',
      en: 'For a headache, rest quietly in a dim room, drink a glass of water, and check your blood pressure. Call your doctor if severe.',
      includeContacts: true,
    },
    {
      keys: ['প্রেসার', 'রক্তচাপ', 'blood pressure', 'bp'],
      bn: 'উচ্চ বা নিম্ন রক্তচাপ নিয়ন্ত্রণে রাখতে সময়মতো প্রেসারের ওষুধ খান, লবণ ও অতিরিক্ত তৈলাক্ত খাবার কম খান, নিয়মিত পানি পান করুন এবং দিনে অন্তত একবার প্রেসার মাপুন।',
      en: 'To manage blood pressure, take your prescribed BP medicine on time, limit salt and oily foods, stay hydrated, and monitor readings regularly.',
    },
    {
      keys: ['ডায়াবেটিস', 'ডায়াবেটিস', 'সুগার', 'diabetes', 'blood sugar', 'ইনসুলিন'],
      bn: 'ডায়াবেটিস নিয়ন্ত্রণে চিনি ও মিষ্টিজাতীয় খাবার এড়িয়ে চলুন, সময়মতো খাবার ও ওষুধ/ইনসুলিন নিন, শাকসবজি বেশি খান এবং প্রতিদিন হালকা ২০–৩০ মিনিট হাঁটুন।',
      en: 'For diabetes care, avoid sugary foods, take meals and medicines/insulin on schedule, eat high-fiber vegetables, and walk gently for 20-30 minutes daily.',
    },
    {
      keys: ['ঘুম', 'অনিদ্রা', 'ঘুম আসে না', 'sleep', 'insomnia'],
      bn: 'ভালো ঘুমের জন্য ঘুমানোর ১ ঘণ্টা আগে মোবাইল/টিভি দেখা বন্ধ করুন, রাতে চা-কফি এড়িয়ে চলুন, হালকা গরম দুধ বা পানি পান করুন এবং প্রতিদিন একই সময়ে ঘুমাতে যান।',
      en: 'For better sleep, avoid screens and caffeine before bedtime, keep your room calm and dark, and stick to a regular sleep schedule.',
    },
    {
      keys: ['পানি', 'তৃষ্ণা', 'water', 'hydration'],
      bn: 'প্রতিদিন পরিমিত (প্রায় ৬–৮ গ্লাস, ডাক্তারের বিশেষ নিষেধ না থাকলে) বিশুদ্ধ পানি পান করা জরুরি। হাতের কাছে সবসময় পানির বোতল রাখুন।',
      en: 'Drink about 6-8 glasses of clean water daily unless your doctor advised a fluid limit. Keep a water bottle nearby.',
    },
    {
      keys: ['দুর্বল', 'ক্লান্ত', 'মাথা ঘোর', 'weak', 'tired', 'dizzy'],
      bn: 'দুর্বল বা মাথা ঘোরার মতো লাগলে সাথে সাথে কোথাও বসে পড়ুন, এক গ্লাস পানি বা খাবার স্যালাইন/ফল খান। মাথা ঘোরা না কমলে পরিবারকে জানান।',
      en: 'If you feel weak or dizzy, sit or lie down safely right away, sip water or a light snack, and call your caregiver if it continues.',
      includeContacts: true,
    },
    {
      keys: ['ব্যায়াম', 'হাঁট', 'খেলা', 'স্মৃতিশক্তি', 'exercise', 'walk', 'memory tip'],
      bn: 'প্রতিদিন সকাল বা বিকালে ১৫–৩০ মিনিট হালকা হাঁটা, গভীর শ্বাস নেওয়া এবং পরিবারের সাথে গল্প করা বা বই পড়া শরীর ও স্মৃতিশক্তি দুটোই ভালো রাখে।',
      en: 'A daily 15-30 minute gentle walk, deep breathing, reading, and talking with family help keep both body and memory sharp.',
    },
  ];

  for (const item of entries) {
    if (item.keys.some(k => hasWord(lower, k))) {
      return {
        intent: 'health_guidance',
        action_taken: item.includeContacts && contacts.length > 0 ? 'offer_call' : 'chat',
        contacts: item.includeContacts ? contacts : [],
        answer: isEn ? item.en : item.bn,
      };
    }
  }
  return null;
}

function tryNodeMath(raw, isEn) {
  let expr = bnToAsciiDigits(raw).toLowerCase();
  const reps = [
    ['যোগ', '+'], ['plus', '+'], ['আর', '+'],
    ['বিয়োগ', '-'], ['বিয়োগ', '-'], ['minus', '-'],
    ['গুণ', '*'], ['গুন', '*'], ['times', '*'], ['into', '*'],
    ['ভাগ', '/'], ['divided by', '/'],
  ];
  for (const [w, op] of reps) {
    expr = expr.replace(new RegExp(`(?<![\\w\\u0980-\\u09FF])${w}(?![\\w\\u0980-\\u09FF])`, 'gi'), ` ${op} `);
  }
  const m = expr.match(/(\d+(?:\.\d+)?(?:\s*[+\-*/]\s*\d+(?:\.\d+)?)+)/);
  if (!m) return null;
  const tokens = m[1].trim().split(/\s*([+\-*/])\s*/);
  try {
    let val = parseFloat(tokens[0]);
    for (let i = 1; i < tokens.length; i += 2) {
      const op = tokens[i];
      const rhs = parseFloat(tokens[i + 1]);
      if (Number.isNaN(rhs)) return null;
      if (op === '+') val += rhs;
      else if (op === '-') val -= rhs;
      else if (op === '*') val *= rhs;
      else if (op === '/') {
        if (rhs === 0) return null;
        val /= rhs;
      }
    }
    const out = Number.isInteger(val) ? String(val) : val.toFixed(2);
    if (!isEn) {
      const bnDigits = out.replace(/\d/g, d => '০১২৩৪৫৬৭৮৯'[Number(d)]);
      return `হিসাব অনুযায়ী উত্তর হলো: ${bnDigits} (${out})।`;
    }
    return `The result is ${out}.`;
  } catch (_) {
    return null;
  }
}

async function fetchNodeWikiSummary(question, isEn) {
  const qLower = String(question || '').toLowerCase();
  const isDirectConversation = /(?<![\w\u0980-\u09FF])(?:তুমি|তোমার|তোমাকে|আপনি|আপনার|আপনাকে|করছো|করছ|করো|করছেন|বলছ|বলছো|আছো|আছেন|you|your|yourself|doing)(?![\w\u0980-\u09FF])/i.test(qLower)
    && !['সম্পর্কে', 'ইতিহাস', 'মানে', 'about', 'history', 'meaning'].some(k => qLower.includes(k));
  if (isDirectConversation) return null;

  const topic = String(question || '')
    .replace(/(?:কি|কী|কে|কোথায়|কোথায়|কবে|কখন|কেন|কত|সম্পর্কে|বলো|বলুন|জানাও|বলেন|মানে|কাকে বলে|কাকে|ছিলেন|হলো|হল|হয়|এর|তুমি|তোমার|আমি|আমার|আপনি|করছো|করছ|করো|what is|who is|who was|where is|tell me about|define|meaning of|[?।!.,])/gi, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  if (topic.length < 2) return null;

  const langs = isEn ? ['en', 'bn'] : ['bn', 'en'];
  const headers = { 'User-Agent': 'CareMindAI/1.0 (elderly-care-assistant)' };
  for (const code of langs) {
    try {
      const sUrl = `https://${code}.wikipedia.org/w/api.php?action=opensearch&search=${encodeURIComponent(topic)}&limit=1&namespace=0&format=json`;
      const sRes = await fetch(sUrl, { headers, signal: AbortSignal.timeout(4000) });
      if (!sRes.ok) continue;
      const sData = await sRes.json();
      const title = Array.isArray(sData) && Array.isArray(sData[1]) ? sData[1][0] : null;
      if (!title) continue;
      // opensearch returns the nearest title ("নিলা" -> "নিলাম" = auction); only accept an
      // article whose title contains every word of the topic as a whole word.
      const titleWords = nfc(title).toLowerCase().split(/[\s,()\-–]+/).filter(Boolean);
      const topicWords = nfc(topic).toLowerCase().split(/\s+/).filter(Boolean);
      if (!topicWords.every(w => titleWords.some(t => t === w || t === nfc(normalizeBnToken(w))))) continue;

      const sumUrl = `https://${code}.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title)}`;
      const sumRes = await fetch(sumUrl, { headers, signal: AbortSignal.timeout(4000) });
      if (!sumRes.ok) continue;
      const sumData = await sumRes.json();
      const extract = String(sumData?.extract || '').trim();
      if (!extract) continue;
      const sentences = extract.split(/(?<=[.।!?])\s+/).slice(0, 2).join(' ').trim();
      return sentences.length > 420 ? `${sentences.slice(0, 417)}...` : sentences;
    } catch (_) {}
  }
  return null;
}

function classifyUtterance(raw) {
  const lower = raw.toLowerCase();
  const isQ = hasQuestionForm(raw);

  // 1. Trigger emergency SOS alert directly by voice
  if (SOS_TRIGGER_PHRASES.some(p => hasWord(lower, p))) {
    return 'trigger_sos';
  }

  const isReminderAsk = REMINDER_PHRASES.some(p => hasWord(lower, p)) || ENGLISH_REMIND_OTHER.test(lower);
  const hasTimeOrDoseEarly = extractTimesFromText(raw).length > 0 || /\d+\s*(?:mg|ml|mcg|gm|g)/i.test(bnToAsciiDigits(raw));

  // 1b. "মনে রাখো ..." / "remember that ..." stores a memory even when it mentions a
  //     medicine ("মনে রাখো আমার ওষুধের বাক্স রান্নাঘরে"); with a time or dose it is
  //     still a medicine schedule.
  if (!isReminderAsk && !hasTimeOrDoseEarly && MEMORY_COMMAND_WORDS.some(w => hasWord(lower, w))) {
    return 'save_memory';
  }

  // 1c. "remind me to call my son at 6 pm" is a reminder, not a call right now.
  if (isReminderAsk && !REMINDER_CANCEL_PHRASES.some(p => hasWord(lower, p)) && !isQ) {
    return 'create_reminder';
  }

  // 2. Call Caregiver / Doctor
  if (CALL_PHRASES.some(p => hasWord(lower, p)) && !lower.includes('নম্বর') && !lower.includes('নাম্বার') && !lower.includes('number')) {
    return 'call_help';
  }

  // 3. Medicine status/CRUD commands (skip / taken / delete / edit / add)
  // A dose ("৫০০mg", "১০ ইউনিট") marks a medicine even without the word "ওষুধ". (Plain
  // substring matching used to find "ml" inside "Amlodipine" by accident.)
  const hasDose = /\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|iu)\b/i.test(bnToAsciiDigits(raw)) || new RegExp(`\\d+\\s*${nfc('ইউনিট')}`, 'u').test(bnToAsciiDigits(raw));
  const hasKnownMedName = MED_ALIASES.some(group => group.some(a => hasWord(lower, a)));
  const hasMedWord = hasDose || hasKnownMedName || MEDICINE_KEYWORDS.some(k => hasWord(lower, k)) || MEDICINE_HINT_WORDS.some(k => hasWord(lower, k));
  const hasMemWord = ['স্মৃতি', 'মেমোরি', 'memory', 'নোট'].some(k => hasWord(lower, k));
  const hasDeleteVerb = DELETE_VERBS.some(v => lower.includes(v));
  const hasEditVerb = EDIT_VERBS.some(v => lower.includes(v));

  if (!isQ && hasMedWord && SKIP_MEDICINE_PHRASES.some(p => hasWord(lower, p))) {
    return 'skip_medicine';
  }
  if (!isQ && MEDICINE_TAKEN_PHRASES.some(p => hasWord(lower, p))) {
    return 'mark_medicine_taken';
  }
  if (hasMedWord && hasDeleteVerb) {
    return 'delete_medicine';
  }
  const hasExplicitAdd = ['নতুন', 'অ্যাড', 'যোগ', 'সেট', 'সেভ', 'বসাও', 'add', 'save', 'set', 'new'].some(v => hasWord(lower, v));
  const isMedFieldChange = hasMedWord &&
    ['সময়', 'ডোজ', 'নাম', 'time', 'dose'].some(k => lower.includes(nfc(k))) &&
    (['করে দাও', 'করে দিন'].some(k => lower.includes(nfc(k))) || hasEditVerb ||
      ((hasWord(lower, 'করো') || hasWord(lower, 'করুন') || hasWord(lower, 'কর')) && !hasExplicitAdd));
  if ((hasMedWord && hasEditVerb) || isMedFieldChange) {
    return 'edit_medicine';
  }

  const hasAddVerb = MEDICINE_ADD_VERBS.some(v => lower.includes(v));
  const isMedQuery = MEDICINE_QUERY_MARKERS.some(q => lower.includes(q));
  const hasTimeOrDose = extractTimesFromText(raw).length > 0 || /\d+\s*(?:mg|ml|mcg|gm|g|টি|টা)/i.test(bnToAsciiDigits(raw));
  if (hasMedWord && !isMedQuery && (hasAddVerb || (!isQ && hasTimeOrDose))) {
    return 'add_medicine';
  }

  // 4. Edit / Cancel reminder ("রিমাইন্ডারটা বদলে ৭টা করো", "রিমাইন্ডারটা বাদ দাও")
  const hasRemWord = ['রিমাইন্ডার', 'অ্যালার্ম', 'reminder', 'alarm'].some(k => hasWord(lower, k));
  const isRemEdit = hasRemWord && (hasEditVerb || ['করে দাও', 'করে দিন', 'বদলে', 'পরিবর্তন', 'এগিয়ে', 'পিছিয়ে', 'move', 'reschedule'].some(v => hasWord(lower, v))) && !isQ;
  if (isRemEdit) {
    return 'edit_reminder';
  }
  if (hasRemWord
    && ['বন্ধ', 'বাদ', 'মুছে', 'ডিলিট', 'বাতিল', 'cancel', 'stop', 'remove', 'delete', 'turn off'].some(v => hasWord(lower, v))
    && !isQ) {
    return 'cancel_reminder';
  }
  if (REMINDER_CANCEL_PHRASES.some(p => hasWord(lower, p))) {
    return 'cancel_reminder';
  }

  // 5. Create health reminder
  if (isReminderAsk && !(isQ && (lower.includes('কী কী') || lower.includes('কি কি') || lower.includes('what reminders')))) {
    return 'create_reminder';
  }

  // 5B. Mood check-in, Calm completion log, Alert acknowledgement & Profile update
  const isMoodQuery = ['কেমন ছিল', 'গ্রাফ', 'চার্ট', 'সপ্তাহের মুড', 'দেখাও', 'history', 'report', 'trend'].some(k => lower.includes(k));
  if (!isMoodQuery && !isQ && (
    ['মুড সেভ', 'মুড রেকর্ড', 'মুড লগ', 'আজকের মুড', 'আমার মুড', 'log mood', 'save mood', 'mood is'].some(p => hasWord(lower, p))
    || (hasWord(lower, 'মুড') && ['ভালো', 'স্বাভাবিক', 'মোটামুটি', 'খারাপ', 'good', 'okay', 'ok', 'low', 'bad'].some(m => hasWord(lower, m)))
  )) {
    return 'record_mood';
  }

  if (!isQ && ['শ্বাসের ব্যায়াম করেছি', 'শ্বাসের ব্যায়াম শেষ', 'ব্যায়াম সম্পন্ন', 'শান্ত হয়েছি', 'finished breathing', 'completed breathing'].some(p => hasWord(lower, p))) {
    return 'log_calm';
  }

  if (!isQ && ['অ্যালার্ট', 'alert', 'sos', 'মিসড ডোজ'].some(k => hasWord(lower, k))
    && ['বন্ধ', 'একনলেজ', 'দেখেছি', 'সমাধান', 'ক্লিয়ার', 'রিসিভ', 'acknowledge', 'ack', 'resolve', 'clear', 'dismiss'].some(v => hasWord(lower, v))) {
    return 'ack_alerts';
  }

  if (!isQ && ['রক্তের গ্রুপ', 'ব্লাড গ্রুপ', 'অ্যালার্জি', 'দীর্ঘমেয়াদী', 'ক্রনিক', 'জরুরি নম্বর', 'ইমার্জেন্সি নম্বর', 'ডাক্তারের নাম', 'ডাক্তারের ফোন', 'ডাক্তারের নম্বর', 'আমার ফোন', 'আমার নম্বর', 'blood group', 'allergy', 'doctor phone', 'emergency contact', 'my phone'].some(k => hasWord(lower, k))
    && ['সেট', 'সেভ', 'আপডেট', 'বদলে', 'পরিবর্তন', 'দাও', 'করো', 'করুন', 'রাখো', 'set', 'save', 'update', 'change'].some(v => hasWord(lower, v))) {
    return 'update_profile';
  }

  // 6. Navigate to app screens
  if (detectNavigationTarget(raw)) {
    return 'navigate_screen';
  }

  // 7. Delete / Edit / Save memory
  if (hasMemWord && hasDeleteVerb) {
    return 'delete_memory';
  }
  if (hasMemWord && hasEditVerb) {
    return 'edit_memory';
  }
  if (SAVE_PHRASES.some(p => hasWord(lower, p)) && !(isQ && lower.includes('আছে'))) {
    return 'save_memory';
  }
  const declarativeMarkers = [
    'এসেছিল', 'এসেছিলেন', 'রেখেছি', 'রাখলাম', 'রেখেছে', 'গিয়েছিলাম', 'গিয়েছিলাম',
    'দিয়েছে', 'দিয়েছে', 'বলেছে', 'বলেছেন', 'থাকে', 'থাকেন', 'আমার নাম',
    'visited', 'came to see', 'i put ', 'i kept ', 'kept my ', 'left my ', 'is in the ', 'is on the '
  ];
  const wordCount = raw.trim().split(/\s+/).length;
  if (!isQ && wordCount >= 3 && declarativeMarkers.some(m => lower.includes(m))) {
    return 'save_memory';
  }

  return 'question';
}

/** Elderly members of a care space, oldest first (the order the AI lists them in). */
async function listCareSpaceElderly(careSpaceId) {
  const [rows] = await pool.execute(
    `SELECT u.id, u.first_name, u.last_name FROM care_space_members m JOIN users u ON m.user_id = u.id
     WHERE m.care_space_id = ? AND u.role = 'Elderly' ORDER BY u.id ASC`,
    [careSpaceId]
  );
  return rows.map(r => ({
    id: Number(r.id),
    first: nfc(String(r.first_name || '').trim()),
    full: nfc(`${r.first_name || ''} ${r.last_name || ''}`.trim()),
  }));
}

/**
 * The one elderly member a sentence names ("Rahim", "রহিমের জন্য", "Rahim Uddin"), or null
 * when it names none or more than one. A full-name match wins over a shared first name.
 */
function findNamedElderly(text, elderly) {
  const lower = nfc(text).toLowerCase();
  const byFull = elderly.filter(e => e.full.length >= 2 && e.full !== e.first && lower.includes(e.full.toLowerCase()));
  if (byFull.length === 1) return byFull[0];
  const byFirst = elderly.filter(e => e.first.length >= 2 && hasWord(lower, e.first.toLowerCase()));
  return byFirst.length === 1 ? byFirst[0] : null;
}

/** A reply that picks by position from the list the AI offered: "1", "২", "প্রথমজন", "second". */
function pickElderlyByOrdinal(text, elderly) {
  const t = bnToAsciiDigits(nfc(text).toLowerCase()).replace(/[।.!?,\s]+/g, ' ').trim();
  const ORD = [
    ['1', 'প্রথম', 'প্রথমজন', 'প্রথম জন', 'first', '1st'],
    ['2', 'দ্বিতীয়', 'দ্বিতীয়জন', 'দ্বিতীয় জন', 'second', '2nd'],
    ['3', 'তৃতীয়', 'তৃতীয়জন', 'তৃতীয় জন', 'third', '3rd'],
  ].map(list => list.map(w => nfc(w)));
  const idx = ORD.findIndex(list => list.includes(t));
  return idx >= 0 && idx < elderly.length ? elderly[idx] : null;
}

/** "কার জন্য?" question listing every elderly member by name. */
function buildWhoForQuestion(elderly, isEn) {
  const names = elderly.map(e => e.full || e.first);
  if (isEn) {
    const list = names.length === 2 ? `${names[0]} or ${names[1]}` : `${names.slice(0, -1).join(', ')} or ${names[names.length - 1]}`;
    return `You care for ${names.length} people. Who is this for: ${list}? Tap a name or say it, and I will save it for that person.`;
  }
  const list = names.length === 2 ? `${names[0]} নাকি ${names[1]}` : `${names.slice(0, -1).join(', ')} নাকি ${names[names.length - 1]}`;
  const countBn = String(names.length).replace(/\d/g, d => '০১২৩৪৫৬৭৮৯'[d]);
  return `আপনার দেখাশোনায় ${countBn} জন আছেন। এটা কার জন্য — ${list}? নামটা বলুন বা নিচে চাপুন, আমি তাঁর জন্যই সেভ করব।`;
}

const CHAT_LOW_MOOD_WORDS = ['মন খারাপ', 'ভালো নেই', 'ভাল নেই', 'একাকী', 'feeling sad', 'sad'].map(w => nfc(w));

/** Mood said in chat: fear/loneliness and "মন খারাপ" are low, "ভালো আছি" is good. */
function moodFromSmallTalk(intent, text) {
  if (intent === 'small_talk_comfort') return 'low';
  if (intent === 'small_talk_well') return 'good';
  if (intent === 'small_talk_care') {
    const lower = nfc(text).toLowerCase();
    return CHAT_LOW_MOOD_WORDS.some(w => hasWord(lower, w)) ? 'low' : null;
  }
  return null;
}

/**
 * Saves a memory and, in the background, lets the AI engine categorise and embed
 * it (the same path for every memory the assistant saves). Returns its id.
 */
async function saveMemoryRecord({ careSpaceId, userId, elderlyId, text, category = null, imageData = null }) {
  const cleanImage = typeof imageData === 'string' && imageData.trim().length > 20 ? imageData.trim() : null;
  const [ins] = cleanImage
    ? await pool.execute(
        'INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, extraction_status, image_data) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [careSpaceId, userId, elderlyId, text, category || 'Other', 'pending', cleanImage]
      )
    : await pool.execute(
        'INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, extraction_status) VALUES (?, ?, ?, ?, ?, ?)',
        [careSpaceId, userId, elderlyId, text, category || 'Other', 'pending']
      );
  const memoryId = ins.insertId;
  (async () => {
    try {
      const [uRes, eRes] = await Promise.all([aiClient.understand(text), aiClient.embed(text)]);
      // A known category (a reminiscence story) is kept; the guess only fills the default.
      if (uRes.success && uRes.category && !category) {
        await pool.execute('UPDATE memories SET category = ?, extraction_status = ? WHERE id = ?', [uRes.category, 'completed', memoryId]);
      } else if (uRes.success) {
        await pool.execute('UPDATE memories SET extraction_status = ? WHERE id = ?', ['completed', memoryId]);
      }
      if (eRes.success && Array.isArray(eRes.vector)) {
        const buf = Buffer.from(new Float32Array(eRes.vector).buffer);
        await pool.execute(
          `INSERT INTO memory_embeddings (memory_id, vector_blob, model_name, dim)
           VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE vector_blob = VALUES(vector_blob), updated_at = NOW()`,
          [memoryId, buf, eRes.model_name || 'LightBengaliEmbedder', eRes.dim || 384]
        );
      }
    } catch (err) {
      console.error('[Memory extraction]', err.message);
    }
  })();
  return memoryId;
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

  let patientName = 'সদস্য';
  let patientPhone = '';
  try {
    const [uRows] = await pool.execute('SELECT first_name, last_name, phone FROM users WHERE id = ? LIMIT 1', [elderlyId]);
    if (uRows.length > 0) {
      patientName = `${uRows[0].first_name || ''} ${uRows[0].last_name || ''}`.trim() || patientName;
      patientPhone = uRows[0].phone || '';
    }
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
    const caregiverNames = [];
    for (const cg of caregivers) {
      const fullName = `${cg.first_name || ''} ${cg.last_name || ''}`.trim() || 'Caregiver';
      caregiverNames.push(fullName);
      pushContact(fullName, 'Caregiver', cg.phone);
    }
    const profile = profiles[0] || null;
    if (profile) {
      pushContact(profile.emergency_contact_name || 'Emergency Contact', 'Emergency', profile.emergency_contact_phone);
      pushContact(profile.primary_doctor_name || 'Doctor', 'Doctor', profile.primary_doctor_phone);
    }
    return { contacts, profile, patientName, patientPhone, caregiverNames };
  } catch (_) {
    return { contacts, profile: null, patientName, patientPhone, caregiverNames: [] };
  }
}

async function logAiTurn({ careSpaceId, userId, rawText, intent, answer, isGrounded = true, matches = [], targetElderlyId = null, pendingContext = null }) {
  try {
    const [qRes] = await pool.execute(
      'INSERT INTO ai_questions (care_space_id, user_id, question_text, intent, answer_text, is_grounded, target_elderly_id, pending_context) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [careSpaceId, userId, rawText, intent || 'question', answer, isGrounded ? 1 : 0, targetElderlyId || null,
        pendingContext ? JSON.stringify(pendingContext) : null]
    );
    const questionId = qRes.insertId;
    for (let i = 0; i < matches.length; i++) {
      const match = matches[i];
      if (match && match.memory_id) {
        await pool.execute(
          'INSERT INTO ai_question_matches (question_id, memory_id, bm25_score, cosine_score, retrieved_by, hybrid_score, rank_position) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [questionId, match.memory_id, match.bm25_score || 0, match.cosine_score || 0, match.retrieved_by || 'BM25', match.hybrid_score || 0, i + 1]
        );
      }
    }
    return questionId;
  } catch (err) {
    console.error('[DB Log Error] Failed logging AI question:', err.message);
    return null;
  }
}

// GET /api/ask/history - Recent AI chat messages for persistent conversation UI
// ?limit=   page size (1-50)
// ?before=  only turns older than this id (loading earlier messages while scrolling up)
// ?q=       only turns whose question or answer contains this text (chat search)
router.get('/history', auth, async (req, res) => {
  const limit = Math.max(1, Math.min(50, parseInt(req.query.limit, 10) || 25));
  const before = parseInt(req.query.before, 10);
  const q = typeof req.query.q === 'string' ? nfc(req.query.q.trim()).slice(0, 100) : '';
  const where = ['care_space_id = ?', 'user_id = ?', "intent NOT IN ('cancelled')"];
  const params = [req.user.care_space_id, req.user.id];
  if (Number.isFinite(before) && before > 0) {
    where.push('id < ?');
    params.push(before);
  }
  if (q) {
    // The search text is matched literally: % and _ typed by the user are not wildcards.
    const like = `%${q.replace(/[\\%_]/g, '\\$&')}%`;
    where.push('(question_text LIKE ? OR answer_text LIKE ?)');
    params.push(like, like);
  }
  try {
    const [rows] = await pool.query(
      `SELECT id, question_text, answer_text, intent, created_at
       FROM ai_questions
       WHERE ${where.join(' AND ')}
       ORDER BY id DESC
       LIMIT ${limit}`,
      params
    );
    res.json(rows.reverse());
  } catch (err) {
    console.error('[GET /ask/history Error]:', err);
    res.status(500).json({ error: 'Failed loading chat history' });
  }
});

// DELETE /api/ask/history - Clear user's AI chat history
router.delete('/history', auth, async (req, res) => {
  try {
    await pool.execute(
      'DELETE FROM ai_questions WHERE care_space_id = ? AND user_id = ?',
      [req.user.care_space_id, req.user.id]
    );
    res.json({ success: true });
  } catch (err) {
    console.error('[DELETE /ask/history Error]:', err);
    res.status(500).json({ error: 'Failed clearing chat history' });
  }
});

// Greetings, pleasantries and replies to the assistant's own follow-up
// questions are not "the same question again": they never count as confusion.
const NO_CONFUSION_CHECK = new Set([
  'conversational_ai', 'health_guidance', 'chitchat', 'chat', 'cancelled', 'reminisce', 'reminisce_info',
  'small_talk_greeting', 'small_talk_thanks', 'small_talk_bye', 'small_talk_ack', 'small_talk_help',
  'small_talk_casual', 'small_talk_comfort', 'small_talk_care', 'small_talk_well', 'small_talk_activity',
  'record_mood', 'log_calm', 'ack_alerts', 'update_profile', 'edit_reminder',
  'mood_query', 'activity_query', 'alerts_query', 'report_query', 'members_query', 'multi_action', 'switch_space',
]);
// Only answers count; commands that did something (saved, added, deleted…) do not.
const ANSWER_ACTIONS = new Set([undefined, null, '', 'None', 'chat', 'knowledge_answer', 'ask_memory_details', 'needs_clarification', 'offer_call', 'no_pending_medicine']);

function shouldCheckConfusion(payload) {
  if (!payload || typeof payload !== 'object' || payload.success === false) return false;
  const intent = String(payload.intent || '');
  // "Where is my wallet?" with nothing saved answers with a request for the
  // place. Asking that again and again is the clearest sign of confusion.
  if (intent === 'awaiting_memory_details') return true;
  if (!intent || NO_CONFUSION_CHECK.has(intent) || intent.startsWith('awaiting_')) return false;
  return ANSWER_ACTIONS.has(payload.action_taken);
}

/**
 * Repeated questions on one topic (for example "আজ কি বার?" again and again)
 * alert the caregivers. Runs after the answer is sent, so it never slows the reply.
 */
function checkConfusionInBackground({ careSpaceId, userId, rawText, questionId, tzOffset }) {
  (async () => {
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
          ? 'রুমের বাতি উজ্জ্বল করে দিন, শান্ত ও পরিচিত কণ্ঠে কথা বলুন এবং প্রিয় স্মৃতিচারণমূলক গান বাজান।'
          : '');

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

          const [confusionInsert] = await pool.execute(
            'INSERT INTO confusion_events (care_space_id, elderly_id, topic_name, question_count, status, details) VALUES (?, ?, ?, ?, ?, ?)',
            [careSpaceId, userId, confusionRes.topic, confusionRes.count, 'Active', detailsPayload]
          );

          const [caregivers] = await pool.execute(
            `SELECT m.user_id FROM care_space_members m
             JOIN users u ON m.user_id = u.id
             WHERE m.care_space_id = ? AND u.role = 'Caregiver'`,
            [careSpaceId]
          );

          const alertPrefix = confusionRes.is_sundowning ? '🌆 সানডাউনিং সতর্কতা' : '⚠️ বিভ্রান্তি সতর্কতা';
          const notifTitle = `${alertPrefix} (${confUrgency} Risk)`;
          const notifBody = confusionRes.clinical_notes
            ? confusionRes.clinical_notes
            : `প্রবীণ সদস্য "${confusionRes.topic}" নিয়ে স্বল্প সময়ে ${confusionRes.count} বার প্রশ্ন করেছেন।`;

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
              // Lets a tap open this event's detail in the app.
              event_id: String(confusionInsert.insertId),
              topic: confusionRes.topic,
              is_sundowning: confusionRes.is_sundowning ? '1' : '0',
            },
          }).catch(() => {});
        }
      }
    } catch (confErr) {
      console.error('[Confusion Detection Error]:', confErr.message);
    }
  })();
}

const MULTI_ACTIONABLE = new Set([
  'add_medicine', 'edit_medicine', 'delete_medicine', 'mark_medicine_taken', 'skip_medicine',
  'create_reminder', 'edit_reminder', 'cancel_reminder', 'save_memory',
  'record_mood', 'log_calm', 'ack_alerts', 'update_profile', 'navigate_screen',
]);

function splitCompoundCommands(raw) {
  const parts = nfc(raw)
    .split(/\s+(?:এবং|আর|তারপর|এরপর|এছাড়া|and then|then|and)\s+|,\s*(?:এবং|আর|তারপর|and)?\s*/iu)
    .map(p => p.trim())
    .filter(p => p.length >= 3);
  if (parts.length < 2 || parts.length > 4) return null;
  const classes = parts.map(p => classifyUtterance(normalizeSpokenNumbers(p)));
  return classes.every(c => MULTI_ACTIONABLE.has(c)) ? parts : null;
}

const PRONOUN_ENTITY_RE = new RegExp(
  `${BN_B}(?:ওটা|ওটার|এটা|এটার|এটি|ওটি|সেটা|সেটার|ওইটা|ওইটার|তার|এর|it|that|this|the same)${BN_E}`,
  'iu'
);

function resolvePronounReference(raw, lastEntity) {
  if (!lastEntity || !lastEntity.label || !PRONOUN_ENTITY_RE.test(nfc(raw))) return raw;
  const lower = nfc(raw).toLowerCase();
  const labelFirst = nfc(lastEntity.label).toLowerCase().split(/\s+/)[0];
  if (labelFirst.length >= 2 && lower.includes(labelFirst)) return raw;
  const isActionOnEntity = DELETE_VERBS.some(v => lower.includes(v))
    || EDIT_VERBS.some(v => lower.includes(v))
    || MEDICINE_TAKEN_PHRASES.some(v => hasWord(lower, v))
    || SKIP_MEDICINE_PHRASES.some(v => hasWord(lower, v))
    || ['সময়', 'ডোজ', 'বদলে', 'বন্ধ', 'বাদ', 'cancel', 'stop', 'time', 'dose', 'dosage', 'reschedule'].some(v => lower.includes(nfc(v)))
    || extractTimesFromText(normalizeSpokenNumbers(raw)).length > 0;
  if (!isActionOnEntity) return raw;
  const hint = lastEntity.type === 'medicine' ? 'ওষুধ ' : (lastEntity.type === 'reminder' ? 'রিমাইন্ডার ' : 'স্মৃতি ');
  return `${lastEntity.label} ${hint}${raw}`.trim();
}

function extractEntityFromPayload(payload) {
  if (!payload || typeof payload !== 'object') return null;
  if (payload.created_medicine?.name) return { type: 'medicine', id: payload.created_medicine.id, label: payload.created_medicine.name };
  if (payload.updated_medicine?.name) return { type: 'medicine', id: payload.updated_medicine.id, label: payload.updated_medicine.name };
  if (payload.medicine_name) return { type: 'medicine', id: payload.updated_log_id || null, label: payload.medicine_name };
  if (payload.matched_medicine_name) return { type: 'medicine', id: null, label: payload.matched_medicine_name };
  if (payload.created_reminder?.title) return { type: 'reminder', id: payload.created_reminder.id, label: payload.created_reminder.title };
  if (payload.updated_reminder?.title) return { type: 'reminder', id: payload.updated_reminder.id, label: payload.updated_reminder.title };
  if (payload.saved_memory_id && payload.saved_text) return { type: 'memory', id: payload.saved_memory_id, label: payload.saved_text };
  if (payload.edited_memory?.raw_text) return { type: 'memory', id: payload.edited_memory.id, label: payload.edited_memory.raw_text };
  if (Array.isArray(payload.matches) && payload.matches[0]?.raw_text) {
    return { type: 'memory', id: payload.matches[0].memory_id || null, label: payload.matches[0].raw_text };
  }
  return null;
}

router.post('/', auth, async (req, outerRes) => {
  const { question, lang = 'bn', tz_offset_minutes, image_data } = req.body;
  const attachedImage = typeof image_data === 'string' && image_data.trim().length > 20 ? image_data.trim() : null;
  // Every answer carries the id of its logged turn (question_id), so the app can
  // page through earlier history without duplicating this conversation.
  let turnId = null;
  const rootLogTurn = async (args) => {
    turnId = await logAiTurn(args);
    return turnId;
  };
  const sendOuterJson = outerRes.json.bind(outerRes);
  // Every path that answers an elderly person's question passes through here,
  // including the quick answers (date and time, "who am I"), so the confusion
  // check runs once per turn wherever the answer came from.
  let confusionChecked = false;
  const finalizeJson = (payload) => {
    const sent = sendOuterJson(
      payload && typeof payload === 'object' && !Array.isArray(payload) && payload.success !== false && turnId
        ? { ...payload, question_id: turnId }
        : payload
    );
    if (!confusionChecked && req.user.role === 'Elderly' && req.user.care_space_id
        && typeof question === 'string' && question.trim() && shouldCheckConfusion(payload)) {
      confusionChecked = true;
      checkConfusionInBackground({
        careSpaceId: req.user.care_space_id,
        userId: req.user.id,
        rawText: nfc(question.trim()),
        questionId: turnId,
        tzOffset: parseTzOffset(tz_offset_minutes, 360),
      });
    }
    return sent;
  };
  outerRes.json = finalizeJson;
  const rawQ = typeof question === 'string' ? question.trim() : '';
  if (!rawQ && !attachedImage) {
    return outerRes.status(400).json({ error: 'question is required' });
  }

  // Keyboards and speech recognisers send "য়" either as one code point or as য + nukta;
  // NFC makes every keyword comparison see the same form.
  // What the person typed or said this turn; shown in the chat history as their message.
  const isEn = String(lang).toLowerCase().startsWith('en');
  const userSaid = nfc(rawQ || (isEn ? 'Photo memory' : 'ছবিসহ স্মৃতি'));
  let rawText = userSaid;
  // Spoken times ("সাড়ে নয়টায়", "দুপুর একটায়") as digits, for command parsing only;
  // saved memories keep the user's own words (rawText).
  let cmdText = normalizeSpokenNumbers(rawText);
  const careSpaceId = req.user.care_space_id;
  const userId = req.user.id;
  const tzOffset = parseTzOffset(tz_offset_minutes, 360);

  try {
    let pendingIntent = null;
    let pendingQuestion = '';
    let pendingTargetId = null;
    let pendingContext = null;
    let lastEntity = null;
    try {
      const [lastRows] = await pool.execute(
        `SELECT intent, question_text, target_elderly_id, pending_context FROM ai_questions
         WHERE care_space_id = ? AND user_id = ? AND created_at >= NOW() - INTERVAL 5 MINUTE
         ORDER BY id DESC LIMIT 1`,
        [careSpaceId, userId]
      );
      if (lastRows.length > 0) {
        let parsedCtx = null;
        try { parsedCtx = lastRows[0].pending_context ? JSON.parse(lastRows[0].pending_context) : null; } catch (_) { parsedCtx = null; }
        lastEntity = parsedCtx?.last_entity || null;
        if (String(lastRows[0].intent || '').startsWith('awaiting_')) {
          pendingIntent = lastRows[0].intent;
          pendingQuestion = String(lastRows[0].question_text || '');
          pendingTargetId = lastRows[0].target_elderly_id ? Number(lastRows[0].target_elderly_id) : null;
          pendingContext = parsedCtx;
        }
      }
    } catch (_) {}

    const lowerRaw = rawText.toLowerCase();
    if (pendingIntent && CANCEL_PENDING_PHRASES.some(p => lowerRaw.includes(p))) {
      // Ending a story chat is not "cancelling" anything: say goodbye warmly.
      const answer = pendingIntent.startsWith('awaiting_reminiscence')
        ? reminisce.text('goodbye', isEn)
        : (isEn ? 'Okay, cancelled. Tell me if you need anything else.' : 'ঠিক আছে, বাতিল করলাম। আর কোনো সাহায্য লাগলে বলুন।');
      await rootLogTurn({ careSpaceId, userId, rawText: userSaid, intent: 'cancelled', answer });
      return outerRes.json({ success: true, intent: 'cancelled', action_taken: 'chat', answer, is_grounded: true });
    }

    // WHO a caregiver's turn is about. A caregiver may look after several elderly people,
    // so a change is saved only for a person that is certain: the only one, the one named
    // in the sentence, the one picked in answer to "কার জন্য?", or the one an earlier
    // question of this conversation was already about. Otherwise the AI asks (below).
    const elderlyList = req.user.role === 'Elderly' ? [] : await listCareSpaceElderly(careSpaceId);
    let confirmedTarget = null;
    if (elderlyList.length === 1) {
      confirmedTarget = elderlyList[0].id;
    } else if (elderlyList.length > 1) {
      if (pendingIntent === 'awaiting_target_elderly') {
        const picked = findNamedElderly(rawText, elderlyList) || pickElderlyByOrdinal(rawText, elderlyList);
        if (picked && pendingContext && typeof pendingContext.cmd === 'string' && pendingContext.cmd.trim()) {
          // Run the command the caregiver gave before we asked, for the person just picked,
          // and pick up any question that command was itself answering.
          confirmedTarget = picked.id;
          rawText = nfc(pendingContext.cmd.trim());
          cmdText = normalizeSpokenNumbers(rawText);
          pendingIntent = typeof pendingContext.intent === 'string' && pendingContext.intent.startsWith('awaiting_') ? pendingContext.intent : null;
          pendingQuestion = typeof pendingContext.question === 'string' ? pendingContext.question : '';
        }
      }
      if (!confirmedTarget) {
        const named = findNamedElderly(rawText, elderlyList);
        if (named) confirmedTarget = named.id;
        else if (pendingIntent && pendingIntent !== 'awaiting_target_elderly'
          && pendingTargetId && elderlyList.some(e => e.id === pendingTargetId)) {
          confirmedTarget = pendingTargetId;
        }
      }
    }

    const targetElderlyId = confirmedTarget || await resolveTargetElderlyId(req);
    const { contacts, profile, patientName, patientPhone, caregiverNames } = await fetchCareContacts(careSpaceId, targetElderlyId);
    // A caregiver (or admin) acting for the patient: confirmations name the patient,
    // and "for Rahim" style phrases are stripped from what gets saved.
    const actingForPatient = req.user.role !== 'Elderly' && targetElderlyId && targetElderlyId !== userId;
    const forPatientBn = actingForPatient ? `${patientName}-এর জন্য ` : '';
    const forPatientEn = actingForPatient ? ` for ${patientName}` : '';

    // Photo attachment directly inside AI Chat: save as photo memory immediately (or ask who for)
    if (attachedImage) {
      if (elderlyList.length > 1 && !confirmedTarget) {
        const answer = buildWhoForQuestion(elderlyList, isEn);
        await rootLogTurn({
          careSpaceId, userId, rawText: userSaid, intent: 'awaiting_target_elderly', answer,
          pendingContext: { cmd: rawText, intent: pendingIntent, question: pendingQuestion },
        });
        return outerRes.json({
          success: true,
          intent: 'awaiting_target_elderly',
          action_taken: 'ask_target_elderly',
          answer,
          suggested_replies: elderlyList.map(e => e.full || e.first),
          is_grounded: true,
        });
      }
      const cleanCaption = stripMemoryCommand(stripTargetPhrases(rawText, patientName, { leadingOnly: true }))
        || rawText
        || (isEn ? 'Photo memory' : 'ছবিসহ স্মৃতি');
      const memoryId = await saveMemoryRecord({
        careSpaceId,
        userId,
        elderlyId: targetElderlyId,
        text: cleanCaption,
        imageData: attachedImage,
      });
      const answer = isEn
        ? `Saved your photo memory${forPatientEn}: "${cleanCaption}".`
        : `${forPatientBn}ছবিসহ স্মৃতি সেভ করা হয়েছে: "${cleanCaption}"।`;
      await rootLogTurn({
        careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'save_memory', answer,
        pendingContext: { last_entity: { type: 'memory', id: memoryId, label: cleanCaption } },
      });
      return outerRes.json({
        success: true,
        intent: 'save_memory',
        action_taken: 'memory_saved',
        saved_memory_id: memoryId,
        matched_memory_id: memoryId,
        matched_image_data: attachedImage,
        saved_text: cleanCaption,
        answer,
        is_grounded: true,
      });
    }

    const executeSingleClause = async (clauseRaw, { activeEntity = lastEntity } = {}) => {
      let rawText = resolvePronounReference(nfc(clauseRaw), activeEntity);
      let cmdText = normalizeSpokenNumbers(rawText);
      let loggedArgs = null;
      const logTurn = async (args) => { loggedArgs = args; return null; };
      const res = {
        status() { return this; },
        setHeader(k, v) { outerRes.setHeader(k, v); },
        json(p) { return { payload: p, loggedArgs }; },
      };

    let commandType = classifyUtterance(cmdText);

    // "Amlodipine এর সময় সকাল ১০টা করে দাও": a saved medicine's name plus a new time is a
    // schedule change even though the word "ওষুধ" was not said.
    if (['question', 'save_memory'].includes(commandType) && !hasQuestionForm(rawText)
      && extractTimesFromText(cmdText).length > 0
      && ['করে দাও', 'করে দিন', 'বদলে', 'পরিবর্তন', 'এগিয়ে', 'পিছিয়ে', 'change', 'move', 'reschedule'].some(v => hasWord(nfc(cmdText).toLowerCase(), v))) {
      const [ownMeds] = await pool.execute('SELECT name FROM medicines WHERE care_space_id = ? AND elderly_id = ?', [careSpaceId, targetElderlyId]);
      if (ownMeds.some(m => m.name && medicineMatchesText(m.name, cmdText))) {
        commandType = 'edit_medicine';
      }
    }
    const smallTalkPreview = detectSmallTalk(rawText, isEn, tzOffset, contacts);

    // Handle multi-turn clarification replies ("কোন ওষুধটি মুছবো?" -> "নাপা")
    if (
      pendingIntent === 'awaiting_clarification' &&
      !hasQuestionForm(rawText) &&
      !smallTalkPreview &&
      pendingContext &&
      typeof pendingContext.action === 'string'
    ) {
      commandType = pendingContext.action;
      if (['edit_medicine', 'edit_reminder'].includes(commandType) && typeof pendingContext.cmd === 'string') {
        rawText = `${userSaid} ${nfc(pendingContext.cmd)}`;
        cmdText = normalizeSpokenNumbers(rawText);
      }
    } else if (
      pendingIntent &&
      !hasQuestionForm(rawText) &&
      !smallTalkPreview &&
      ['question', 'save_memory'].includes(commandType)
    ) {
      if (pendingIntent === 'awaiting_medicine_details') commandType = 'add_medicine';
      else if (pendingIntent === 'awaiting_memory_details') commandType = 'save_memory';
      else if (pendingIntent === 'awaiting_reminder_details') commandType = 'create_reminder';
    }

    // The reply to "কার জন্য?" named nobody we know (and is not a new question or command):
    // ask again rather than treating the reply as something else.
    if (pendingIntent === 'awaiting_target_elderly' && elderlyList.length > 1 && !confirmedTarget
      && commandType === 'question' && !hasQuestionForm(rawText) && !smallTalkPreview
      && pendingContext && typeof pendingContext.cmd === 'string') {
      const answer = (isEn ? "Sorry, I couldn't tell who you meant. " : 'দুঃখিত, কার কথা বলছেন বুঝতে পারিনি। ')
        + buildWhoForQuestion(elderlyList, isEn);
      await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'awaiting_target_elderly', answer, pendingContext });
      return res.json({
        success: true,
        intent: 'awaiting_target_elderly',
        action_taken: 'ask_target_elderly',
        answer,
        suggested_replies: elderlyList.map(e => e.full || e.first),
        is_grounded: true,
      });
    }

    // =========================================================================
    // 0b. REMINISCENCE (companion feature): talk about one of the person's own
    //     memories, two gentle questions, then offer to save what they told.
    // =========================================================================
    const inReminiscence = typeof pendingIntent === 'string' && pendingIntent.startsWith('awaiting_reminiscence');
    const wantsReminiscence = reminisce.isReminisceTrigger(rawText) || req.body.reminisce === true;
    if (wantsReminiscence && req.user.role !== 'Elderly') {
      const answer = reminisce.text('notElderly', isEn);
      await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'reminisce_info', answer });
      return res.json({ success: true, intent: 'reminisce_info', action_taken: 'chat', answer, is_grounded: true });
    }
    if (req.user.role === 'Elderly' && (wantsReminiscence || (inReminiscence && reminisce.isAnotherRequest(rawText)))) {
      const excludeId = inReminiscence ? Number(pendingContext?.memory_id) || null : null;
      const requestedId = Number.parseInt(req.body.reminisce_memory_id, 10);
      const memory = await reminisce.pickMemory({
        careSpaceId,
        elderlyId: userId,
        excludeId,
        memoryId: Number.isFinite(requestedId) ? requestedId : null,
      }) || (excludeId ? await reminisce.pickMemory({ careSpaceId, elderlyId: userId }) : null);
      if (!memory) {
        // Nothing to talk about yet: invite a first memory (the ask-back flow saves the reply).
        const answer = reminisce.text('noMemories', isEn);
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'awaiting_memory_details', answer });
        return res.json({ success: true, intent: 'awaiting_memory_details', action_taken: 'ask_memory_details', answer, is_grounded: true });
      }
      const answer = reminisce.openerText(memory, isEn);
      await logTurn({
        careSpaceId, userId, rawText: userSaid, intent: 'awaiting_reminiscence_reply', answer,
        pendingContext: { memory_id: memory.id, category: memory.category, step: 1, story: [] },
      });
      return res.json({
        success: true,
        intent: 'reminisce',
        action_taken: 'reminisce',
        answer,
        matched_image_data: memory.photo,
        matched_memory_id: memory.photo ? memory.id : null,
        suggested_replies: reminisce.text('moreReplies', isEn),
        contacts: [],
        is_grounded: true,
      });
    }
    if (req.user.role === 'Elderly' && pendingIntent === 'awaiting_reminiscence_save') {
      const story = Array.isArray(pendingContext?.story) ? pendingContext.story.filter(s => typeof s === 'string') : [];
      if (reminisce.isYes(rawText) && story.length) {
        await saveMemoryRecord({
          careSpaceId, userId, elderlyId: userId,
          text: reminisce.storyText(story),
          category: reminisce.storyCategory(pendingContext?.category),
        });
        const answer = reminisce.text('saved', isEn);
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'reminisce', answer });
        return res.json({ success: true, intent: 'reminisce', action_taken: 'memory_saved', answer, is_grounded: true });
      }
      if (reminisce.isNo(rawText)) {
        const answer = reminisce.text('notSaved', isEn);
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'reminisce', answer });
        return res.json({ success: true, intent: 'reminisce', action_taken: 'chat', answer, is_grounded: true });
      }
      // Anything else is a new request; handled normally below.
    }
    if (req.user.role === 'Elderly' && pendingIntent === 'awaiting_reminiscence_reply'
      && !hasQuestionForm(rawText) && ['question', 'save_memory'].includes(commandType)
      && smallTalkPreview?.intent !== 'small_talk_comfort') {
      // Their story. Fear or loneliness said mid-story is answered with comfort instead.
      const memoryId = Number(pendingContext?.memory_id) || 0;
      const step = Number(pendingContext?.step) || 1;
      const story = [...(Array.isArray(pendingContext?.story) ? pendingContext.story : []), userSaid].slice(-5);
      if (step < 2) {
        const answer = reminisce.followUpText(memoryId, isEn);
        await logTurn({
          careSpaceId, userId, rawText: userSaid, intent: 'awaiting_reminiscence_reply', answer,
          pendingContext: { memory_id: memoryId, category: pendingContext?.category, step: step + 1, story },
        });
        return res.json({
          success: true, intent: 'reminisce', action_taken: 'reminisce', answer,
          suggested_replies: reminisce.text('moreReplies', isEn), is_grounded: true,
        });
      }
      const answer = reminisce.saveQuestionText(memoryId, isEn);
      await logTurn({
        careSpaceId, userId, rawText: userSaid, intent: 'awaiting_reminiscence_save', answer,
        pendingContext: { memory_id: memoryId, category: pendingContext?.category, step: step + 1, story },
      });
      return res.json({
        success: true, intent: 'reminisce', action_taken: 'reminisce', answer,
        suggested_replies: reminisce.text('saveReplies', isEn), is_grounded: true,
      });
    }

    // A change for one of several elderly people waits until the caregiver says whose it is
    // (care-space-wide actions like ack_alerts and caller's own phone update skip this).
    const needsElderlyTarget = MUTATING_COMMANDS.has(commandType)
      && commandType !== 'ack_alerts'
      && !(commandType === 'update_profile' && ['আমার ফোন', 'আমার নম্বর', 'my phone'].some(k => hasWord(nfc(rawText).toLowerCase(), k)));
    if (elderlyList.length > 1 && !confirmedTarget && needsElderlyTarget) {
      const answer = buildWhoForQuestion(elderlyList, isEn);
      // The command itself is stored, so the next reply ("Rahim") can run it unchanged.
      await logTurn({
        careSpaceId, userId, rawText: userSaid, intent: 'awaiting_target_elderly', answer,
        pendingContext: { cmd: rawText, intent: pendingIntent, question: pendingQuestion },
      });
      return res.json({
        success: true,
        intent: 'awaiting_target_elderly',
        action_taken: 'ask_target_elderly',
        answer,
        suggested_replies: elderlyList.map(e => e.full || e.first),
        is_grounded: true,
      });
    }

    // =========================================================================
    // 1. VOICE SOS TRIGGER
    // =========================================================================
    if (commandType === 'trigger_sos') {
      const connection = await pool.getConnection();
      let alertId = null;
      let sosOk = false;
      try {
        await connection.beginTransaction();
        const [aRes] = await connection.execute(
          'INSERT INTO emergency_alerts (care_space_id, triggered_by, status) VALUES (?, ?, ?)',
          [careSpaceId, targetElderlyId, 'Active']
        );
        alertId = aRes.insertId;
        const [recipients] = await connection.execute(
          `SELECT m.user_id FROM care_space_members m JOIN users u ON m.user_id = u.id
           WHERE m.care_space_id = ? AND u.role = 'Caregiver'`,
          [careSpaceId]
        );
        for (const r of recipients) {
          await connection.execute('INSERT INTO alert_recipients (alert_id, user_id) VALUES (?, ?)', [alertId, r.user_id]);
          await connection.execute(
            'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
            [r.user_id, 'জরুরী অবস্থা (Emergency)', `${patientName} ভয়েসের মাধ্যমে জরুরি SOS অ্যালার্ট পাঠিয়েছেন!`]
          );
        }
        await connection.commit();
        sosOk = true;
        sendSosAlarmToCaregivers(careSpaceId, { alertId, patientName, patientPhone }).catch(() => {});
      } catch (sosErr) {
        console.error('[Voice SOS Error]:', sosErr.message);
        try { await connection.rollback(); } catch (_) {}
      } finally {
        connection.release();
      }

      if (!sosOk) {
        // Never tell a patient help is on the way when the alert was not recorded.
        const failAnswer = isEn
          ? 'I could not send the emergency alert right now. Please tap Call below to phone your caregiver directly.'
          : 'এই মুহূর্তে জরুরি অ্যালার্ট পাঠানো যায়নি। অনুগ্রহ করে নিচের কল বাটনে চাপ দিয়ে সরাসরি কেয়ারগিভারকে ফোন করুন।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'trigger_sos', answer: failAnswer });
        return res.json({
          success: false,
          intent: 'trigger_sos',
          action_taken: 'sos_failed',
          alert_id: null,
          contacts,
          answer: failAnswer,
          is_grounded: true,
        });
      }

      const answer = isEn
        ? 'Emergency SOS alert has been sent to your caregiver and family! You can also tap Call below.'
        : 'আপনার পরিবার ও কেয়ারগিভারের কাছে জরুরি SOS অ্যালার্ট পাঠানো হয়েছে! চাইলে নিচের বাটনে চাপ দিয়ে সরাসরি কলও করতে পারেন।';

      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'trigger_sos', answer });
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
    // 2. VOICE ADD / SET MEDICINE SCHEDULE (Multi-turn slot support!)
    // =========================================================================
    if (commandType === 'add_medicine') {
      const parsedMed = parseMedicineVoiceCommand(stripTargetPhrases(cmdText, patientName));
      if (!parsedMed.hasValidName) {
        const answer = isEn
          ? "Sure! Please tell me the medicine name and what time to take it — for example: 'Save Napa 500mg at 9 AM'."
          : "অবশ্যই! কোন ওষুধ, কতটুকু ডোজ এবং কয়টায় খাবেন বলুন — যেমন: 'সকাল ৯টায় নাপা ৫০০mg সেট কর'।";
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'awaiting_medicine_details', answer });
        return res.json({
          success: true,
          intent: 'awaiting_medicine_details',
          action_taken: 'ask_medicine_details',
          suggested_replies: isEn
            ? ['Napa 500mg at 9 AM', 'Insulin at 10 PM', 'Cancel']
            : ['সকাল ৯টায় নাপা ৫০০mg', 'রাত ১০টায় ইনসুলিন', 'বাদ দাও'],
          answer,
          is_grounded: true,
        });
      }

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
          ? `Medicine "${parsedMed.name}" (${parsedMed.dosage}) has been saved${forPatientEn} for ${timesLabel}.`
          : `${forPatientBn}ওষুধ "${parsedMed.name}" (${parsedMed.dosage}) প্রতিদিন ${timesLabel} সময়ের জন্য সেভ ও অ্যালার্ম সেট করা হয়েছে।`;

        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'add_medicine', answer });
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
        const answer = isEn
          ? 'All scheduled medicines for today are already marked as taken!'
          : 'আজকের নির্ধারিত সবগুলো ওষুধ আগেই খাওয়া সম্পন্ন হয়েছে।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'mark_medicine_taken', answer });
        return res.json({
          success: true,
          intent: 'mark_medicine_taken',
          action_taken: 'no_pending_medicine',
          answer,
          is_grounded: true,
        });
      }

      const matchedLog = pendingLogs.find(l => medicineMatchesText(l.name, rawText)) || pendingLogs[0];
      await pool.execute(
        'UPDATE medicine_logs SET status = ?, action_time = NOW(), action_by = ? WHERE id = ?',
        ['Taken', userId, matchedLog.id]
      );

      const answer = isEn
        ? `Great! Marked "${matchedLog.name}" (${matchedLog.time_of_day}) as taken.`
        : `দারুণ! "${matchedLog.name}" (${matchedLog.time_of_day}) ওষুধ খাওয়া সম্পন্ন হিসেবে রেকর্ড করেছি।`;

      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'mark_medicine_taken', answer });
      return res.json({
        success: true,
        intent: 'mark_medicine_taken',
        action_taken: 'medicine_taken',
        updated_log_id: matchedLog.id,
        medicine_name: matchedLog.name,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 3B. VOICE SKIP PENDING MEDICINE
    // =========================================================================
    if (commandType === 'skip_medicine') {
      const { startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
      const [pendingLogs] = await pool.execute(
        `SELECT ml.id, m.name, TIME_FORMAT(ms.time_of_day, '%H:%i') as time_of_day
         FROM medicine_logs ml
         JOIN medicine_schedules ms ON ml.schedule_id = ms.id
         JOIN medicines m ON ms.medicine_id = m.id
         WHERE ml.care_space_id = ? AND m.elderly_id = ? AND ml.status = 'Pending'
           AND ml.scheduled_for >= ? AND ml.scheduled_for < ?
         ORDER BY ms.time_of_day ASC`,
        [careSpaceId, targetElderlyId, startUtcSql, endUtcSql]
      );
      if (pendingLogs.length === 0) {
        const answer = isEn ? 'No pending medicine to skip today.' : 'বাদ দেওয়ার মতো কোনো বাকি ওষুধ নেই।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'skip_medicine', answer });
        return res.json({ success: true, intent: 'skip_medicine', action_taken: 'chat', answer, is_grounded: true });
      }
      const matchedLog = pendingLogs.find(l => medicineMatchesText(l.name, rawText)) || pendingLogs[0];
      await pool.execute('UPDATE medicine_logs SET status = ?, action_time = NOW(), action_by = ? WHERE id = ?', ['Skipped', userId, matchedLog.id]);
      const answer = isEn
        ? `Marked "${matchedLog.name}" (${matchedLog.time_of_day}) as skipped for today.`
        : `"${matchedLog.name}" (${matchedLog.time_of_day}) আজকের জন্য বাদ (Skipped) হিসেবে চিহ্নিত করা হয়েছে।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'skip_medicine', answer });
      return res.json({ success: true, intent: 'skip_medicine', action_taken: 'medicine_skipped', answer, is_grounded: true });
    }

    // =========================================================================
    // 3C. VOICE DELETE MEDICINE
    // =========================================================================
    if (commandType === 'delete_medicine') {
      const [meds] = await pool.execute(
        'SELECT id, name FROM medicines WHERE care_space_id = ? AND elderly_id = ? ORDER BY id DESC',
        [careSpaceId, targetElderlyId]
      );
      if (meds.length === 0) {
        const answer = isEn ? 'You have no medicines saved to delete.' : 'মুছে ফেলার মতো কোনো ওষুধ তালিকাতে নেই।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'delete_medicine', answer });
        return res.json({ success: true, intent: 'delete_medicine', action_taken: 'chat', answer, is_grounded: true });
      }
      const { item: match } = pickReferencedItem(meds, m => m.name, rawText);
      if (!match) {
        const answer = isEn
          ? `Which medicine should I delete? Please say its name: ${listForPrompt(meds, m => m.name)}.`
          : `কোন ওষুধটি মুছবো? অনুগ্রহ করে নামটি বলুন: ${listForPrompt(meds, m => m.name)}।`;
        const replies = meds.slice(0, 4).map(m => m.name).concat([isEn ? 'Cancel' : 'বাদ দাও']);
        await logTurn({
          careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget,
          intent: 'awaiting_clarification', answer, pendingContext: { action: 'delete_medicine', cmd: rawText },
        });
        return res.json({
          success: true,
          intent: 'awaiting_clarification',
          action_taken: 'needs_clarification',
          suggested_replies: replies,
          answer,
          is_grounded: true,
        });
      }
      const [scheds] = await pool.execute('SELECT id as schedule_id FROM medicine_schedules WHERE medicine_id = ?', [match.id]);
      const deletedScheduleIds = scheds.map(s => s.schedule_id);
      await pool.execute('DELETE FROM medicines WHERE id = ?', [match.id]);
      if (deletedScheduleIds.length > 0) {
        sendReminderSyncToElderly(careSpaceId, targetElderlyId, {
          action: 'MEDICINE_CANCEL',
          schedule_ids: JSON.stringify(deletedScheduleIds),
        }).catch(() => {});
      }
      const answer = isEn ? `Deleted medicine "${match.name}".` : `"${match.name}" ওষুধটি তালিকা থেকে মুছে ফেলা হয়েছে।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'delete_medicine', answer });
      return res.json({
        success: true,
        intent: 'delete_medicine',
        action_taken: 'medicine_deleted',
        deleted_schedule_ids: deletedScheduleIds,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 3D. VOICE EDIT MEDICINE
    // =========================================================================
    if (commandType === 'edit_medicine') {
      const [meds] = await pool.execute(
        'SELECT id, name, dosage FROM medicines WHERE care_space_id = ? AND elderly_id = ? ORDER BY id DESC',
        [careSpaceId, targetElderlyId]
      );
      if (meds.length === 0) {
        const answer = isEn ? 'No saved medicine found to edit.' : 'এডিট করার মতো কোনো ওষুধ এখনো সেভ করা নেই।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'edit_medicine', answer });
        return res.json({ success: true, intent: 'edit_medicine', action_taken: 'chat', answer, is_grounded: true });
      }
      const { item: match } = pickReferencedItem(meds, m => m.name, rawText);
      if (!match) {
        const answer = isEn
          ? `Which medicine should I change? Please say its name: ${listForPrompt(meds, m => m.name)}.`
          : `কোন ওষুধটি পরিবর্তন করবো? অনুগ্রহ করে নামটি বলুন: ${listForPrompt(meds, m => m.name)}।`;
        const replies = meds.slice(0, 4).map(m => m.name).concat([isEn ? 'Cancel' : 'বাদ দাও']);
        await logTurn({
          careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget,
          intent: 'awaiting_clarification', answer, pendingContext: { action: 'edit_medicine', cmd: rawText },
        });
        return res.json({
          success: true,
          intent: 'awaiting_clarification',
          action_taken: 'needs_clarification',
          suggested_replies: replies,
          answer,
          is_grounded: true,
        });
      }
      const newTimes = extractTimesFromText(cmdText);
      const norm = bnToAsciiDigits(rawText);
      const doseMatch = norm.match(/(\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|টি|টা))/i);
      const nextDosage = doseMatch ? doseMatch[1].trim() : match.dosage;

      if (doseMatch) {
        await pool.execute('UPDATE medicines SET dosage = ? WHERE id = ?', [nextDosage, match.id]);
      }
      const [schedRows] = await pool.execute(
        "SELECT id, TIME_FORMAT(time_of_day, '%H:%i') as time_of_day FROM medicine_schedules WHERE medicine_id = ? ORDER BY id ASC",
        [match.id]
      );
      const updatedScheds = [];
      if (newTimes.length > 0 && schedRows.length > 0) {
        const qNorm = nfc(rawText).toLowerCase();
        let targetSched = schedRows[0];
        if (schedRows.length > 1 && newTimes.length === 1) {
          if (['রাত', 'সন্ধ্যা', 'বিকাল', 'বিকেল', 'night', 'evening', 'pm'].some(w => qNorm.includes(w))) {
            targetSched = schedRows.find(s => Number(String(s.time_of_day).split(':')[0]) >= 16) || schedRows[schedRows.length - 1];
          } else if (['সকাল', 'দুপুর', 'morning', 'noon', 'am'].some(w => qNorm.includes(w))) {
            targetSched = schedRows.find(s => Number(String(s.time_of_day).split(':')[0]) < 16) || schedRows[0];
          }
        }
        const pairs = newTimes.length > 1 && schedRows.length >= newTimes.length
          ? newTimes.map((t, idx) => [schedRows[idx], t])
          : [[targetSched, newTimes[0]]];
        const { localDateStr, startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
        for (const [sr, timeSql] of pairs) {
          await pool.execute('UPDATE medicine_schedules SET time_of_day = ? WHERE id = ?', [timeSql, sr.id]);
          const newUtc = toUtcDateTimeSql(localDateStr, timeSql, tzOffset);
          await pool.execute(
            `UPDATE medicine_logs SET scheduled_for = ? WHERE schedule_id = ? AND status = 'Pending' AND scheduled_for >= ? AND scheduled_for < ?`,
            [newUtc, sr.id, startUtcSql, endUtcSql]
          );
          updatedScheds.push({ schedule_id: sr.id, time_of_day: timeSql.slice(0, 5) });
        }
      } else {
        for (const sr of schedRows) {
          updatedScheds.push({ schedule_id: sr.id, time_of_day: String(sr.time_of_day || '09:00').slice(0, 5) });
        }
      }
      if (updatedScheds.length > 0) {
        sendReminderSyncToElderly(careSpaceId, targetElderlyId, {
          action: 'MEDICINE_UPDATE',
          medicine_id: match.id,
          medicine_name: match.name,
          dosage: nextDosage || '১টি ডোজ',
          schedules: JSON.stringify(updatedScheds),
        }).catch(() => {});
      }
      const timeLabel = newTimes.length > 0 ? newTimes.map(t => t.slice(0, 5)).join(', ') : '';
      const answer = isEn
        ? `Updated medicine "${match.name}"${nextDosage ? ` (${nextDosage})` : ''}${timeLabel ? ` for ${timeLabel}` : ''}.`
        : `"${match.name}" ওষুধটি${nextDosage ? ` (${nextDosage})` : ''}${timeLabel ? ` ${timeLabel} সময়ের জন্য` : ''} আপডেট করা হয়েছে।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'edit_medicine', answer });
      return res.json({
        success: true,
        intent: 'edit_medicine',
        action_taken: 'medicine_updated',
        updated_medicine: { id: match.id, name: match.name, dosage: nextDosage || '১টি ডোজ', schedules: updatedScheds },
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 3E. VOICE DELETE / EDIT MEMORY
    // =========================================================================
    if (commandType === 'delete_memory') {
      const [mems] = await pool.execute(
        'SELECT id, raw_text FROM memories WHERE care_space_id = ? AND (elderly_id = ? OR created_by = ?) ORDER BY id DESC LIMIT 30',
        [careSpaceId, targetElderlyId, userId]
      );
      if (mems.length === 0) {
        const answer = isEn ? 'No saved memory found to delete.' : 'মুছে ফেলার মতো কোনো সংরক্ষিত স্মৃতি পাওয়া যায়নি।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'delete_memory', answer });
        return res.json({ success: true, intent: 'delete_memory', action_taken: 'chat', answer, is_grounded: true });
      }
      const saysLatest = /শেষ|সর্বশেষ|সাম্প্রতিক|last|latest|recent/i.test(nfc(rawText));
      const { item: match } = saysLatest
        ? { item: mems[0] }
        : pickReferencedItem(mems, m => m.raw_text, rawText);
      if (!match) {
        const answer = isEn
          ? `Which memory should I delete? Please mention a word from it, e.g. ${listForPrompt(mems, m => m.raw_text, 3)}.`
          : `কোন স্মৃতিটি মুছবো? স্মৃতির ভেতরের কোনো শব্দ বলুন, যেমন: ${listForPrompt(mems, m => m.raw_text, 3)}।`;
        const replies = mems.slice(0, 3).map(m => String(m.raw_text || '').slice(0, 40)).concat([isEn ? 'Cancel' : 'বাদ দাও']);
        await logTurn({
          careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget,
          intent: 'awaiting_clarification', answer, pendingContext: { action: 'delete_memory', cmd: rawText },
        });
        return res.json({
          success: true,
          intent: 'awaiting_clarification',
          action_taken: 'needs_clarification',
          suggested_replies: replies,
          answer,
          is_grounded: true,
        });
      }
      await pool.execute('DELETE FROM memories WHERE id = ?', [match.id]);
      const answer = isEn ? `Deleted memory: "${match.raw_text}".` : `স্মৃতিটি মুছে ফেলা হয়েছে: "${match.raw_text}"।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'delete_memory', answer });
      return res.json({ success: true, intent: 'delete_memory', action_taken: 'memory_deleted', answer, is_grounded: true });
    }

    if (commandType === 'edit_memory') {
      const [mems] = await pool.execute(
        'SELECT id, raw_text FROM memories WHERE care_space_id = ? AND (elderly_id = ? OR created_by = ?) ORDER BY id DESC LIMIT 20',
        [careSpaceId, targetElderlyId, userId]
      );
      const nfcRaw = nfc(rawText);
      const memMatch = nfcRaw.match(/(?:স্মৃতি(?:টা|টি)?|মেমোরি(?:টা|টি)?)\s*(?:এডিট|আপডেট|বদলে|পরিবর্তন)\s*(?:করে\s*)?(?:লেখো|লিখো|করো|কর|দাও)?\s*[:,-]?\s*(.+)$/i)
        || nfcRaw.match(/(?:edit|update|change)\s+(?:my\s+)?(?:last\s+|latest\s+)?(?:.*?\s+)?memory\s*(?:to\s+)?[:,-]?\s*(.+)$/i);
      const updatedText = memMatch ? memMatch[1].trim() : '';
      const prefixHint = memMatch ? nfcRaw.slice(0, memMatch.index).trim() : nfcRaw;
      const saysLatest = /শেষ|সর্বশেষ|সাম্প্রতিক|last|latest|recent/i.test(prefixHint || nfcRaw);
      const { item: pickedMem } = pickReferencedItem(mems, m => m.raw_text, prefixHint || nfcRaw);
      const targetMem = saysLatest ? mems[0] : (pickedMem || (mems.length === 1 ? mems[0] : null));
      if (mems.length > 1 && !targetMem && updatedText.length >= 3 && updatedText !== rawText.trim()) {
        const answer = isEn
          ? 'Which memory should I change? Say "edit my last memory to ..." or edit it from the Memories screen.'
          : 'কোন স্মৃতিটি পরিবর্তন করবো? "আমার শেষের স্মৃতি এডিট করে লেখো ..." এভাবে বলুন, অথবা স্মৃতি পাতায় গিয়ে এডিট করুন।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'edit_memory', answer });
        return res.json({ success: true, intent: 'edit_memory', action_taken: 'needs_clarification', answer, is_grounded: true });
      }
      if (targetMem && updatedText.length >= 3 && updatedText !== rawText.trim()) {
        await pool.execute("UPDATE memories SET raw_text = ?, extraction_status = 'pending' WHERE id = ?", [updatedText, targetMem.id]);
        (async () => {
          try {
            const [uRes, eRes] = await Promise.all([aiClient.understand(updatedText), aiClient.embed(updatedText)]);
            await pool.execute(
              'UPDATE memories SET category = COALESCE(?, category), extraction_status = ? WHERE id = ?',
              [uRes.success ? uRes.category : null, 'completed', targetMem.id]
            );
            if (eRes.success && Array.isArray(eRes.vector)) {
              const buf = Buffer.from(new Float32Array(eRes.vector).buffer);
              await pool.execute(
                `INSERT INTO memory_embeddings (memory_id, vector_blob, model_name, dim)
                 VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE vector_blob = VALUES(vector_blob), updated_at = NOW()`,
                [targetMem.id, buf, eRes.model_name || 'LightBengaliEmbedder', eRes.dim || 384]
              );
            }
          } catch (_) {}
        })();
        const answer = isEn ? `Updated your memory to: "${updatedText}".` : `আপনার স্মৃতিটি আপডেট করা হয়েছে: "${updatedText}"।`;
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'edit_memory', answer });
        return res.json({ success: true, intent: 'edit_memory', action_taken: 'memory_updated', edited_memory: { id: targetMem.id, raw_text: updatedText }, answer, is_grounded: true });
      }
    }

    // =========================================================================
    // 4. VOICE SAVE MEMORY (Auto-save or ask content if user only asked to add)
    // =========================================================================
    if (commandType === 'save_memory') {
      const targetless = stripTargetPhrases(rawText, patientName, { leadingOnly: true });
      const answeringAskBack = pendingIntent === 'awaiting_memory_details';
      if (answeringAskBack && DONT_KNOW_REPLIES.some(w => nfc(rawText).toLowerCase().includes(w))) {
        const answer = isEn
          ? "That's alright, no problem at all. Whenever you remember, just tell me and I'll keep it safe for you."
          : 'ঠিক আছে, কোনো সমস্যা নেই। যখন মনে পড়বে, শুধু আমাকে বলবেন — আমি মনে রেখে দেব।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'chat', answer });
        return res.json({ success: true, intent: 'chat', action_taken: 'chat', answer, is_grounded: true });
      }
      const spoken = stripMemoryCommand(targetless) || targetless;
      const cleanMemory = answeringAskBack ? composeMemoryFromReply(pendingQuestion, spoken) : stripMemoryCommand(targetless);
      if (!cleanMemory || cleanMemory.length < 2) {
        const answer = isEn
          ? "Sure! Please tell me what memory or detail you want to save — for example: 'My son Rahim visited yesterday'."
          : "অবশ্যই! কোন কথা বা স্মৃতি সেভ করতে চান তা বলুন — যেমন: 'আমার ছেলে রহিম গতকাল এসেছিল'।";
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'awaiting_memory_details', answer });
        return res.json({
          success: true,
          intent: 'awaiting_memory_details',
          action_taken: 'ask_memory_details',
          suggested_replies: isEn
            ? ['My son visited yesterday', 'My glasses are in the drawer', 'Cancel']
            : ['আমার ছেলে গতকাল এসেছিল', 'আমার চশমা ড্রয়ারে আছে', 'বাদ দাও'],
          answer,
          is_grounded: true,
        });
      }

      const memoryId = await saveMemoryRecord({ careSpaceId, userId, elderlyId: targetElderlyId, text: cleanMemory });

      const answer = isEn
        ? (answeringAskBack
            ? `Thank you! I'll remember that ${toSecondPerson(cleanMemory)}. Just ask me any time.`
            : `Got it! I have saved this memory${forPatientEn}: "${cleanMemory}"`)
        : (actingForPatient
            ? `ঠিক আছে, ${patientName}-এর জন্য এই কথাটি স্মৃতি হিসেবে সেভ করে রেখেছি: "${cleanMemory}"`
            : (answeringAskBack
                ? `ধন্যবাদ! মনে রাখলাম — ${toSecondPerson(cleanMemory)}। পরে জিজ্ঞেস করলেই বলে দিতে পারব।`
                : `ঠিক আছে, আমি আপনার এই কথাটি স্মৃতি হিসেবে সেভ করে রেখেছি: "${cleanMemory}"`));

      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'save_memory', answer });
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
        const { item: match } = pickReferencedItem(rems, r => r.title, rawText);
        if (!match) {
          const answer = isEn
            ? `Which reminder should I turn off? ${listForPrompt(rems, r => r.title)}.`
            : `কোন রিমাইন্ডারটি বন্ধ করবো? ${listForPrompt(rems, r => r.title)}।`;
          const replies = rems.slice(0, 4).map(r => r.title).concat([isEn ? 'Cancel' : 'বাদ দাও']);
          await logTurn({
            careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget,
            intent: 'awaiting_clarification', answer, pendingContext: { action: 'cancel_reminder', cmd: rawText },
          });
          return res.json({
            success: true,
            intent: 'awaiting_clarification',
            action_taken: 'needs_clarification',
            suggested_replies: replies,
            answer,
            is_grounded: true,
          });
        }
        await pool.execute('UPDATE care_space_reminders SET is_active = FALSE WHERE id = ?', [match.id]);
        sendReminderSyncToElderly(careSpaceId, targetElderlyId, { action: 'CANCEL', reminder_id: match.id }).catch(() => {});
        const answer = isEn
          ? `Cancelled reminder "${match.title}".`
          : `"${match.title}" রিমাইন্ডারটি বন্ধ করে দেওয়া হয়েছে।`;
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'cancel_reminder', answer });
        return res.json({
          success: true,
          intent: 'cancel_reminder',
          action_taken: 'reminder_cancelled',
          cancelled_reminder_id: match.id,
          answer,
          is_grounded: true,
        });
      }
      const answer = isEn ? 'You have no active reminders to cancel.' : 'বন্ধ করার মতো কোনো সক্রিয় রিমাইন্ডার নেই।';
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'cancel_reminder', answer });
      return res.json({ success: true, intent: 'cancel_reminder', action_taken: 'chat', answer, is_grounded: true });
    }

    // =========================================================================
    // 5B. VOICE EDIT REMINDER
    // =========================================================================
    if (commandType === 'edit_reminder') {
      const [rems] = await pool.execute(
        `SELECT id, title, time_of_day, repeat_type FROM care_space_reminders
         WHERE care_space_id = ? AND is_active = TRUE AND (elderly_id = ? OR elderly_id IS NULL)
         ORDER BY id DESC`,
        [careSpaceId, targetElderlyId]
      );
      if (rems.length === 0) {
        const answer = isEn ? 'No active reminder found to edit.' : 'এডিট করার মতো কোনো সক্রিয় রিমাইন্ডার নেই।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'edit_reminder', answer });
        return res.json({ success: true, intent: 'edit_reminder', action_taken: 'chat', answer, is_grounded: true });
      }
      const { item: match } = pickReferencedItem(rems, r => r.title, rawText);
      if (!match) {
        const answer = isEn
          ? `Which reminder should I change? ${listForPrompt(rems, r => r.title)}.`
          : `কোন রিমাইন্ডারটি পরিবর্তন করবো? ${listForPrompt(rems, r => r.title)}।`;
        const replies = rems.slice(0, 4).map(r => r.title).concat([isEn ? 'Cancel' : 'বাদ দাও']);
        await logTurn({
          careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget,
          intent: 'awaiting_clarification', answer, pendingContext: { action: 'edit_reminder', cmd: rawText },
        });
        return res.json({
          success: true,
          intent: 'awaiting_clarification',
          action_taken: 'needs_clarification',
          suggested_replies: replies,
          answer,
          is_grounded: true,
        });
      }
      const parsedRem = parseReminderFallback(stripTargetPhrases(cmdText, patientName));
      const newTimes = extractTimesFromText(cmdText);
      const nextTime = newTimes.length > 0 ? newTimes[0].slice(0, 5) : String(match.time_of_day || '09:00').slice(0, 5);
      const nextRepeat = ['একবার', 'সপ্তাহে', 'প্রতিদিন', 'once', 'weekly', 'daily'].some(k => hasWord(nfc(rawText).toLowerCase(), k))
        ? parsedRem.repeat_type
        : (match.repeat_type || 'daily');
      await pool.execute(
        'UPDATE care_space_reminders SET time_of_day = ?, repeat_type = ? WHERE id = ?',
        [nextTime, nextRepeat, match.id]
      );
      sendReminderSyncToElderly(careSpaceId, targetElderlyId, {
        action: 'ADD',
        reminder_id: match.id,
        title: match.title,
        time_of_day: nextTime,
        repeat_type: nextRepeat,
      }).catch(() => {});
      const answer = isEn
        ? `Updated reminder "${match.title}" to ${nextTime} (${nextRepeat}).`
        : `"${match.title}" রিমাইন্ডারটি ${nextTime} সময়ের জন্য আপডেট করা হয়েছে।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'edit_reminder', answer });
      return res.json({
        success: true,
        intent: 'edit_reminder',
        action_taken: 'reminder_updated',
        updated_reminder: { id: match.id, title: match.title, time_of_day: nextTime, repeat_type: nextRepeat },
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 6. VOICE REMINDER CREATION (Multi-turn slot support!)
    // =========================================================================
    if (commandType === 'create_reminder') {
      const fallbackParsed = parseReminderFallback(stripTargetPhrases(cmdText, patientName));
      if (!fallbackParsed.hasValidTitle) {
        const answer = isEn
          ? "Sure! What reminder should I set and at what time? For example: 'Remind me to walk at 5 PM'."
          : "অবশ্যই! কী বিষয়ে এবং কয়টায় রিমাইন্ডার সেট করবো? যেমন: 'বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও'।";
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'awaiting_reminder_details', answer });
        return res.json({
          success: true,
          intent: 'awaiting_reminder_details',
          action_taken: 'ask_reminder_details',
          suggested_replies: isEn
            ? ['Walk at 5 PM', 'Drink water at 11 AM', 'Cancel']
            : ['বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও', 'সকাল ১১টায় পানি খাব', 'বাদ দাও'],
          answer,
          is_grounded: true,
        });
      }

      const title = tidyReminderTitle(fallbackParsed.title) || fallbackParsed.title;
      let timeStr = fallbackParsed.time_of_day;
      let repeatType = fallbackParsed.repeat_type;

      try {
        const aiRem = await aiClient.remindParse(rawText);
        if (aiRem.success && aiRem.when_iso) {
          const dt = new Date(aiRem.when_iso);
          // Only fall back to the engine's guess when the person said no time at all
          // (cmdText already has spoken times as digits, e.g. "দুইটায়" -> "2টায়").
          if (!Number.isNaN(dt.getTime()) && !cmdText.match(/\d/) && extractTimesFromText(cmdText).length === 0) {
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
        ? `Done! I scheduled a daily reminder "${title}"${forPatientEn} for ${timeStr}.`
        : `ঠিক আছে! ${forPatientBn}${timeStr}-এ "${title}" রিমাইন্ডার সেট করে দিয়েছি।`;

      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'create_reminder', answer });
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
    // 6B. EXPLICIT MOOD CHECK-IN, CALM SESSION LOG, ALERT ACK & PROFILE UPDATE
    // =========================================================================
    if (commandType === 'record_mood') {
      if (req.user.role !== 'Elderly') {
        const answer = isEn
          ? 'Only the elderly person can record their own mood check-in.'
          : 'কেবল প্রবীণ সদস্য নিজেই নিজের মুড চেক-ইন সেভ করতে পারবেন।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'record_mood', answer });
        return res.json({ success: true, intent: 'record_mood', action_taken: 'chat', answer, is_grounded: true });
      }
      const lowerM = nfc(rawText).toLowerCase();
      let mood = 'okay';
      if (['ভালো', 'ভাল', 'খুশি', 'দারুণ', 'সুন্দর', 'good', 'great', 'happy'].some(w => hasWord(lowerM, w))) mood = 'good';
      else if (['খারাপ', 'মন খারাপ', 'ভালো নেই', 'ভাল নেই', 'কষ্ট', 'দুঃখ', 'একা', 'low', 'bad', 'sad'].some(w => hasWord(lowerM, w))) mood = 'low';
      await recordMood({ careSpaceId, elderlyId: userId, mood, note: userSaid, source: 'checkin', tzOffsetMinutes: tzOffset });
      const labelsBn = { good: 'ভালো', okay: 'স্বাভাবিক', low: 'মন খারাপ' };
      const answer = isEn
        ? `Saved today's mood check-in as "${mood}".`
        : `আজকের মুড "${labelsBn[mood]}" হিসেবে সেভ করা হয়েছে।${mood === 'low' ? ' চাইলে পরিবারকে কল করতে বা শ্বাসের ব্যায়াম করতে পারেন।' : ''}`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'record_mood', answer });
      return res.json({
        success: true,
        intent: 'record_mood',
        action_taken: 'mood_recorded',
        suggested_action: mood === 'low' ? 'calm' : null,
        contacts: mood === 'low' ? contacts : [],
        answer,
        is_grounded: true,
      });
    }

    if (commandType === 'log_calm') {
      if (req.user.role === 'Elderly' && careSpaceId) {
        await pool.execute(
          'INSERT INTO calm_sessions (care_space_id, elderly_id, kind, cycles, seconds, completed) VALUES (?, ?, ?, ?, ?, ?)',
          [careSpaceId, userId, 'breathing', 4, 60, 1]
        );
      }
      const answer = isEn
        ? 'Great job completing your breathing exercise! Stay calm and hydrated.'
        : 'দারুণ! আপনার শ্বাসের ব্যায়াম সেশনটি সংরক্ষণ করা হয়েছে। শান্ত ও নিশ্চিন্ত থাকুন।';
      await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'log_calm', answer });
      return res.json({ success: true, intent: 'log_calm', action_taken: 'calm_logged', answer, is_grounded: true });
    }

    if (commandType === 'ack_alerts') {
      if (!['Caregiver', 'Admin'].includes(req.user.role)) {
        const answer = isEn
          ? 'Only caregivers can acknowledge alerts.'
          : 'কেবল কেয়ারগিভার অ্যালার্টগুলো একনলেজ বা সমাধান চিহ্নিত করতে পারেন।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'ack_alerts', answer });
        return res.json({ success: true, intent: 'ack_alerts', action_taken: 'chat', answer, is_grounded: true });
      }
      const [rSos] = await pool.execute("UPDATE emergency_alerts SET status = 'Acknowledged' WHERE care_space_id = ? AND status = 'Active'", [careSpaceId]);
      const [rConf] = await pool.execute("UPDATE confusion_events SET status = 'Acknowledged' WHERE care_space_id = ? AND status = 'Active'", [careSpaceId]);
      const totalAck = (rSos.affectedRows || 0) + (rConf.affectedRows || 0);
      const answer = totalAck > 0
        ? (isEn ? `Acknowledged ${totalAck} active alert(s).` : `মোট ${totalAck}টি সক্রিয় অ্যালার্ট একনলেজ করা হয়েছে।`)
        : (isEn ? 'There are no active alerts right now.' : 'এই মুহূর্তে কোনো সক্রিয় SOS বা বিভ্রান্তি অ্যালার্ট নেই।');
      await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'ack_alerts', answer });
      return res.json({ success: true, intent: 'ack_alerts', action_taken: 'alerts_acknowledged', answer, is_grounded: true });
    }

    if (commandType === 'update_profile') {
      const lowerP = nfc(rawText).toLowerCase();
      const phoneMatch = bnToAsciiDigits(rawText).match(/(?:\+?88)?0?1[3-9]\d{8}|\+?\d{7,15}/);
      if (['আমার ফোন', 'আমার নম্বর', 'my phone'].some(k => hasWord(lowerP, k)) && phoneMatch) {
        await pool.execute('UPDATE users SET phone = ? WHERE id = ?', [phoneMatch[0], userId]);
        const answer = isEn ? `Updated your phone number to ${phoneMatch[0]}.` : `আপনার ফোন নম্বর ${phoneMatch[0]} সেভ করা হয়েছে।`;
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'update_profile', answer });
        return res.json({ success: true, intent: 'update_profile', action_taken: 'profile_updated', answer, is_grounded: true });
      }
      if (!['Caregiver', 'Admin'].includes(req.user.role)) {
        const answer = isEn
          ? 'Please ask your caregiver to update medical profile fields.'
          : 'মেডিকেল প্রোফাইলের তথ্য পরিবর্তনের জন্য কেয়ারগিভারকে বলুন (নিজের ফোন নম্বর চাইলে নিজেই বদলাতে পারেন)।';
        await logTurn({ careSpaceId, userId, rawText: userSaid, intent: 'update_profile', answer });
        return res.json({ success: true, intent: 'update_profile', action_taken: 'chat', answer, is_grounded: true });
      }
      const strippedP = stripTargetPhrases(rawText, patientName);
      const bgMatch = strippedP.match(/(?<![A-Za-z])(AB|A|B|O)\s*[+-](?=\s|$|[.,।!])/i)
        || strippedP.match(/(?<![A-Za-z])(AB|A|B|O)\s*(?:positive|negative|পজিটিভ|নেগেটিভ)(?=\s|$|[.,।!])/i);
      let bloodGroup = null;
      if (bgMatch) {
        bloodGroup = bgMatch[0].toUpperCase().replace(/\s+/g, '').replace(/POSITIVE|পজিটিভ/i, '+').replace(/NEGATIVE|নেগেটিভ/i, '-');
      }
      const cleanValue = (re) => strippedP.replace(re, ' ').replace(/[:,-]+/g, ' ').replace(/\s+/g, ' ').trim();
      let allergies = null;
      let docName = null;
      let docPhone = null;
      let emPhone = null;
      if (['অ্যালার্জি', 'allergy'].some(k => hasWord(lowerP, k))) {
        allergies = cleanValue(/(?:অ্যালার্জি|allergy|সেট|সেভ|আপডেট|করো|করুন|দাও|হলো|আছে|set|save|update)/gi);
      } else if (['ডাক্তার', 'doctor'].some(k => hasWord(lowerP, k))) {
        if (phoneMatch) docPhone = phoneMatch[0];
        else docName = cleanValue(/(?:ডাক্তারের|ডাক্তার|doctor|নাম|name|সেট|সেভ|আপডেট|করো|করুন|দাও|হলো|set|save|update)/gi);
      } else if (['জরুরি', 'ইমার্জেন্সি', 'emergency'].some(k => hasWord(lowerP, k)) && phoneMatch) {
        emPhone = phoneMatch[0];
      }
      if (!bloodGroup && !allergies && !docName && !docPhone && !emPhone) {
        const answer = isEn
          ? "Please mention what to update, e.g. 'Set blood group B+' or 'Set doctor phone 017...'."
          : "কোন তথ্যটি আপডেট করবো পরিষ্কার বলুন — যেমন: 'রক্তের গ্রুপ B+ সেভ করো' বা 'ডাক্তারের ফোন 017... সেভ করো'।";
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'update_profile', answer });
        return res.json({ success: true, intent: 'update_profile', action_taken: 'needs_clarification', answer, is_grounded: true });
      }
      await pool.execute(
        `INSERT INTO elderly_profiles (user_id, care_space_id, blood_group, allergies, emergency_contact_phone, primary_doctor_name, primary_doctor_phone)
         VALUES (?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
           blood_group = COALESCE(VALUES(blood_group), blood_group),
           allergies = COALESCE(VALUES(allergies), allergies),
           emergency_contact_phone = COALESCE(VALUES(emergency_contact_phone), emergency_contact_phone),
           primary_doctor_name = COALESCE(VALUES(primary_doctor_name), primary_doctor_name),
           primary_doctor_phone = COALESCE(VALUES(primary_doctor_phone), primary_doctor_phone)`,
        [targetElderlyId, careSpaceId, bloodGroup, allergies || null, emPhone, docName || null, docPhone]
      );
      const answer = isEn
        ? `Updated ${patientName}'s medical profile successfully.`
        : `${patientName}-এর মেডিকেল প্রোফাইল আপডেট করা হয়েছে।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'update_profile', answer });
      return res.json({ success: true, intent: 'update_profile', action_taken: 'profile_updated', answer, is_grounded: true });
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
        reminders: 'রিমাইন্ডার পাতা খুলে দিচ্ছি।',
        profile: 'প্রোফাইল পাতা খুলে দিচ্ছি।',
        report: 'ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট খুলে দিচ্ছি।',
        calm: 'শান্ত শ্বাসের ব্যায়ামের পাতা (Calm Space) খুলে দিচ্ছি।',
        brain: 'ব্রেইন এক্সারসাইজ পাতা খুলে দিচ্ছি।',
        members: 'পরিবারের সদস্য ও ফ্যামিলি কোড পাতা খুলে দিচ্ছি।',
        mood: 'মুড ট্র্যাকিং পাতা খুলে দিচ্ছি।',
        sos: 'জরুরি SOS পাতা খুলে দিচ্ছি।',
        switch_space: 'কেয়ার স্পেস পরিবর্তনের পাতা খুলে দিচ্ছি।',
      };
      const answer = isEn ? `Opening ${target} for you.` : (labelsBn[target] || 'পাতাটি খুলে দিচ্ছি।');
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'navigate_screen', answer });
      return res.json({
        success: true,
        intent: 'navigate_screen',
        action_taken: 'navigate',
        navigate_to: target,
        answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 8. VOICE CALL CAREGIVER / DOCTOR
    // =========================================================================
    if (commandType === 'call_help') {
      const answer = contacts.length > 0
        ? (isEn
            ? `I found ${contacts[0].name} (${contacts[0].phone}). Tap the Call button below to dial right away.`
            : `${contacts[0].name}-এর নম্বর (${contacts[0].phone}) পাওয়া গেছে। নিচের কল বাটনে চাপ দিয়ে এখনই কথা বলুন।`)
        : (isEn
            ? 'No emergency phone number is saved yet. Please tap the red SOS button on your home screen.'
            : 'জরুরি ফোন নম্বর এখনো সেভ করা নেই। হোম স্ক্রিনের লাল SOS বাটনে চাপ দিন।');

      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'call_help', answer });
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
    // 9. SMALL TALK, GREETINGS, WELL-BEING, HELP, DATE/TIME
    // =========================================================================
    if (smallTalkPreview) {
      // What the person says about how they feel also counts as a mood check-in
      // (only their own words; "শরীর খারাপ" is about the body, not the mood).
      if (req.user.role === 'Elderly' && careSpaceId) {
        const chatMood = moodFromSmallTalk(smallTalkPreview.intent, rawText);
        if (chatMood) {
          recordMood({ careSpaceId, elderlyId: userId, mood: chatMood, note: userSaid, source: 'chat', tzOffsetMinutes: tzOffset })
            .catch(err => console.error('[Mood from chat]', err.message));
        }
      }
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: smallTalkPreview.intent, answer: smallTalkPreview.answer });
      return res.json({
        success: true,
        intent: smallTalkPreview.intent,
        action_taken: smallTalkPreview.action_taken,
        contacts: smallTalkPreview.contacts || [],
        suggested_replies: smallTalkPreview.suggested_replies || [],
        suggested_action: smallTalkPreview.suggested_action || null,
        answer: smallTalkPreview.answer,
        is_grounded: true,
      });
    }

    // =========================================================================
    // 10. STRUCTURED CARE Q&A (Identity, Summary, Medicines, Reminders, Memories, Profile)
    // =========================================================================
    const qLower = rawText.toLowerCase();

    // 10A. User Identity ("আমার নাম কি", "আমি কে")
    if (['আমার নাম', 'আমি কে', 'আমার পরিচয়', 'আমার পরিচয়', 'my name', 'who am i'].some(k => hasWord(qLower, k))) {
      const answer = isEn
        ? `Your name is ${patientName}${patientPhone ? ` (${patientPhone})` : ''}.`
        : `আপনার নাম ${patientName}${patientPhone ? ` এবং আপনার ফোন নম্বর ${patientPhone}` : ''}।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'user_identity', answer });
      return res.json({ success: true, intent: 'user_identity', action_taken: 'chat', answer, is_grounded: true });
    }

    // 10B. Daily Summary Query (live computation so latest doses/alerts/memories show immediately)
    if (['সামারি', 'সারাংশ', 'সারাদিন', 'আজকের অবস্থা', 'summary', 'today status'].some(k => hasWord(qLower, k))) {
      try {
        const fresh = await generateSummaryForElderly(careSpaceId, targetElderlyId, tzOffset);
        const sumAnswer = (isEn ? fresh?.summary_text_en : fresh?.summary_text) || fresh?.summary_text;
        if (sumAnswer) {
          await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'daily_summary', answer: sumAnswer });
          return res.json({ success: true, intent: 'daily_summary', answer: sumAnswer, is_grounded: true });
        }
      } catch (_) {}
      const [sumRows] = await pool.execute(
        'SELECT summary_text FROM daily_summaries WHERE care_space_id = ? AND elderly_id = ? ORDER BY summary_date DESC LIMIT 1',
        [careSpaceId, targetElderlyId]
      );
      if (sumRows.length > 0 && sumRows[0].summary_text) {
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'daily_summary', answer: sumRows[0].summary_text });
        return res.json({ success: true, intent: 'daily_summary', answer: sumRows[0].summary_text, is_grounded: true });
      }
    }

    // 10C. Medicines Query (checks today's logs AND active medicines+schedules!)
    const isWhereQuestion = ['কোথায়', 'কই', 'where', 'রাখা আছে', 'রেখেছি'].some(k => hasWord(qLower, k));

    // A saved medicine named in a when/dose question: answer from the schedule, not from
    // general drug knowledge.
    if (!isWhereQuestion && hasQuestionForm(rawText) && ['কয়টায়', 'কয়টা', 'কখন', 'কবে', 'কতটুকু', 'কত', 'ডোজ', 'সময়', 'when', 'what time', 'dose', 'how much'].some(k => hasWord(qLower, k))) {
      const [ownMeds] = await pool.execute(
        `SELECT m.name, m.dosage, m.instructions,
                GROUP_CONCAT(TIME_FORMAT(ms.time_of_day, '%H:%i') ORDER BY ms.time_of_day SEPARATOR ', ') AS times
         FROM medicines m LEFT JOIN medicine_schedules ms ON ms.medicine_id = m.id
         WHERE m.care_space_id = ? AND m.elderly_id = ? GROUP BY m.id`,
        [careSpaceId, targetElderlyId]
      );
      const named = ownMeds.filter(m => m.name && hasWord(qLower, String(m.name).split(/\s+/)[0]));
      if (named.length > 0) {
        const lines = named.map(m => isEn
          ? `${m.name}${m.dosage ? ` (${m.dosage})` : ''}: ${m.times || 'no time set'}${m.instructions ? ` — ${m.instructions}` : ''}`
          : `${m.name}${m.dosage ? ` (${m.dosage})` : ''} খাবেন প্রতিদিন ${m.times || '(সময় সেট করা নেই)'}${m.instructions ? ` — ${m.instructions}` : ''}`);
        const answer = isEn ? `Here is your schedule: ${lines.join('; ')}.` : `${lines.join('। ')}।`;
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'medication', answer });
        return res.json({
          success: true,
          intent: 'medication',
          ...(named.length === 1 ? { matched_medicine_name: named[0].name } : {}),
          answer,
          is_grounded: true,
        });
      }
    }
    const isReportQuestion = ['অ্যাডহেরেন্স', 'রিপোর্ট', 'শতাংশ', 'adherence', 'report'].some(k => hasWord(qLower, k));
    if (MEDICINE_KEYWORDS.some(k => hasWord(qLower, k)) && !isWhereQuestion && !isReportQuestion) {
      const { startUtcSql, endUtcSql } = getLocalDayBounds(tzOffset);
      const [medLogs] = await pool.execute(
        `SELECT ml.status, ml.scheduled_for, m.name, m.dosage, TIME_FORMAT(ms.time_of_day, '%H:%i') as time_of_day
         FROM medicine_logs ml
         JOIN medicine_schedules ms ON ml.schedule_id = ms.id
         JOIN medicines m ON ms.medicine_id = m.id
         WHERE ml.care_space_id = ? AND m.elderly_id = ?
           AND ml.scheduled_for >= ? AND ml.scheduled_for < ?
         ORDER BY ms.time_of_day ASC`,
        [careSpaceId, targetElderlyId, startUtcSql, endUtcSql]
      );

      let answer;
      if (medLogs.length > 0) {
        const fmt = l => `${l.name} (${l.dosage || (isEn ? '1 dose' : '১টি')} - ${l.time_of_day})`;
        const pending = medLogs.filter(l => l.status === 'Pending');
        // A pending dose whose time has passed is due now, not upcoming. It
        // becomes "Missed" only after the scheduler's grace period.
        const now = Date.now();
        const dueNow = pending.filter(l => new Date(l.scheduled_for).getTime() <= now);
        const upcoming = pending.filter(l => new Date(l.scheduled_for).getTime() > now);
        const missed = medLogs.filter(l => l.status === 'Missed');
        const taken = medLogs.filter(l => l.status === 'Taken' || l.status === 'Taken Late');
        const parts = [];
        if (dueNow.length > 0) {
          const listStr = dueNow.slice(0, 4).map(fmt).join(', ');
          parts.push(isEn ? `Due now, not taken yet: ${listStr}.` : `এখন খাওয়ার সময় হয়েছে, এখনো খাওয়া হয়নি: ${listStr}।`);
        }
        if (upcoming.length > 0) {
          const listStr = upcoming.slice(0, 4).map(fmt).join(', ');
          parts.push(isEn ? `Upcoming medicines today: ${listStr}.` : `আজকের বাকি থাকা ওষুধগুলো হলো: ${listStr}।`);
        }
        if (missed.length > 0) {
          const listStr = missed.slice(0, 4).map(fmt).join(', ');
          parts.push(isEn
            ? `Not taken on time: ${listStr}. Please check with your caregiver before taking a late dose.`
            : `যেগুলো সময়মতো খাওয়া হয়নি: ${listStr}। দেরিতে খাওয়ার আগে কেয়ারগিভার বা ডাক্তারের পরামর্শ নিন।`);
        }
        if (parts.length === 0) {
          parts.push(taken.length === medLogs.length
            ? (isEn
                ? `All ${medLogs.length} scheduled medicines for today have already been taken.`
                : `আজকের নির্ধারিত সবগুলো (${medLogs.length}টি) ওষুধ খাওয়া সম্পন্ন হয়েছে।`)
            : (isEn
                ? `No more medicines are due today (${taken.length} of ${medLogs.length} taken).`
                : `আজ আর কোনো ওষুধ বাকি নেই (${medLogs.length}টির মধ্যে ${taken.length}টি খাওয়া হয়েছে)।`));
        }
        answer = parts.join(' ');
      } else {
        const [meds] = await pool.execute(
          `SELECT m.id, m.name, m.dosage,
                  GROUP_CONCAT(TIME_FORMAT(ms.time_of_day, '%H:%i') ORDER BY ms.time_of_day SEPARATOR ', ') as times
           FROM medicines m
           LEFT JOIN medicine_schedules ms ON ms.medicine_id = m.id
           WHERE m.care_space_id = ? AND m.elderly_id = ?
           GROUP BY m.id
           ORDER BY m.id DESC LIMIT 5`,
          [careSpaceId, targetElderlyId]
        );
        if (meds.length > 0) {
          const listStr = meds.map(m => `${m.name}${m.dosage ? ` (${m.dosage})` : ''}${m.times ? ` — ${m.times}` : ''}`).join(', ');
          answer = isEn ? `Your saved medicines: ${listStr}.` : `আপনার সেভ করা ওষুধগুলো হলো: ${listStr}।`;
        } else {
          answer = isEn
            ? "No medicines are saved yet. Tell me something like 'Save Napa 500mg at 9 AM' to add one."
            : "আপনার এখনো কোনো ওষুধ সেভ করা নেই। নতুন ওষুধ যোগ করতে চাইলে বলুন, যেমন: 'সকাল ৯টায় নাপা ৫০০mg সেট কর'।";
        }
      }
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'medication', answer });
      return res.json({ success: true, intent: 'medication', answer, is_grounded: true });
    }

    // 10D. Reminders Query
    if (['রিমাইন্ডার', 'রুটিন', 'অ্যালার্ম', 'reminder', 'routine', 'alarm'].some(k => hasWord(qLower, k))) {
      const [rems] = await pool.execute(
        `SELECT title, time_of_day FROM care_space_reminders
         WHERE care_space_id = ? AND is_active = TRUE AND (elderly_id = ? OR elderly_id IS NULL)
         ORDER BY time_of_day ASC LIMIT 5`,
        [careSpaceId, targetElderlyId]
      );
      const answer = rems.length > 0
        ? (isEn
            ? `Active reminders: ${rems.map(r => `${r.title} (${r.time_of_day})`).join(', ')}.`
            : `আপনার সক্রিয় রিমাইন্ডারগুলো হলো: ${rems.map(r => `${r.title} (${r.time_of_day})`).join(', ')}।`)
        : (isEn
            ? "No active reminders right now. Tell me 'Remind me to walk at 5 PM' to set one."
            : "আপনার এখনো কোনো সক্রিয় রিমাইন্ডার নেই। নতুন রিমাইন্ডার দিতে চাইলে বলুন, যেমন: 'বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও'।");
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'reminder_query', answer });
      return res.json({ success: true, intent: 'reminder_query', answer, is_grounded: true });
    }

    // 10D2. Mood / Activity / Adherence Report / Alerts / Family Code & Members Queries
    if (['মুড', 'mood'].some(k => hasWord(qLower, k))) {
      const since = shiftDate(localDate(tzOffset), -6);
      const [mRows] = await pool.execute(
        `SELECT id, mood, DATE_FORMAT(local_date, '%Y-%m-%d') AS local_date FROM mood_checkins
         WHERE care_space_id = ? AND elderly_id = ? AND local_date >= ? ORDER BY id ASC`,
        [careSpaceId, targetElderlyId, since]
      );
      const perDay = latestPerDay(mRows);
      const counts = { good: 0, okay: 0, low: 0 };
      let latest = null;
      for (const [, val] of perDay) { counts[val.mood] = (counts[val.mood] || 0) + 1; latest = val.mood; }
      const bnMood = { good: 'ভালো', okay: 'স্বাভাবিক', low: 'মন খারাপ' };
      const answer = latest
        ? (isEn
            ? `Last 7 days mood for ${patientName}: Good ${counts.good}d, Okay ${counts.okay}d, Low ${counts.low}d (latest: ${latest}).`
            : `${patientName}-এর গত ৭ দিনের মুড: ভালো ${counts.good} দিন, স্বাভাবিক ${counts.okay} দিন, মন খারাপ ${counts.low} দিন (সর্বশেষ: ${bnMood[latest] || latest})।`)
        : (isEn ? 'No mood check-ins recorded in the last 7 days.' : 'গত ৭ দিনে কোনো মুড চেক-ইন রেকর্ড হয়নি।');
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'mood_query', answer });
      return res.json({ success: true, intent: 'mood_query', answer, is_grounded: true });
    }

    if (['ব্রেইন', 'মস্তিষ্ক', 'অ্যাক্টিভিটি', 'brain', 'activity', 'activities'].some(k => hasWord(qLower, k))) {
      const [[brainStats]] = await pool.execute(
        `SELECT COUNT(*) AS sessions, COALESCE(SUM(correct), 0) AS correct, COALESCE(SUM(total), 0) AS total
         FROM brain_sessions WHERE care_space_id = ? AND elderly_id = ? AND created_at >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 7 DAY)`,
        [careSpaceId, targetElderlyId]
      );
      const [[calmStats]] = await pool.execute(
        `SELECT COUNT(*) AS sessions FROM calm_sessions
         WHERE care_space_id = ? AND elderly_id = ? AND created_at >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 7 DAY)`,
        [careSpaceId, targetElderlyId]
      );
      const answer = isEn
        ? `7-day activities for ${patientName}: ${brainStats.sessions} brain session(s) (${brainStats.correct}/${brainStats.total} correct), ${calmStats.sessions} breathing session(s).`
        : `গত ৭ দিনে ${patientName}-এর অ্যাক্টিভিটি: ব্রেইন ব্যায়াম ${brainStats.sessions} বার (সঠিক ${brainStats.correct}/${brainStats.total}), শ্বাসের ব্যায়াম ${calmStats.sessions} বার।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'activity_query', answer });
      return res.json({ success: true, intent: 'activity_query', answer, is_grounded: true });
    }

    if (['অ্যাডহেরেন্স', 'রিপোর্ট', 'শতাংশ', 'adherence', 'report'].some(k => hasWord(qLower, k)) && !isWhereQuestion) {
      const [logs] = await pool.execute(
        `SELECT ml.status FROM medicine_logs ml
         JOIN medicine_schedules ms ON ml.schedule_id = ms.id
         JOIN medicines m ON ms.medicine_id = m.id
         WHERE ml.care_space_id = ? AND m.elderly_id = ?
           AND ml.scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 7 DAY) AND ml.scheduled_for <= UTC_TIMESTAMP()`,
        [careSpaceId, targetElderlyId]
      );
      const total = logs.length;
      const taken = logs.filter(l => l.status === 'Taken' || l.status === 'Taken Late').length;
      const missed = logs.filter(l => l.status === 'Missed').length;
      const pct = total > 0 ? Math.round((taken / total) * 100) : 100;
      const answer = total > 0
        ? (isEn
            ? `7-day medicine adherence for ${patientName}: ${pct}% (${taken}/${total} taken, ${missed} missed).`
            : `${patientName}-এর গত ৭ দিনের ওষুধ খাওয়ার হার ${pct}% (মোট ${total}টির মধ্যে ${taken}টি নেওয়া হয়েছে, মিসড ${missed}টি)।`)
        : (isEn ? 'No medicine doses scheduled in the last 7 days.' : 'গত ৭ দিনে কোনো নির্ধারিত ওষুধের ডোজ ছিল না।');
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'report_query', answer });
      return res.json({ success: true, intent: 'report_query', answer, is_grounded: true });
    }

    if (['অ্যালার্ট', 'বিভ্রান্তি', 'alert', 'alerts', 'confusion'].some(k => hasWord(qLower, k))) {
      const [[sosCnt]] = await pool.execute("SELECT COUNT(*) AS n FROM emergency_alerts WHERE care_space_id = ? AND status = 'Active'", [careSpaceId]);
      const [[confCnt]] = await pool.execute("SELECT COUNT(*) AS n FROM confusion_events WHERE care_space_id = ? AND status = 'Active'", [careSpaceId]);
      const [[missCnt]] = await pool.execute(
        `SELECT COUNT(*) AS n FROM medicine_logs WHERE care_space_id = ? AND status = 'Missed' AND COALESCE(auto_closed, 0) = 0 AND action_by IS NULL AND scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 7 DAY)`,
        [careSpaceId]
      );
      const totalA = (sosCnt.n || 0) + (confCnt.n || 0) + (missCnt.n || 0);
      const answer = totalA > 0
        ? (isEn
            ? `Active alerts: ${sosCnt.n} SOS, ${confCnt.n} confusion, ${missCnt.n} missed dose(s).`
            : `বর্তমানে সক্রিয় অ্যালার্ট: SOS ${sosCnt.n}টি, বিভ্রান্তি ${confCnt.n}টি, মিসড ডোজ ${missCnt.n}টি।`)
        : (isEn ? 'No active alerts right now.' : 'এই মুহূর্তে কোনো সক্রিয় অ্যালার্ট নেই।');
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'alerts_query', answer });
      return res.json({ success: true, intent: 'alerts_query', answer, is_grounded: true });
    }

    if (['ফ্যামিলি কোড', 'কানেক্ট কোড', 'সদস্য', 'মেম্বার', 'family code', 'connect code', 'members'].some(k => hasWord(qLower, k))) {
      const code = careSpaceId ? await getFamilyCode(pool, careSpaceId) : null;
      const [members] = await pool.execute(
        `SELECT u.first_name, u.last_name, u.role FROM care_space_members m JOIN users u ON m.user_id = u.id WHERE m.care_space_id = ?`,
        [careSpaceId]
      );
      const mList = members.map(m => `${`${m.first_name || ''} ${m.last_name || ''}`.trim()} (${m.role})`).join(', ');
      const answer = isEn
        ? `Family code: ${code || 'N/A'}. Members: ${mList || 'None'}.`
        : `আপনার ফ্যামিলি কোড হলো: ${code || 'নেই'}। সদস্যরা: ${mList || 'কেউ নেই'}।`;
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'members_query', answer });
      return res.json({ success: true, intent: 'members_query', answer, is_grounded: true });
    }

    // 10E. Profile / Doctor / Blood Group / Caregiver / Emergency Contact Query
    // Questions about WHEN something happens (e.g. "when is the doctor's appointment") are
    // answered from saved memories below, not from the static profile.
    const qNfc = nfc(qLower);
    const isScheduleQuestion = ['অ্যাপয়েন্টমেন্ট', 'এপয়েন্টমেন্ট', 'অ্যাপোয়েন্টমেন্ট', 'সিরিয়াল', 'কবে', 'কখন', 'কয়টায়', 'কটায়', 'appointment', 'when', 'what time', 'visit']
      .some(k => qNfc.includes(nfc(k)));
    const wantsContactNumber = ['ফোন', 'নম্বর', 'নাম্বার', 'জরুরি', 'কল', 'যোগাযোগ', 'phone', 'number', 'contact', 'call']
      .some(k => qNfc.includes(nfc(k)));
    const asksBloodGroup = ['ব্লাড গ্রুপ', 'রক্তের গ্রুপ', 'blood group', 'blood type'].some(k => hasWord(qLower, k));
    if (!isWhereQuestion && (asksBloodGroup || ['ডাক্তার', 'অ্যালার্জি', 'জরুরি', 'ফোন', 'নম্বর', 'নাম্বার', 'কেয়ারগিভার', 'কেয়ারগিভার', 'doctor', 'allergy', 'phone', 'contact', 'caregiver'].some(k => hasWord(qLower, k)))) {
      const parts = [];
      if (qLower.includes('কেয়ারগিভার') || qLower.includes('কেয়ারগিভার') || qLower.includes('caregiver')) {
        if (caregiverNames.length > 0) {
          parts.push(isEn ? `Caregiver(s): ${caregiverNames.join(', ')}.` : `আপনার কেয়ারগিভার হলেন: ${caregiverNames.join(', ')}।`);
        }
      }
      if (qLower.includes('ডাক্তার') || qLower.includes('doctor')) {
        if (profile?.primary_doctor_name || profile?.primary_doctor_phone) {
          parts.push(isEn
            ? `Doctor: ${profile.primary_doctor_name || 'assigned doctor'}${profile.primary_doctor_phone ? ` (${profile.primary_doctor_phone})` : ''}.`
            : `চিকিৎসকের নাম ${profile.primary_doctor_name || 'সংরক্ষিত'}${profile.primary_doctor_phone ? `, ফোন: ${profile.primary_doctor_phone}` : ''}।`);
        }
      }
      if (asksBloodGroup) {
        if (profile?.blood_group) {
          parts.push(isEn ? `Blood group: ${profile.blood_group}.` : `রক্তের গ্রুপ হলো ${profile.blood_group}।`);
        }
      }
      if (qLower.includes('অ্যালার্জি') || qLower.includes('allergy')) {
        if (profile?.allergies) {
          parts.push(isEn ? `Allergies: ${profile.allergies}.` : `অ্যালার্জি: ${profile.allergies}।`);
        }
      }
      if (parts.length === 0 && contacts.length > 0 && wantsContactNumber) {
        const c = contacts[0];
        parts.push(isEn ? `${c.name} (${c.role}): ${c.phone}` : `${c.name}-এর নম্বর: ${c.phone}।`);
      }
      if (parts.length > 0 && !isScheduleQuestion) {
        const answer = parts.join(' ');
        await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'care_profile', answer });
        return res.json({ success: true, intent: 'care_profile', answer, contacts, is_grounded: true });
      }
    }

    // 10F. Memory Overview Query ("আমার কি কি স্মৃতি আছে")
    const [memories] = await pool.execute(
      `SELECT id, raw_text, category, created_at
       FROM memories
       WHERE care_space_id = ? AND (elderly_id = ? OR elderly_id IS NULL)
       ORDER BY id DESC LIMIT 200`,
      [careSpaceId, targetElderlyId]
    );

    if (['কি কি স্মৃতি', 'কী কী স্মৃতি', 'সব স্মৃতি', 'স্মৃতির তালিকা', 'শেষ স্মৃতি', 'my memories', 'saved memories'].some(k => hasWord(qLower, k))) {
      const answer = memories.length > 0
        ? (isEn
            ? `Your latest saved memories:\n${memories.slice(0, 5).map(m => `• ${m.raw_text}`).join('\n')}`
            : `আপনার সাম্প্রতিক সেভ করা স্মৃতিগুলো:\n${memories.slice(0, 5).map(m => `• ${m.raw_text}`).join('\n')}`)
        : (isEn
            ? 'No memories saved yet. Tell me something and say save to store it.'
            : 'এখনো কোনো স্মৃতি সেভ করা নেই। কোনো কিছু মনে রাখতে চাইলে আমাকে বলুন।');
      await logTurn({ careSpaceId, userId, rawText: userSaid, targetElderlyId: confirmedTarget, intent: 'memory_list', answer });
      return res.json({ success: true, intent: 'memory_list', answer, is_grounded: true });
    }

    // =========================================================================
    // 11. GROUNDED MEMORY Q&A + PHOTO + HEALTH GUIDANCE + OPTIONAL LLM + CONFUSION
    // =========================================================================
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
    let actionTaken = null;
    let extraContacts = [];
    let matches = aiResult.matches || [];
    let matchedMemoryId = matches[0]?.memory_id || null;

    // Grounding is decided here, not by the engine's similarity score: a memory answers
    // the question only if it contains every key word of the question (see groundMemory).
    // This also covers English/Banglish questions about Bengali memories, and keeps
    // working when the AI engine is asleep (fallback).
    if (aiResult.fallback || !aiResult.success) res.setHeader('X-AI-Fallback', '1');
    const grounded = groundMemory(rawText, memories);
    if (grounded) {
      isGrounded = true;
      matchedMemoryId = grounded.id;
      // An English note answered through a Bengali template comes back with Bengali
      // suffixes glued to English words ("drawerে"); quote such notes as saved instead.
      const mixedScript = /[A-Za-z][\u0980-\u09FF]/u.test(String(aiResult.answer || ''));
      const engineAgrees = !aiResult.fallback && aiResult.success && aiResult.is_grounded !== false
        && Number(matches[0]?.memory_id) === Number(grounded.id) && aiResult.answer && !mixedScript;
      const fullText = String(grounded.raw_text || '').trim();
      if (engineAgrees) {
        // The engine's short sentence ("চশমা রাখা আছে ড্রয়ারে।") plus the caregiver's own words.
        answer = nfc(aiResult.answer).includes(nfc(fullText))
          ? aiResult.answer
          : `${aiResult.answer} (${isEn ? 'Saved note' : 'সংরক্ষিত তথ্য'}: "${fullText}")`;
      } else {
        answer = isEn ? `According to your saved memory: ${fullText}` : `সংরক্ষিত তথ্য অনুযায়ী: ${fullText}`;
        matches = [{ memory_id: grounded.id, raw_text: fullText, bm25_score: 1, cosine_score: 0, hybrid_score: 1, retrieved_by: 'BM25' }];
      }
    } else {
      isGrounded = false;
      matches = [];
      matchedMemoryId = null;
    }

    // If personal memory retrieval did not find a match:
    // 1) Check CareMind Health Guidance
    // 2) Call CareMind Python AI Engine Open-Domain Chat (/v1/chat: Math + Curated Knowledge RAG + Wikipedia)
    // 3) Run Node Direct Math / Wikipedia fallback if Python AI Engine was sleeping
    // 4) Fall back to CareMind Python Intent Classifier (emergency / chitchat / medication)
    if (!isGrounded) {
      const healthHit = detectHealthWellnessAnswer(rawText, isEn, contacts);
      if (healthHit) {
        answer = healthHit.answer;
        intent = healthHit.intent;
        actionTaken = healthHit.action_taken;
        extraContacts = healthHit.contacts || [];
        isGrounded = true;
      } else {
        let openAns = null;
        // Emergencies go straight to the call/SOS answer below, and personal questions
        // ("where is my wallet") never go to Wikipedia; only arithmetic is answered for them.
        if (intent !== 'emergency') {
          if (isPersonalQuestion(rawText)) {
            openAns = tryNodeMath(rawText, isEn);
          } else {
            try {
              const chatRes = await aiClient.chat(rawText, isEn ? 'en' : 'bn');
              if (chatRes.success && chatRes.answered && chatRes.answer) {
                openAns = chatRes.answer;
              }
            } catch (_) {}

            if (!openAns) {
              openAns = tryNodeMath(rawText, isEn) || (await fetchNodeWikiSummary(rawText, isEn));
            }
          }
        }

        if (openAns) {
          answer = openAns;
          intent = 'knowledge_answer';
          actionTaken = 'knowledge_answer';
        } else if (intent === 'emergency') {
          actionTaken = contacts.length > 0 ? 'offer_call' : 'chat';
          extraContacts = contacts;
          answer = isEn
            ? 'This sounds urgent! Please tap Call below to reach your caregiver/doctor immediately, or press the red SOS button.'
            : 'মনে হচ্ছে জরুরি সাহায্য দরকার! নিচের বাটনে চাপ দিয়ে এখনই পরিবার বা ডাক্তারকে কল করুন, অথবা লাল SOS বাটনে চাপ দিন।';
        } else if (intent === 'chitchat') {
          actionTaken = 'chat';
          answer = isEn
            ? 'I am here with you! You can ask how I am, check your medicines, save a memory, or set a reminder anytime.'
            : 'আমি আপনার সাথেই আছি! যেকোনো সময় কুশল জানতে, ওষুধ সেট করতে, স্মৃতি সেভ করতে বা রিমাইন্ডার দিতে আমাকে বলতে পারেন।';
        } else if (intent === 'medication') {
          actionTaken = 'ask_medicine_details';
          answer = isEn
            ? "I couldn't find that in your saved medicines yet. To add one, say for example: 'Save Napa 500mg at 9 AM'."
            : "এই ওষুধের তথ্য এখনো পাওয়া যায়নি। নতুন ওষুধ সেট করতে চাইলে বলুন — যেমন: 'সকাল ৯টায় নাপা ৫০০mg সেট কর'।";
        } else {
          // "নিলা কে?", "...নাম কি?", "...কোথায়?" are about the person's own world when
          // nothing (memory, knowledge base, encyclopedia) answered them.
          const unknownKind = parseUnknownQuestion(rawText).kind;
          const looksPersonal = isPersonalQuestion(rawText) || ['who', 'name', 'where'].includes(unknownKind)
            || hasQuestionForm(rawText) && (actingForPatient
            || ['চশমা', 'চাবি', 'টাকা', 'ব্যাগ', 'ফোন', 'ছেলে', 'মেয়ে', 'নাম', 'wallet', 'key', 'glasses'].some(k => hasWord(qLower, k)));
          if (looksPersonal) {
            // Ask the person to tell us, and wait for the reply: a short answer like
            // "রাকিব" is then saved as "আমার ছেলের নাম রাকিব" (see composeMemoryFromReply).
            answer = buildAskBack(rawText, isEn);
            intent = 'awaiting_memory_details';
            actionTaken = 'ask_memory_details';
          } else {
            answer = isEn
              ? "Sorry, I didn't quite catch that. Could you say it another way? I can help with your medicines, reminders, things you want me to remember, or general questions."
              : 'দুঃখিত, কথাটা ঠিক ধরতে পারিনি। একটু অন্যভাবে বলবেন? আমি আপনার ওষুধ, রিমাইন্ডার, মনে রাখার মতো কথা কিংবা সাধারণ যেকোনো প্রশ্নে সাহায্য করতে পারি।';
          }
        }
      }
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

    const questionId = await logTurn({
      careSpaceId,
      userId,
      rawText: userSaid,
      targetElderlyId: confirmedTarget,
      intent,
      answer,
      isGrounded,
      matches,
    });

    // Send response immediately without blocking UX on background confusion analysis
    return res.json({
      success: true,
      answer,
      intent,
      action_taken: actionTaken,
      matches,
      matched_image_data: matchedImageData,
      // Lets the app open the photo again later by its memory id.
      matched_memory_id: matchedImageData ? matchedMemoryId : null,
      // Call buttons only where calling family helps: an urgent or health answer
      // (extraContacts), or "I don't know this, maybe ask your family" (ask-back).
      // A plain answer from memory does not need them.
      contacts: extraContacts.length > 0 ? extraContacts : (actionTaken === 'ask_memory_details' ? contacts : []),
      is_grounded: isGrounded,
      confusion: { detected: false }
    });
    };

    const compoundParts = !pendingIntent ? splitCompoundCommands(rawText) : null;
    if (compoundParts && !(elderlyList.length > 1 && !confirmedTarget && compoundParts.some(p => MUTATING_COMMANDS.has(classifyUtterance(normalizeSpokenNumbers(p)))))) {
      let curEntity = lastEntity;
      const answers = [];
      const merged = { success: true, intent: 'multi_action', action_taken: 'chat', is_grounded: true };
      const allContacts = [];
      const deletedScheds = [];
      for (const part of compoundParts) {
        const resObj = await executeSingleClause(part, { activeEntity: curEntity });
        const resPart = resObj?.payload;
        if (!resPart) continue;
        if (resPart.answer) answers.push(resPart.answer);
        const extracted = extractEntityFromPayload(resPart);
        if (extracted) curEntity = extracted;
        if (resPart.created_medicine) { merged.created_medicine = resPart.created_medicine; merged.action_taken = 'medicine_added'; }
        if (resPart.updated_medicine) { merged.updated_medicine = resPart.updated_medicine; merged.action_taken = resPart.action_taken; }
        if (resPart.created_reminder) { merged.created_reminder = resPart.created_reminder; merged.action_taken = 'reminder_created'; }
        if (resPart.updated_reminder) { merged.updated_reminder = resPart.updated_reminder; merged.action_taken = resPart.action_taken; }
        if (Array.isArray(resPart.deleted_schedule_ids)) deletedScheds.push(...resPart.deleted_schedule_ids);
        if (resPart.action_taken && merged.action_taken === 'chat') merged.action_taken = resPart.action_taken;
        if (resPart.navigate_to) { merged.navigate_to = resPart.navigate_to; merged.action_taken = 'navigate'; }
        if (Array.isArray(resPart.contacts)) allContacts.push(...resPart.contacts);
      }
      if (deletedScheds.length > 0) merged.deleted_schedule_ids = deletedScheds;
      if (allContacts.length > 0) merged.contacts = allContacts;
      merged.answer = answers.join('\n');
      await rootLogTurn({
        careSpaceId,
        userId,
        rawText: userSaid,
        targetElderlyId: confirmedTarget,
        intent: 'multi_action',
        answer: merged.answer,
        pendingContext: curEntity ? { last_entity: curEntity } : null,
      });
      return outerRes.json(merged);
    }

    const singleOut = await executeSingleClause(rawText, { activeEntity: lastEntity });
    const singlePayload = singleOut?.payload || { success: false, answer: '' };
    const singleLogged = singleOut?.loggedArgs || {};
    const finalEntity = extractEntityFromPayload(singlePayload) || lastEntity;
    const baseCtx = singleLogged.pendingContext && typeof singleLogged.pendingContext === 'object'
      ? singleLogged.pendingContext
      : null;
    const mergedCtx = finalEntity
      ? { ...(baseCtx || {}), last_entity: finalEntity }
      : baseCtx;
    await rootLogTurn({
      careSpaceId,
      userId,
      rawText: singleLogged.rawText || userSaid,
      targetElderlyId: singleLogged.targetElderlyId ?? confirmedTarget,
      intent: singleLogged.intent || singlePayload.intent || 'chat',
      answer: singleLogged.answer || singlePayload.answer || '',
      isGrounded: singleLogged.isGrounded ?? (singlePayload.is_grounded !== false),
      matches: singleLogged.matches || singlePayload.matches || [],
      pendingContext: mergedCtx,
    });
    return outerRes.json(singlePayload);
  } catch (err) {
    console.error('[Ask Endpoint Error]:', err);
    outerRes.status(500).json({ error: 'Failed processing question' });
  }
});

module.exports = router;
module.exports.shouldCheckConfusion = shouldCheckConfusion;
