const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');

const API_URL = `http://127.0.0.1:${config.port}/api`;

async function login(email) {
  const res = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password: 'password123' }),
  });
  return (await res.json()).accessToken;
}

async function call(method, path, token, body) {
  const res = await fetch(`${API_URL}${path}`, {
    method,
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
    body: body ? JSON.stringify(body) : undefined,
  });
  let data = null;
  try { data = await res.json(); } catch (_) { /* empty body */ }
  return { status: res.status, data };
}

const ask = (token, question) => call('POST', '/ask', token, { question, lang: 'bn', tz_offset_minutes: 360 });

test('Calm space API and assistant overlap', async (t) => {
  let assertions = 0;
  const elderly = await login('rahim@caremind.app');
  const caregiver = await login('nira@caremind.app');

  await t.test('1. Orientation: the person and the family to call', async () => {
    const r = await call('GET', '/calm/orientation', elderly);
    assert.strictEqual(r.status, 200); assertions++;
    assert.ok(r.data.name.includes('Rahim')); assertions++;
    assert.ok(r.data.family.some(f => f.kind === 'family' && f.name.includes('Nira')), 'caregivers are listed'); assertions++;
    assert.strictEqual((await call('GET', '/calm/orientation', caregiver)).status, 403); assertions++;
  });

  await t.test('2. Breathing sessions are recorded and validated', async () => {
    const ok = await call('POST', '/calm/sessions', elderly, { kind: 'breathing', cycles: 5, seconds: 70, completed: true });
    assert.strictEqual(ok.status, 201); assertions++;
    const [[row]] = await pool.execute('SELECT kind, cycles, seconds, completed FROM calm_sessions WHERE id = ?', [ok.data.id]);
    assert.deepStrictEqual({ ...row }, { kind: 'breathing', cycles: 5, seconds: 70, completed: 1 }); assertions++;
    assert.strictEqual((await call('POST', '/calm/sessions', elderly, { kind: 'yoga', cycles: 1, seconds: 10 })).status, 400); assertions++;
    assert.strictEqual((await call('POST', '/calm/sessions', elderly, { kind: 'breathing', cycles: 99, seconds: 10 })).status, 400); assertions++;
    assert.strictEqual((await call('POST', '/calm/sessions', caregiver, { kind: 'breathing', cycles: 1, seconds: 10 })).status, 403); assertions++;
  });

  await t.test('3. "আমি কোথায়?" reassures and offers calm; a memory question is unchanged', async () => {
    const where = await ask(elderly, 'আমি কোথায়?');
    assert.strictEqual(where.data.intent, 'orientation'); assertions++;
    assert.strictEqual(where.data.suggested_action, 'calm'); assertions++;
    assert.ok(where.data.answer.includes('নিরাপদে')); assertions++;
    const memory = await ask(elderly, 'আমি কোথায় রেখেছি চশমা?');
    assert.notStrictEqual(memory.data.intent, 'orientation', 'a where-did-I-put question is not orientation'); assertions++;
    assert.ok(!memory.data.suggested_action); assertions++;
    const glasses = await ask(elderly, 'আমার চশমা কোথায়?');
    assert.ok(glasses.data.answer.includes('ড্রয়ারে'), 'memory answers still work'); assertions++;
  });

  await t.test('4. Fear keeps its comfort answer and call offer, and now offers calm', async () => {
    const r = await ask(elderly, 'আমার খুব ভয় লাগছে');
    assert.strictEqual(r.data.intent, 'small_talk_comfort'); assertions++;
    assert.strictEqual(r.data.suggested_action, 'calm'); assertions++;
    const time = await ask(elderly, 'আজ কী বার?');
    assert.strictEqual(time.data.intent, 'date_time_query'); assertions++;
    assert.ok(!time.data.suggested_action, 'a plain time question does not push the calm space'); assertions++;
  });

  t.after(async () => {
    await pool.execute("DELETE FROM calm_sessions WHERE elderly_id = (SELECT id FROM users WHERE email = 'rahim@caremind.app')");
    await pool.execute("DELETE FROM mood_checkins WHERE elderly_id = (SELECT id FROM users WHERE email = 'rahim@caremind.app')");
    console.log(`Calm tests passed. Total assertions: ${assertions}`);
    await pool.end();
  });
});
