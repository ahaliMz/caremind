const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');

const API_URL = `http://127.0.0.1:${config.port}/api`;
const PHOTO = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

async function login(email) {
  const res = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password: 'password123' }),
  });
  return (await res.json()).accessToken;
}

async function ask(token, question, extra = {}) {
  await new Promise(r => setTimeout(r, 1100)); // /ask rate limit
  const res = await fetch(`${API_URL}/ask`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
    body: JSON.stringify({ question, lang: 'bn', tz_offset_minutes: 360, ...extra }),
  });
  return res.json();
}

test('Reminiscence chat', async (t) => {
  let assertions = 0;
  const elderly = await login('rahim@caremind.app');
  const caregiver = await login('nira@caremind.app');
  const [[rahim]] = await pool.execute(
    "SELECT u.id, m.care_space_id FROM users u JOIN care_space_members m ON m.user_id = u.id WHERE u.email = 'rahim@caremind.app'"
  );
  const [familyIns] = await pool.execute(
    "INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, image_data, extraction_status) VALUES (?, ?, ?, ?, 'Family', ?, 'completed')",
    [rahim.care_space_id, rahim.id, rahim.id, 'ঈদে সবাই মিলে গ্রামের বাড়িতে গিয়েছিলাম', PHOTO]
  );
  const [eventIns] = await pool.execute(
    "INSERT INTO memories (care_space_id, created_by, elderly_id, raw_text, category, extraction_status) VALUES (?, ?, ?, ?, 'Personal Event', 'completed')",
    [rahim.care_space_id, rahim.id, rahim.id, 'আমার বিয়ে হয়েছিল ১৯৭৫ সালে']
  );
  const countMemories = async () => (await pool.execute('SELECT COUNT(*) n FROM memories WHERE care_space_id = ?', [rahim.care_space_id]))[0][0].n;

  await t.test('1. Starts with a photo memory first and asks an open question', async () => {
    const r = await ask(elderly, 'পুরনো দিনের গল্প করি');
    assert.strictEqual(r.intent, 'reminisce'); assertions++;
    assert.strictEqual(r.matched_memory_id, familyIns.insertId, 'the photo memory comes first'); assertions++;
    assert.ok(r.matched_image_data); assertions++;
    assert.ok(r.answer.includes('ঈদে সবাই মিলে'), 'quotes the person\'s own memory'); assertions++;
    assert.ok(r.suggested_replies.includes('আর একটা স্মৃতি')); assertions++;
  });

  await t.test('2. Two replies, then the offer to save; "yes" saves their words', async () => {
    const before = await countMemories();
    const r1 = await ask(elderly, 'হ্যাঁ মনে আছে, খুব আনন্দ হয়েছিল, সবাই একসাথে খেয়েছিলাম');
    assert.strictEqual(r1.intent, 'reminisce'); assertions++;
    const r2 = await ask(elderly, 'আমার ছোট ভাই গান গেয়েছিল');
    assert.ok(r2.answer.includes('সেভ করে রাখব'), 'asks before saving'); assertions++;
    const r3 = await ask(elderly, 'হ্যাঁ, সেভ করো');
    assert.strictEqual(r3.action_taken, 'memory_saved'); assertions++;
    assert.strictEqual(await countMemories(), before + 1); assertions++;
    await new Promise(r => setTimeout(r, 1500)); // let the background analysis finish
    const [[saved]] = await pool.execute('SELECT raw_text, category FROM memories WHERE care_space_id = ? ORDER BY id DESC LIMIT 1', [rahim.care_space_id]);
    assert.ok(saved.raw_text.includes('খেয়েছিলাম। আমার ছোট ভাই গান গেয়েছিল।'), 'lines saved as sentences'); assertions++;
    assert.strictEqual(saved.category, 'Family', 'keeps the story category, never an object location'); assertions++;
  });

  await t.test('3. "Another memory" picks a different one; "থাক" ends warmly', async () => {
    const first = await ask(elderly, 'পুরনো দিনের গল্প করি');
    const next = await ask(elderly, 'আর একটা স্মৃতি');
    assert.strictEqual(next.intent, 'reminisce'); assertions++;
    assert.notStrictEqual(next.answer, first.answer, 'a different memory or question'); assertions++;
    const bye = await ask(elderly, 'থাক, পরে করব');
    assert.ok(bye.answer.includes('গল্প করে খুব ভালো লাগলো')); assertions++;
  });

  await t.test('4. A question or fear mid-story is answered normally', async () => {
    await ask(elderly, 'স্মৃতির গল্প শুনি');
    const q = await ask(elderly, 'আমার চশমা কোথায়?');
    assert.notStrictEqual(q.intent, 'reminisce', 'a real question is answered'); assertions++;
    await ask(elderly, 'স্মৃতির গল্প শুনি');
    const fear = await ask(elderly, 'আমার খুব ভয় লাগছে');
    assert.strictEqual(fear.intent, 'small_talk_comfort', 'comfort comes first'); assertions++;
  });

  await t.test('5. Story-telling and navigation are not reminiscence; caregivers get guidance', async () => {
    const story = await ask(elderly, 'একটা গল্প বলো');
    assert.notStrictEqual(story.intent, 'reminisce'); assertions++;
    const nav = await ask(elderly, 'স্মৃতি দেখাও');
    assert.notStrictEqual(nav.intent, 'reminisce'); assertions++;
    const cg = await ask(caregiver, 'পুরনো দিনের গল্প করি');
    assert.strictEqual(cg.intent, 'reminisce_info'); assertions++;
  });

  t.after(async () => {
    await pool.execute('DELETE FROM memories WHERE id IN (?, ?)', [familyIns.insertId, eventIns.insertId]);
    await pool.execute("DELETE FROM memories WHERE care_space_id = ? AND raw_text LIKE '%ছোট ভাই গান গেয়েছিল%'", [rahim.care_space_id]);
    await pool.execute('DELETE FROM mood_checkins WHERE elderly_id = ?', [rahim.id]);
    console.log(`Reminiscence tests passed. Total assertions: ${assertions}`);
    await pool.end();
  });
});
