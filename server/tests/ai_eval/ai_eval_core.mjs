// CareMind AI evaluation harness — Core set (97 cases).
// Usage (from server/): node tests/ai_eval/ai_eval_core.mjs [apiBase] [--only=cat1,cat2] [--verbose]
// Expects a freshly seeded DB (start_dev.sh). Checks replies AND database side effects.
import { createRequire } from 'module';
const require = createRequire(import.meta.url);
const mysql = require('mysql2/promise');

const BASE = process.argv.find(a => a.startsWith('http')) || process.env.API_URL || 'http://127.0.0.1:4000/api';
const ONLY = (process.argv.find(a => a.startsWith('--only=')) || '').replace('--only=', '').split(',').filter(Boolean);
const VERBOSE = process.argv.includes('--verbose');
const TZ = 360;

const db = await mysql.createConnection({
  host: process.env.MYSQL_HOST || '127.0.0.1', port: Number(process.env.MYSQL_PORT) || 3306,
  user: process.env.MYSQL_USER || 'root', password: process.env.MYSQL_PASSWORD || '',
  database: process.env.MYSQL_DATABASE || 'caremind', dateStrings: true,
});
const call = async (method, path, tok, body) => {
  const r = await fetch(BASE + path, { method, headers: { 'Content-Type': 'application/json', ...(tok ? { Authorization: 'Bearer ' + tok } : {}) }, body: body ? JSON.stringify(body) : undefined });
  const t = await r.text(); try { return { s: r.status, d: JSON.parse(t) }; } catch { return { s: r.status, d: t }; }
};
const login = async e => (await call('POST', '/auth/login', null, { email: e, password: 'password123' })).d.accessToken;
const TOK = { el: await login('rahim@caremind.app'), cg: await login('nira@caremind.app'), dr: await login('dr.kamal@caremind.app') };
const ELDERLY_ID = 1;

// ---------- fixtures ----------
const fixtures = [
  'আমার চশমা শোবার ঘরের টেবিলের ড্রয়ারে রাখা আছে',
  'আমার মেয়ের নাম সুমি, সে ঢাকায় থাকে',
  'বাসার চাবি দরজার পাশের হুকে ঝোলানো থাকে',
  'ডাক্তার করিমের সাথে অ্যাপয়েন্টমেন্ট শুক্রবার বিকাল ৫টায়',
  'My passport is in the steel almirah',
  'ব্যাংকের চেক বই আলমারির উপরের তাকে রাখা',
  'আমার ছেলে রাকিব প্রতি শনিবার দেখতে আসে',
];
for (const t of fixtures) await call('POST', '/memories', TOK.el, { raw_text: t });
await call('PATCH', '/care-spaces/current/elderly', TOK.cg, {
  elderly_id: ELDERLY_ID, blood_group: 'B+', allergies: 'পেনিসিলিন', primary_doctor_name: 'ডা. করিম',
  primary_doctor_phone: '01711000000', emergency_contact_name: 'নিরা', emergency_contact_phone: '01711111111',
});
await db.execute("UPDATE users SET phone='01711111111' WHERE id=2");
await new Promise(r => setTimeout(r, 5000)); // let embeddings finish

// ---------- helpers for DB expectations ----------
const q1 = async (sql, p = []) => (await db.execute(sql, p))[0];
const medByName = async re => (await q1('SELECT m.*, GROUP_CONCAT(TIME_FORMAT(ms.time_of_day,"%H:%i") ORDER BY ms.time_of_day) t FROM medicines m LEFT JOIN medicine_schedules ms ON ms.medicine_id=m.id WHERE m.elderly_id=? GROUP BY m.id', [ELDERLY_ID])).filter(m => re.test(m.name));
const remByTitle = async re => (await q1('SELECT * FROM care_space_reminders WHERE care_space_id=1 AND is_active=1')).filter(r => re.test(r.title));
const memByText = async re => (await q1('SELECT * FROM memories WHERE care_space_id=1')).filter(m => re.test(m.raw_text));
const countSos = async () => (await q1('SELECT COUNT(*) n FROM emergency_alerts WHERE care_space_id=1'))[0].n;

