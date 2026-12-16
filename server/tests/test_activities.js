const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');
const { closeStalePendingDoses } = require('../src/routes/medicines');

const API_URL = `http://127.0.0.1:${config.port}/api`;

async function call(method, path, token, body) {
  const res = await fetch(`${API_URL}${path}`, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, data: await res.json().catch(() => null) };
}
const login = async (email) => (await call('POST', '/auth/login', null, { email, password: 'password123' })).data.accessToken;

test('Activities and stale doses', async (t) => {
  let assertions = 0;
  const elderly = await login('rahim@caremind.app');
  const caregiver = await login('nira@caremind.app');
  const [[rahim]] = await pool.execute("SELECT id FROM users WHERE email = 'rahim@caremind.app'");
  await pool.execute('DELETE FROM brain_sessions WHERE elderly_id = ?', [rahim.id]);
  await pool.execute('DELETE FROM calm_sessions WHERE elderly_id = ?', [rahim.id]);
  await pool.execute('DELETE FROM ai_questions WHERE user_id = ?', [rahim.id]);

  await t.test('1. Brain exercises are recorded and validated', async () => {
    assert.strictEqual((await call('POST', '/activities/brain', elderly, { total: 5, correct: 4, seconds: 80 })).status, 201); assertions++;
    assert.strictEqual((await call('POST', '/activities/brain', elderly, { total: 5, correct: 6, seconds: 80 })).status, 400); assertions++;
    assert.strictEqual((await call('POST', '/activities/brain', elderly, { total: 0, correct: 0, seconds: 1 })).status, 400); assertions++;
    assert.strictEqual((await call('POST', '/activities/brain', caregiver, { total: 5, correct: 4, seconds: 80 })).status, 403); assertions++;
  });

  await t.test('2. The family sees days used, counted in local days', async () => {
    await call('POST', '/activities/brain', elderly, { total: 5, correct: 3, seconds: 60 });
    await call('POST', '/calm/sessions', elderly, { kind: 'breathing', cycles: 5, seconds: 70, completed: true });
    await call('POST', '/ask', elderly, { question: 'পুরনো দিনের গল্প করি', lang: 'bn', tz_offset_minutes: 360 });
    // Outside a 7-day window, inside a 30-day one.
    await pool.execute(
      `INSERT INTO brain_sessions (care_space_id, elderly_id, total, correct, seconds, created_at)
       SELECT care_space_id, elderly_id, 5, 5, 50, DATE_SUB(UTC_TIMESTAMP(), INTERVAL 10 DAY) FROM brain_sessions WHERE elderly_id = ? LIMIT 1`,
      [rahim.id]
    );
    const week = await call('GET', `/activities?elderly_id=${rahim.id}&days=7&tz_offset_minutes=360`, caregiver);
    assert.strictEqual(week.status, 200); assertions++;
    assert.deepStrictEqual(week.data.brain, { days: 1, sessions: 2, correct: 7, total: 10 }); assertions++;
    assert.deepStrictEqual(week.data.calm, { days: 1, sessions: 1 }); assertions++;
    assert.deepStrictEqual(week.data.stories, { days: 1 }); assertions++;
    const month = await call('GET', '/activities?days=30&tz_offset_minutes=360', caregiver);
    assert.strictEqual(month.data.brain.days, 2); assertions++;
    assert.strictEqual((await call('GET', '/activities?elderly_id=999999', caregiver)).status, 404, 'not a member of this space'); assertions++;
  });

  await t.test('3. A dose pending for more than a day is closed without an alert', async () => {
    const [[sched]] = await pool.execute(
      `SELECT ms.id, m.care_space_id FROM medicine_schedules ms JOIN medicines m ON ms.medicine_id = m.id WHERE m.elderly_id = ? LIMIT 1`, [rahim.id]);
    const add = async (hours) => (await pool.execute(
      `INSERT INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status)
       VALUES (?, ?, DATE_SUB(UTC_TIMESTAMP(), INTERVAL ? MINUTE), 'Pending')`, [sched.care_space_id, sched.id, hours * 60 + 7]))[0].insertId;
    const old = await add(50);
    const recent = await add(0);
    await closeStalePendingDoses();
    const status = async (id) => (await pool.execute('SELECT status, auto_closed FROM medicine_logs WHERE id = ?', [id]))[0][0];
    assert.deepStrictEqual({ ...(await status(old)) }, { status: 'Missed', auto_closed: 1 }); assertions++;
    assert.deepStrictEqual({ ...(await status(recent)) }, { status: 'Pending', auto_closed: 0 }); assertions++;
    const alerts = await call('GET', '/alerts', caregiver);
    assert.ok(!alerts.data.some(a => a.alert_type === 'MissedDose' && Number(a.id) === Number(old)), 'no old alert'); assertions++;
    await pool.execute('DELETE FROM medicine_logs WHERE id IN (?, ?)', [old, recent]);
  });

  t.after(async () => {
    await pool.execute('DELETE FROM brain_sessions WHERE elderly_id = ?', [rahim.id]);
    await pool.execute('DELETE FROM calm_sessions WHERE elderly_id = ?', [rahim.id]);
    await pool.execute('DELETE FROM ai_questions WHERE user_id = ?', [rahim.id]);
    console.log(`Activities tests passed. Total assertions: ${assertions}`);
    await pool.end();
  });
});
