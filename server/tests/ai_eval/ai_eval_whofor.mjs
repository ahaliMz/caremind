// One caregiver, two elderly: every change through the AI must say who it is for.
const API = process.env.API_URL || 'http://127.0.0.1:4000/api';
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
let pass = 0, fail = 0;
function check(name, ok, detail = '') {
  if (ok) { pass++; console.log('PASS', name); } else { fail++; console.log('FAIL', name, detail); }
}
async function call(method, path, token, body) {
  const res = await fetch(API + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json; try { json = JSON.parse(text); } catch { json = { raw: text }; }
  return { status: res.status, json };
}
async function ask(token, question, extra = {}) {
  await sleep(1100);
  const r = await call('POST', '/ask', token, { question, lang: 'bn', tz_offset_minutes: 360, ...extra });
  return r.json;
}

const cg = (await call('POST', '/auth/login', null, { email: 'nira@caremind.app', password: 'password123' })).json;
const cgToken = cg.accessToken;
const me = (await call('GET', '/me', cgToken)).json;
const code = me.family_code;
console.log('family code', code);

// Second elderly person joins the same care space.
const stamp = Date.now() % 100000;
const reg = await call('POST', '/auth/register', null, {
  email: `karima${stamp}@example.com`, password: 'password123', first_name: 'Karima', last_name: 'Begum',
  role: 'Elderly', family_code: code,
});
check('second elderly registered', reg.status < 300, JSON.stringify(reg.json));
const elderly = (await call('GET', '/care-spaces/current/elderly-list', cgToken)).json;
const list = Array.isArray(elderly) ? elderly : (elderly.elderly || elderly.members || []);
console.log('elderly in space:', list.map(e => `${e.id}:${e.first_name}`).join(', '));
const rahim = list.find(e => /rahim/i.test(e.first_name || ''));
const karima = list.find(e => /karima/i.test(e.first_name || ''));
check('two elderly listed', rahim && karima, JSON.stringify(elderly).slice(0, 300));

// 1. No name -> asks who, even though the app sends the selected elderly.
let r = await ask(cgToken, 'Add Metformin 500mg at 9 AM', { elderly_id: rahim.id });
check('asks who (medicine)', r.intent === 'awaiting_target_elderly' && (r.suggested_replies || []).length === 2, JSON.stringify(r));
console.log('   ->', r.answer);
r = await ask(cgToken, 'Karima Begum');
check('medicine saved for Karima after pick', r.intent === 'add_medicine' && /Karima/.test(r.answer), JSON.stringify(r));
console.log('   ->', r.answer);
const kmeds = (await call('GET', `/medicines?elderly_id=${karima.id}`, cgToken)).json;
console.log('   karima medicines:', JSON.stringify(kmeds).slice(0, 200));

// 2. Name in the sentence -> no question.
r = await ask(cgToken, 'Remind Rahim to walk at 5 PM');
check('named reminder saved without asking', r.intent === 'create_reminder' && /Rahim/.test(r.answer), JSON.stringify(r));
console.log('   ->', r.answer);

// 3. Memory with no name -> ask; unknown reply -> ask again; ordinal pick -> saved.
r = await ask(cgToken, 'মনে রাখো চাবি আলমারির উপরে রাখা আছে');
check('asks who (memory)', r.intent === 'awaiting_target_elderly', JSON.stringify(r));
r = await ask(cgToken, 'আব্বা');
check('re-asks on unknown name', r.intent === 'awaiting_target_elderly' && /বুঝতে পারিনি/.test(r.answer), JSON.stringify(r));
console.log('   ->', r.answer);
r = await ask(cgToken, '১');
check('ordinal pick saves memory for the first person', r.intent === 'save_memory', JSON.stringify(r));
console.log('   ->', r.answer);

// 4. Missing slot after the pick keeps the same person (no second "who").
r = await ask(cgToken, 'Add a medicine');
check('asks who (bare medicine)', r.intent === 'awaiting_target_elderly', JSON.stringify(r));
r = await ask(cgToken, 'Karima');
check('then asks medicine details', r.intent === 'awaiting_medicine_details', JSON.stringify(r));
console.log('   ->', r.answer);
r = await ask(cgToken, 'Napa 500mg at 8 PM');
check('details saved for Karima without asking again', r.intent === 'add_medicine' && /Karima/.test(r.answer), JSON.stringify(r));
console.log('   ->', r.answer);

// 5. Cancel at the who question.
r = await ask(cgToken, 'Remind me to call the doctor at 6 PM');
check('asks who (reminder)', r.intent === 'awaiting_target_elderly', JSON.stringify(r));
r = await ask(cgToken, 'বাদ দাও');
check('cancel works', r.intent === 'cancelled', JSON.stringify(r));

// 6. Questions are not blocked.
r = await ask(cgToken, 'আজকের ওষুধের অবস্থা কী?');
check('question answered without asking who', r.intent !== 'awaiting_target_elderly', JSON.stringify(r));

// 7. Elderly user is never asked.
const el = (await call('POST', '/auth/login', null, { email: 'rahim@caremind.app', password: 'password123' })).json;
r = await ask(el.accessToken, 'Remind me to drink water at 9 pm');
check('elderly reminder saved directly', r.intent === 'create_reminder' && /drink water/.test(r.answer) && !/drink water at/.test(r.answer), JSON.stringify(r));
console.log('   ->', r.answer);

// 8. English memory recall has no Bengali suffix glued on.
r = await ask(el.accessToken, 'Remember that my wallet is in the kitchen drawer');
r = await ask(el.accessToken, 'where is my wallet');
check('english memory recall clean', /kitchen drawer/.test(r.answer) && !/[A-Za-z][ঀ-৿]/.test(r.answer), r.answer);
console.log('   ->', r.answer);

// History shows what the caregiver actually typed.
const hist = (await call('GET', '/ask/history?limit=20', cgToken)).json;
const qs = (hist.history || hist.messages || hist || []).map?.(h => h.question_text || h.question) || [];
check('history shows the reply "Karima" as typed', JSON.stringify(hist).includes('"Karima"') || qs.includes('Karima'), JSON.stringify(hist).slice(0, 300));

console.log(`\n${pass} passed, ${fail} failed`);