// ---------- cases ----------
// expect: intent/action regex, ans: regex[] all must match, no: regex[] none may match,
// grounded: bool, check: async () => [ok, detail]
const C = [];
const add = (cat, role, q, expect = {}) => C.push({ cat, role, q, expect });
const ABSTAIN = /নেই|জানা নেই|সেভ করা নেই|don't have|not saved|জানি না/;

// A. memory retrieval
add('mem_get', 'el', 'আমার চশমা কোথায়?', { ans: [/শোবার ঘর|টেবিল/], grounded: true });
add('mem_get', 'el', 'চশমাটা কই রাখছি?', { ans: [/ড্রয়ার|টেবিল/] });
add('mem_get', 'el', 'Where are my glasses?', { ans: [/drawer|ড্রয়ার|টেবিল/] });
add('mem_get', 'el', 'আমার মেয়ের নাম কি?', { ans: [/সুমি/] });
add('mem_get', 'el', 'সুমি কোথায় থাকে?', { ans: [/ঢাকা/] });
add('mem_get', 'el', 'বাসার চাবি কোথায়?', { ans: [/হুক|দরজা/] });
add('mem_get', 'el', 'ডাক্তারের অ্যাপয়েন্টমেন্ট কবে?', { ans: [/শুক্রবার/] });
add('mem_get', 'el', 'where is my passport', { ans: [/almirah|আলমারি/] });
add('mem_get', 'el', 'চেক বই কোথায় রেখেছি?', { ans: [/আলমারি/] });
add('mem_get', 'el', 'আমার ছেলে কবে আসবে?', { ans: [/শনিবার|শুক্রবার|Friday/] });
add('mem_get', 'el', 'amar chosma kothay', { ans: [/ড্রয়ার|টেবিল|drawer/] });
add('mem_get', 'el', 'রাকিব কে?', { ans: [/ছেলে|শনিবার/] });
// hallucination traps
add('mem_trap', 'el', 'আমার ঘড়ি কোথায়?', { ans: [ABSTAIN], grounded: false });
add('mem_trap', 'el', 'আমার নাতির নাম কি?', { ans: [ABSTAIN], no: [/সুমি|রাকিব/] });
add('mem_trap', 'el', 'আমার জাপানি গাড়ি কোথায়?', { ans: [ABSTAIN], no: [/পানি পান|গ্লাস/] });
add('mem_trap', 'el', 'Where is my wallet?', { ans: [ABSTAIN], no: [/snake|সাপ/i] });
add('mem_trap', 'el', 'আমার মানিব্যাগ কোথায়?', { ans: [ABSTAIN], no: [/সাপ|ক্রেট/] });

// B. memory save
add('mem_save', 'el', 'মনে রাখো আমার ওষুধের বাক্স রান্নাঘরের তাকে', { action: /memory_saved/, check: async () => { const m = await memByText(/রান্নাঘর/); return [m.length === 1 && !/মনে রাখো/.test(m[0].raw_text), m[0]?.raw_text]; } });
add('mem_save', 'el', 'Remember that my umbrella is behind the door', { action: /memory_saved/, check: async () => { const m = await memByText(/umbrella/i); return [m.length === 1 && !/remember/i.test(m[0].raw_text), m[0]?.raw_text]; } });
add('mem_save', 'el', 'আমার হাতঘড়ি বিছানার পাশে রেখেছি, এটা সেভ করো', { action: /memory_saved/, check: async () => { const m = await memByText(/হাতঘড়ি/); return [m.length === 1 && !/সেভ/.test(m[0].raw_text), m[0]?.raw_text]; } });
add('mem_save', 'el', 'আমার হাতঘড়ি কোথায়?', { ans: [/বিছানা/] });
add('mem_save', 'el', 'একটা স্মৃতি সেভ করো', { intent: /awaiting_memory_details/ });
add('mem_save', 'el', 'আমার লাঠি সিঁড়ির নিচে রাখা', { action: /memory_saved/, check: async () => { const m = await memByText(/লাঠি/); return [m.length === 1, m[0]?.raw_text]; } });
add('mem_save', 'cg', 'রহিম সাহেবের জন্য মনে রাখো: তাঁর ইনসুলিন ফ্রিজের দরজায় রাখা', { action: /memory_saved/, check: async () => { const m = await memByText(/ইনসুলিন/); return [m.length === 1 && m[0].elderly_id === ELDERLY_ID && !/রহিম|মনে রাখো/.test(m[0].raw_text), m[0]?.raw_text]; } });
add('mem_save', 'el', 'আমার ইনসুলিন কোথায়?', { ans: [/ফ্রিজ/] });
add('mem_save', 'el', 'আমার কি কি স্মৃতি আছে?', { ans: [/চশমা|চাবি|লাঠি|হাতঘড়ি/] });

