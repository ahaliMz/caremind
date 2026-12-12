// Reminiscence: the assistant brings back one of the person's own saved memories
// (a photo first, when there is one), asks a couple of gentle open questions, and
// offers to save what they tell as a new memory. Templates only: predictable,
// works without the AI engine, never invents facts about the person's life.
const pool = require('../db');

const nfc = (s) => String(s || '').normalize('NFC');
const B = '(?<![\\w\\u0980-\\u09FF])';
const E = '(?![\\w\\u0980-\\u09FF])';
const has = (text, word) => new RegExp(`${B}${nfc(word).replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}`, 'iu').test(nfc(text));

/**
 * Starts a reminiscence chat. Needs "old days / memories" AND "story/talk", so
 * "একটা গল্প বলো" (tell me a story) stays with the story teller and
 * "স্মৃতি দেখাও" (open memories) stays navigation.
 */
const TRIGGER_RE = new RegExp(
  [
    `(?:পুরনো|পুরোনো|পুরানো|আগের)\\s+(?:দিনের\\s+|দিনগুলোর\\s+|কোনো\\s+)?(?:স্মৃতির\\s+)?(?:গল্প|কথা)\\s*(?:করি|করো|করুন|বলি|শুনি|শোনাও|বলো)?`,
    `(?:পুরনো|পুরোনো|পুরানো)\\s+স্মৃতি(?:\\s+নিয়ে)?\\s+(?:গল্প|কথা)`,
    `স্মৃতির\\s+গল্প`,
    `আর\\s+(?:একটা|একটি)\\s+(?:স্মৃতি|গল্প)`,
    `\\breminisce\\b`,
    `\\b(?:talk|chat)\\s+about\\s+(?:the\\s+)?old\\s+(?:days|times|memories)\\b`,
    `\\bold\\s+memories\\b`,
    `\\banother\\s+memory\\b`,
  ].map(p => `(?:${p})`).join('|'),
  'iu'
);

function isReminisceTrigger(text) {
  return TRIGGER_RE.test(nfc(text));
}

/** "আর একটা" / "another one": a different memory, inside a reminiscence chat. */
function isAnotherRequest(text) {
  const t = nfc(text);
  return /^(?:আর\s+(?:একটা|একটি)(?:\s+(?:স্মৃতি|গল্প))?|another(?:\s+(?:one|memory))?)[\s?।!.]*$/iu.test(t)
    || isReminisceTrigger(t) && /আর\s+(?:একটা|একটি)|another/iu.test(t);
}

const YES = ['হ্যাঁ', 'হা', 'জি', 'জ্বি', 'অবশ্যই', 'সেভ', 'রাখো', 'রেখে দাও', 'yes', 'sure', 'ok', 'okay', 'save'];
const NO = ['না', 'নাহ', 'no', 'dont', "don't"];

const wholeWord = (text, word) =>
  new RegExp(`${B}${nfc(word).replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}${E}`, 'iu').test(nfc(text));

/** Whole words only: "হা" must not match "হাঁটা". */
function isYes(text) {
  return YES.some(w => wholeWord(text, w)) && !isNo(text);
}

function isNo(text) {
  const t = nfc(text).trim();
  return NO.some(w => new RegExp(`${B}${w}${E}`, 'iu').test(t));
}

/** Memories that make a story: people, family, events. Not where things are kept. */
const STORY_CATEGORIES = ['Family', 'Person', 'Personal Event', 'Other'];

/**
 * One of the person's own memories: photos first, then the ones talked about
 * least recently. [excludeId] avoids repeating the memory just talked about.
 */
async function pickMemory({ careSpaceId, elderlyId, excludeId = null, memoryId = null }) {
  const params = [careSpaceId, elderlyId];
  let extra = '';
  if (memoryId) {
    extra = ' AND id = ?';
    params.push(memoryId);
  } else if (excludeId) {
    extra = ' AND id <> ?';
    params.push(excludeId);
  }
  const [rows] = await pool.execute(
    `SELECT id, raw_text, category, image_data FROM memories
     WHERE care_space_id = ? AND (elderly_id = ? OR elderly_id IS NULL)
       AND category IN (${STORY_CATEGORIES.map(() => '?').join(',')})${extra}
     ORDER BY (image_data IS NOT NULL AND image_data <> '') DESC,
              (last_reminisced_at IS NULL) DESC, last_reminisced_at ASC, id DESC
     LIMIT 1`,
    [careSpaceId, elderlyId, ...STORY_CATEGORIES, ...params.slice(2)]
  );
  if (!rows.length) return null;
  await pool.execute('UPDATE memories SET last_reminisced_at = UTC_TIMESTAMP() WHERE id = ?', [rows[0].id]);
  const r = rows[0];
  return { id: Number(r.id), text: nfc(r.raw_text).trim(), category: r.category, photo: r.image_data || null };
}

/**
 * Category for a saved story: the one of the memory it grew from, so the story
 * is picked again later and never mistaken for where an object is kept.
 */
function storyCategory(category) {
  return STORY_CATEGORIES.includes(category) ? category : 'Personal Event';
}

/** The person's story lines as one readable memory, each ending as a sentence. */
function storyText(lines) {
  return lines
    .map(l => nfc(String(l)).trim())
    .filter(Boolean)
    .map(l => (/[।.!?]$/u.test(l) ? l : `${l}${/[\u0980-\u09FF]/u.test(l) ? '।' : '.'}`))
    .join(' ')
    .slice(0, 2000);
}

