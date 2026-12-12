const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');
const { localDate, shiftDate } = require('../src/utils/mood');

const API_URL = `http://127.0.0.1:${config.port}/api`;
const TZ = 360;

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

test('Mood check-in API', async (t) => {
  let assertions = 0;
  const elderly = await login('rahim@caremind.app');
  const caregiver = await login('nira@caremind.app');
  const [[rahim]] = await pool.execute("SELECT id FROM users WHERE email = 'rahim@caremind.app'");
  await pool.execute('DELETE FROM mood_checkins WHERE elderly_id = ?', [rahim.id]);
  const today = localDate(TZ);

  await t.test('1. The elderly person checks in and gets a kind reply', async () => {
    const r = await call('POST', '/moods', elderly, { mood: 'good', tz_offset_minutes: TZ, lang: 'bn' });
    assert.strictEqual(r.status, 201); assertions++;
    assert.strictEqual(r.data.local_date, today); assertions++;
    assert.ok(r.data.reply.length > 10); assertions++;
    const t2 = await call('GET', `/moods/today?tz_offset_minutes=${TZ}`, elderly);
    assert.strictEqual(t2.data.checked_in, true); assertions++;
    assert.strictEqual(t2.data.mood, 'good'); assertions++;
  });

  await t.test('2. Only valid moods, and only from the elderly person', async () => {
    assert.strictEqual((await call('POST', '/moods', elderly, { mood: 'angry' })).status, 400); assertions++;
    assert.strictEqual((await call('POST', '/moods', elderly, { mood: 'good', note: 5 })).status, 400); assertions++;
    assert.strictEqual((await call('POST', '/moods', caregiver, { mood: 'good' })).status, 403); assertions++;
  });

  await t.test('3. Low mood on two of three days alerts the family once a day', async () => {
    await pool.execute(
      "INSERT INTO mood_checkins (care_space_id, elderly_id, mood, source, local_date) SELECT care_space_id, ?, 'low', 'checkin', ? FROM care_space_members WHERE user_id = ? LIMIT 1",
      [rahim.id, shiftDate(today, -1), rahim.id]
    );
    const [[before]] = await pool.execute('SELECT COUNT(*) AS n FROM notifications');
    const first = await call('POST', '/moods', elderly, { mood: 'low', tz_offset_minutes: TZ });
    assert.strictEqual(first.data.caregivers_alerted, true); assertions++;
    const [[after]] = await pool.execute('SELECT COUNT(*) AS n FROM notifications');
    assert.ok(after.n > before.n, 'caregivers get an in-app notification'); assertions++;
    const second = await call('POST', '/moods', elderly, { mood: 'low', tz_offset_minutes: TZ });
    assert.strictEqual(second.data.caregivers_alerted, false, 'no second alert the same day'); assertions++;
  });

  await t.test('4. The caregiver sees one entry per day, the latest mood of each day', async () => {
    const r = await call('GET', `/moods?days=7&tz_offset_minutes=${TZ}`, caregiver);
    assert.strictEqual(r.status, 200); assertions++;
    assert.strictEqual(r.data.days.length, 7); assertions++;
    assert.strictEqual(r.data.days[6].date, today); assertions++;
    assert.strictEqual(r.data.days[6].mood, 'low', 'good earlier today, low later: low counts'); assertions++;
    assert.strictEqual(r.data.days[5].mood, 'low'); assertions++;
    assert.strictEqual(r.data.low_streak, 2); assertions++;
    assert.deepStrictEqual(r.data.totals, { good: 0, okay: 0, low: 2 }); assertions++;
    assert.ok(r.data.elderly.name.includes('Rahim')); assertions++;
  });

  await t.test('5. A caregiver cannot read a person outside the care space', async () => {
    const r = await call('GET', '/moods?elderly_id=999999', caregiver);
    assert.strictEqual(r.status, 404); assertions++;
  });

  await t.test('6. Feelings said to the assistant are recorded, physical complaints are not', async () => {
    const count = async () => (await pool.execute("SELECT COUNT(*) AS n FROM mood_checkins WHERE elderly_id = ? AND source = 'chat'", [rahim.id]))[0][0].n;
    const start = await count();
    await call('POST', '/ask', elderly, { question: 'আমার খুব একা লাগছে', lang: 'bn', tz_offset_minutes: TZ });
    await new Promise(r => setTimeout(r, 600));
    assert.strictEqual(await count(), start + 1, 'loneliness recorded as low mood'); assertions++;
    await call('POST', '/ask', elderly, { question: 'আমার শরীর খারাপ', lang: 'bn', tz_offset_minutes: TZ });
    await new Promise(r => setTimeout(r, 600));
    assert.strictEqual(await count(), start + 1, 'a body complaint is not a mood'); assertions++;
    const today2 = await call('GET', `/moods/today?tz_offset_minutes=${TZ}`, elderly);
    assert.strictEqual(today2.data.mood, 'low', 'the daily card counts only its own check-ins'); assertions++;
  });

  t.after(async () => {
    await pool.execute('DELETE FROM mood_checkins WHERE elderly_id = ?', [rahim.id]);
    console.log(`Mood tests passed. Total assertions: ${assertions}`);
    await pool.end();
  });
});