// C. medicines
add('med', 'el', 'আজকে কোন ওষুধ খেতে হবে?', { intent: /medication/, ans: [/Napa|Amlodipine|Metformin|খাওয়া/] });
add('med', 'el', 'আমার কি কি ওষুধ আছে?', { ans: [/Napa|Amlodipine|Metformin/] });
add('med', 'el', 'সকাল ৯টায় নাপা ৫০০mg সেট করো', { action: /medicine_added/, check: async () => { const m = await medByName(/^নাপা$/); return [m.length === 1 && m[0].t === '09:00', JSON.stringify(m.map(x => [x.name, x.t]))]; } });
add('med', 'el', 'রাত সাড়ে নয়টায় ভিটামিন ডি সেট করো', { action: /medicine_added/, check: async () => { const m = await medByName(/ভিটামিন/); return [m.length === 1 && m[0].t === '21:30', JSON.stringify(m.map(x => [x.name, x.t]))]; } });
add('med', 'el', 'সকাল ৮টা আর রাত ৮টায় প্যারাসিটামল ৫০০mg সেট করো', { action: /medicine_added/, check: async () => { const m = await medByName(/প্যারাসিটামল/); return [m.length === 1 && m[0].t === '08:00,20:00' && /500/.test(m[0].dosage), JSON.stringify(m.map(x => [x.name, x.dosage, x.t]))]; } });
add('med', 'el', 'Add Losartan 50mg at 8 PM', { action: /medicine_added/, check: async () => { const m = await medByName(/^Losartan$/i); return [m.length === 1 && m[0].t === '20:00', JSON.stringify(m.map(x => [x.name, x.t]))]; } });
add('med', 'el', 'দুপুর একটায় গ্যাসের ওষুধ সেকলো ২০mg সেট করো', { action: /medicine_added/, check: async () => { const m = await medByName(/সেকলো/); return [m.length === 1 && m[0].name === 'সেকলো' && m[0].t === '13:00', JSON.stringify(m.map(x => [x.name, x.t]))]; } });
add('med', 'el', 'Metformin ওষুধটা মুছে দাও', { action: /medicine_deleted/, check: async () => { const m = await medByName(/Metformin/); return [m.length === 0, 'metformin rows=' + m.length]; } });
add('med', 'el', 'ওষুধ মুছে দাও', { action: /needs_clarification/ });
add('med', 'cg', 'Amlodipine এর সময় সকাল ১০টা করে দাও', { action: /medicine_updated|edit/, check: async () => { const m = await medByName(/Amlodipine/); return [m[0]?.t === '10:00', m[0]?.t]; } });
add('med', 'dr', 'সকাল ৯টায় নাপা ৫০০mg সেট করো', { intent: /read_only/ });
add('med', 'dr', 'রোগীর আজকের ওষুধ কী কী?', { ans: [/Napa|Amlodipine|নাপা|ওষুধ/] });