const pick = (list, seed) => list[Math.abs(Number(seed) || 0) % list.length];

const TEXT = {
  opener: {
    bn: (m) => `চলুন, একটা পুরনো স্মৃতি নিয়ে একটু গল্প করি। আপনার স্মৃতিতে আছে: “${m.text}”।${m.photo ? ' ছবিটা দেখুন।' : ''}`,
    en: (m) => `Let's talk about one of your memories for a while. You once told me: “${m.text}”.${m.photo ? ' Here is the photo.' : ''}`,
  },
  firstQuestion: {
    'Family': { bn: ['পরিবারের সবার সাথে আপনার প্রিয় কোনো স্মৃতি আছে? একটু বলবেন?'], en: ['Do you have a favourite memory with them? Would you tell me?'] },
    'Person': { bn: ['এই মানুষটির কথা মনে পড়লে কোন দিনটার কথা সবচেয়ে বেশি মনে আসে?'], en: ['When you think of them, which day comes to mind first?'] },
    'Personal Event': { bn: ['সেই দিনটার কথা কি মনে পড়ে? কে কে ছিলেন, কেমন লেগেছিল?'], en: ['Do you remember that day? Who was there, and how did it feel?'] },
    'Other': {
      bn: ['এই স্মৃতিটা নিয়ে আর একটু বলবেন? তখন কেমন লাগত?', 'এর কথা মনে পড়লে কী মনে আসে? একটু বলবেন?'],
      en: ['Would you tell me a little more about it? How did it feel back then?', 'What comes to mind when you think of it?'],
    },
  },
  ack: {
    bn: ['আহা, কী সুন্দর স্মৃতি!', 'শুনে মনটা ভরে গেল।', 'বাহ, খুব ভালো লাগলো শুনে।'],
    en: ['What a lovely memory!', 'That warms my heart.', 'How wonderful to hear.'],
  },
  secondQuestion: {
    bn: ['সেই সময়ের সবচেয়ে মজার বা প্রিয় মুহূর্ত কোনটা ছিল?', 'সেই সময়ের আর কারো কথা মনে পড়ে?'],
    en: ['What was the happiest or funniest moment of that time?', 'Do you remember anyone else from that time?'],
  },
  saveQuestion: {
    bn: 'আপনার এই কথাগুলো কি স্মৃতি হিসেবে সেভ করে রাখব, যাতে পরে আবার মনে করিয়ে দিতে পারি?',
    en: 'Shall I save what you told me as a memory, so I can remind you of it later?',
  },
  saved: {
    bn: 'সেভ করে রাখলাম। গল্প করে খুব ভালো লাগলো! যখন ইচ্ছা আবার পুরনো দিনের গল্প করবেন।',
    en: 'Saved. I really enjoyed our talk! Come back for another story any time.',
  },
  notSaved: {
    bn: 'ঠিক আছে, সেভ করলাম না। গল্প করে খুব ভালো লাগলো!',
    en: "Alright, I won't save it. I really enjoyed our talk!",
  },
  goodbye: {
    bn: 'ঠিক আছে, আজ এ পর্যন্তই থাক। গল্প করে খুব ভালো লাগলো! যখন ইচ্ছা আবার বলবেন।',
    en: "Alright, let's stop here for today. I enjoyed our talk! Come back any time.",
  },
  noMemories: {
    bn: 'এখনো গল্প করার মতো কোনো স্মৃতি সেভ করা নেই। আপনার জীবনের একটা সুন্দর দিনের কথা বলবেন? আমি মনে রেখে দেব।',
    en: "There are no memories to talk about yet. Would you tell me about a happy day from your life? I'll remember it.",
  },
  notElderly: {
    bn: 'পুরনো স্মৃতির গল্প বয়স্ক সদস্যের অ্যাপ থেকে করা যায়। স্মৃতি ব্যাংকে পরিবারের ছবি আর পুরনো দিনের কথা যোগ করলে গল্পগুলো আরও সুন্দর হবে।',
    en: "Reminiscence happens in the elderly member's app. Adding family photos and old stories to the memory bank makes these talks richer.",
  },
  moreReplies: { bn: ['আর একটা স্মৃতি', 'থাক, পরে করব'], en: ['Another memory', "Let's stop for now"] },
  saveReplies: { bn: ['হ্যাঁ, সেভ করো', 'না, থাক'], en: ['Yes, save it', 'No, thanks'] },
};

const lang = (isEn) => (isEn ? 'en' : 'bn');

function openerText(memory, isEn) {
  const questions = TEXT.firstQuestion[memory.category] || TEXT.firstQuestion.Other;
  return `${TEXT.opener[lang(isEn)](memory)} ${pick(questions[lang(isEn)], memory.id)}`;
}

function followUpText(memoryId, isEn) {
  return `${pick(TEXT.ack[lang(isEn)], memoryId)} ${pick(TEXT.secondQuestion[lang(isEn)], memoryId)}`;
}

function saveQuestionText(memoryId, isEn) {
  return `${pick(TEXT.ack[lang(isEn)], Number(memoryId) + 1)} ${TEXT.saveQuestion[lang(isEn)]}`;
}

const text = (key, isEn) => TEXT[key][lang(isEn)];

module.exports = {
  isReminisceTrigger,
  isAnotherRequest,
  isYes,
  isNo,
  pickMemory,
  openerText,
  followUpText,
  saveQuestionText,
  storyCategory,
  storyText,
  text,
  STORY_CATEGORIES,
};