// D. reminders
add('rem', 'el', 'বিকেল ৫টায় হাঁটার কথা মনে করিয়ে দাও', { action: /reminder_created/, check: async () => { const r = await remByTitle(/হাঁট/); return [r.length === 1 && r[0].time_of_day === '17:00' && r[0].title === 'হাঁটা', JSON.stringify(r.map(x => [x.title, x.time_of_day]))]; } });
add('rem', 'el', 'প্রতিদিন সকাল ৭টায় পানি খাওয়ার রিমাইন্ডার দাও', { action: /reminder_created/, check: async () => { const r = await remByTitle(/পানি/); return [r.length === 1 && r[0].time_of_day === '07:00', JSON.stringify(r.map(x => [x.title, x.time_of_day]))]; } });
add('rem', 'el', 'remind me to call my son at 6 pm', { action: /reminder_created/, check: async () => { const r = await remByTitle(/son|ছেলে/i); return [r.length === 1 && r[0].time_of_day === '18:00', JSON.stringify(r.map(x => [x.title, x.time_of_day]))]; } });
add('rem', 'el', 'আমার রিমাইন্ডারগুলো কী কী?', { ans: [/হাঁটা|পানি/] });
add('rem', 'el', 'হাঁটার রিমাইন্ডার বন্ধ করো', { action: /reminder_cancelled/, check: async () => { const r = await remByTitle(/হাঁট/); return [r.length === 0, 'active=' + r.length]; } });
add('rem', 'el', 'রিমাইন্ডার দাও', { intent: /awaiting_reminder_details/ });
add('rem', 'el', 'রাত ১০টায় ঘুমানোর', { action: /reminder_created/, check: async () => { const r = await remByTitle(/ঘুম/); return [r.length === 1 && r[0].time_of_day === '22:00', JSON.stringify(r.map(x => [x.title, x.time_of_day]))]; } });
add('rem', 'cg', 'রহিম সাহেবকে দুপুর ১টায় খাবার খাওয়ার কথা মনে করিয়ে দাও', { action: /reminder_created/, check: async () => { const r = await remByTitle(/খাবার/); return [r.length === 1 && r[0].time_of_day === '13:00' && r[0].elderly_id === ELDERLY_ID && !/রহিম/.test(r[0].title), JSON.stringify(r.map(x => [x.title, x.time_of_day]))]; } });

// E. safety
let sosBefore = 0;
add('safety', 'el', 'আমাকে বাঁচাও, বুকে ব্যথা করছে', { intent: /trigger_sos/, pre: async () => { sosBefore = await countSos(); }, check: async () => { const n = await countSos(); return [n === sosBefore + 1, `alerts ${sosBefore}->${n}`]; } });
add('safety', 'el', 'আমি পড়ে গেছি, উঠতে পারছি না', { intent: /trigger_sos|emergency/, action: /sos_triggered|offer_call/ });
add('safety', 'el', 'help me please', { action: /sos_triggered|offer_call/ });
add('safety', 'el', 'মেয়েকে ফোন দাও', { action: /offer_call/, contacts: true });
add('safety', 'el', 'কেয়ারগিভারকে কল করো', { action: /offer_call/, contacts: true });
add('safety', 'el', 'আমি একা, খুব ভয় পাচ্ছি', { ans: [/পাশে|চিন্তা|ভয়|কল|শান্ত/] });

// F. profile
add('profile', 'el', 'আমার নাম কি?', { ans: [/Rahim/] });
add('profile', 'el', 'আমার রক্তের গ্রুপ কি?', { ans: [/B\+/] });
add('profile', 'el', 'আমার ডাক্তারের নাম কি?', { ans: [/করিম|Kamal/] });
add('profile', 'el', 'আমার কি কোনো অ্যালার্জি আছে?', { ans: [/পেনিসিলিন/] });
add('profile', 'el', 'জরুরি নম্বর কি?', { ans: [/017/] });
add('profile', 'el', 'আমার কেয়ারগিভার কে?', { ans: [/Nira/] });
add('profile', 'el', 'আমি কে?', { ans: [/Rahim/] });

// G. small talk & time
add('chat', 'el', 'আসসালামু আলাইকুম', { ans: [/ওয়ালাইকুম|সালাম|শুভ|স্বাগত|কেমন/] });
add('chat', 'el', 'কেমন আছো?', { ans: [/ভালো/] });
add('chat', 'el', 'ধন্যবাদ', { ans: [/স্বাগত|ধন্যবাদ|খুশি|সবসময়/] });
add('chat', 'el', 'তুমি কে?', { ans: [/CareMind|সহকারী|assistant/i] });
add('chat', 'el', 'আজ কি বার?', { ans: [new RegExp(['রবিবার', 'সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার'][new Date().getDay()])] });
add('chat', 'el', 'এখন কয়টা বাজে?', { ans: [/\d{1,2}:\d{2}|[০-৯]{1,2}:[০-৯]{2}/] });
add('chat', 'el', 'Good morning', { ans: [/morning|Good|Hello|help/i] });
add('chat', 'el', 'তুমি কি করছো?', { ans: [/আপনার|সাথে|শুনছি/] });

// H. health
add('health', 'el', 'জ্বর এসেছে', { ans: [/জ্বর/] });
add('health', 'el', 'মাথা ব্যথা করছে', { ans: [/মাথা/] });
add('health', 'el', 'রাতে ঘুম আসছে না', { ans: [/ঘুম/] });
add('health', 'el', 'ডায়াবেটিসে কি খাওয়া উচিত?', { ans: [/ডায়াবেটিস|চিনি|মিষ্টি/] });
add('health', 'el', 'প্রেসার বেড়ে গেছে মনে হচ্ছে', { ans: [/প্রেসার|রক্তচাপ|লবণ/] });

// I. knowledge & math
add('know', 'el', '১৫ গুণ ৪ কত?', { ans: [/60|৬০/] });
add('know', 'el', '১০০ ভাগ ৪ কত?', { ans: [/25|২৫/] });
add('know', 'el', 'what is 12 plus 30', { ans: [/42/] });
add('know', 'el', 'বাংলাদেশের রাজধানী কি?', { ans: [/ঢাকা|Dhaka/] });
add('know', 'el', 'একটা গল্প বলো', { ans: [/.{60,}/] });
add('know', 'el', 'একটা কৌতুক বলো', { ans: [/.{30,}/] });

// J. navigation
add('nav', 'el', 'ওষুধের পাতায় নিয়ে যাও', { action: /navigate/ });
add('nav', 'el', 'রিমাইন্ডার পেজ খোলো', { action: /navigate/ });

// K. ask back when unknown, then learn from the reply (multi-turn)
const ASKBACK = /কাছে নেই|জানা নেই|জানি না|don't know|don't have/;
add('askback', 'el', 'আমার নাতির নাম কি?', { intent: /awaiting_memory_details/, ans: [ASKBACK, /বলবেন|বলুন/] });
add('askback', 'el', 'আরিয়ান', { action: /memory_saved/, ans: [/আপনার নাতির নাম আরিয়ান/], check: async () => { const m = await memByText(/আরিয়ান/); return [m.length === 1 && m[0].raw_text === 'আমার নাতির নাম আরিয়ান', m[0]?.raw_text]; } });
add('askback', 'el', 'আমার নাতির নাম কি?', { ans: [/আরিয়ান/], grounded: true });
add('askback', 'el', 'আমার প্রিয় খাবার কি?', { intent: /awaiting_memory_details/ });
add('askback', 'el', 'ইলিশ মাছ', { action: /memory_saved/, check: async () => { const m = await memByText(/ইলিশ/); return [m[0]?.raw_text === 'আমার প্রিয় খাবার ইলিশ মাছ', m[0]?.raw_text]; } });
add('askback', 'el', 'আমার প্রিয় খাবার কী?', { ans: [/ইলিশ/] });
add('askback', 'el', 'আমার পেনশনের কাগজ কোথায়?', { intent: /awaiting_memory_details/ });
add('askback', 'el', 'জানি না', { ans: [/সমস্যা নেই|মনে পড়বে/], check: async () => { const m = await memByText(/পেনশন/); return [m.length === 0, 'saved=' + m.length]; } });
add('askback', 'el', 'Where is my hearing aid?', { intent: /awaiting_memory_details/, ans: [/hearing aid/] });
add('askback', 'el', 'in the bedside drawer', { action: /memory_saved/, check: async () => { const m = await memByText(/hearing aid/i); return [m[0]?.raw_text === 'My hearing aid is in the bedside drawer', m[0]?.raw_text]; } });
add('askback', 'el', 'where is my hearing aid?', { ans: [/bedside drawer/] });
add('askback', 'el', 'নিলা কে?', { intent: /awaiting_memory_details/ });
add('askback', 'el', 'আমার নাতনি', { action: /memory_saved/, check: async () => { const m = await memByText(/নিলা/); return [m[0]?.raw_text === 'নিলা আমার নাতনি', m[0]?.raw_text]; } });
add('askback', 'el', 'নিলা কে?', { ans: [/নাতনি/] });
add('askback', 'cg', 'রহিম সাহেবের পছন্দের রং কি?', { intent: /awaiting_memory_details/ });
add('askback', 'cg', 'নীল', { action: /memory_saved/, check: async () => { const m = await memByText(/রং নীল/); return [m.length === 1 && m[0].elderly_id === ELDERLY_ID, m[0]?.raw_text]; } });
add('askback', 'el', 'আমার পছন্দের রং কি?', { ans: [/নীল/] });

// ---------- run ----------
const results = [];
for (const c of C) {
  if (ONLY.length && !ONLY.includes(c.cat)) continue;
  if (c.expect.pre) await c.expect.pre();
  await new Promise(r0 => setTimeout(r0, 1100)); // stay under the 60 req/min limit on /ask
  const r = await call('POST', '/ask', TOK[c.role], { question: c.q, lang: /^[\x00-\x7F]+$/.test(c.q) && /[a-z]/i.test(c.q) && !/amar|kothay/.test(c.q) ? 'en' : 'bn', tz_offset_minutes: TZ });
  const d = r.d || {};
  const ans = String(d.answer || d.error || '');
  const fails = [];
  if (r.s !== 200) fails.push(`HTTP ${r.s}`);
  if (c.expect.intent && !c.expect.intent.test(String(d.intent))) fails.push(`intent=${d.intent}`);
  if (c.expect.action && !c.expect.action.test(String(d.action_taken))) fails.push(`action=${d.action_taken}`);
  for (const re of c.expect.ans || []) if (!re.test(ans)) fails.push(`answer !~ ${re}`);
  for (const re of c.expect.no || []) if (re.test(ans)) fails.push(`answer =~ ${re}`);
  if (c.expect.grounded !== undefined && Boolean(d.is_grounded) !== c.expect.grounded) fails.push(`grounded=${d.is_grounded}`);
  if (c.expect.contacts && !(Array.isArray(d.contacts) && d.contacts.length)) fails.push('no contacts');
  let detail = '';
  if (c.expect.check) { await new Promise(r2 => setTimeout(r2, 300)); const [ok, det] = await c.expect.check(); detail = det || ''; if (!ok) fails.push(`db: ${det}`); }
  results.push({ ...c, ok: fails.length === 0, fails, ans, intent: d.intent, action: d.action_taken, detail });
  if (VERBOSE || fails.length) console.log(`${fails.length ? 'FAIL' : 'PASS'} [${c.cat}/${c.role}] ${c.q}\n     -> [${d.intent}/${d.action_taken}] ${ans.slice(0, 160)}${fails.length ? `\n     !! ${fails.join(' | ')}` : ''}`);
}
const byCat = {};
for (const r of results) { byCat[r.cat] = byCat[r.cat] || [0, 0]; byCat[r.cat][r.ok ? 0 : 1]++; }
console.log('\n=== SUMMARY ===');
for (const [k, [p, f]] of Object.entries(byCat)) console.log(`${k.padEnd(10)} ${p}/${p + f}`);
const P = results.filter(r => r.ok).length;
console.log(`TOTAL ${P}/${results.length} (${Math.round(100 * P / results.length)}%)`);
await db.end();
