const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');

const API_URL = `http://127.0.0.1:${config.port}/api`;

test('Phase 9 Tests: Confusion Detection and Daily Summary', async (t) => {
  let assertions = 0;

  // 1. Logins
  const rahimLogin = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'rahim@caremind.app', password: 'password123' })
  }).then(r => r.json());
  const rahimToken = rahimLogin.accessToken;
  assert.ok(rahimToken, 'Rahim token must be returned');
  assertions++;

  const niraLogin = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'nira@caremind.app', password: 'password123' })
  }).then(r => r.json());
  const niraToken = niraLogin.accessToken;
  assert.ok(niraToken, 'Nira token must be returned');
  assertions++;

  // Clean test slate for Care Space 1
  await pool.execute('DELETE FROM confusion_events WHERE care_space_id = 1');
  await pool.execute('DELETE FROM ai_questions WHERE care_space_id = 1');
  await pool.execute('DELETE FROM daily_summaries WHERE care_space_id = 1');

  await t.test('1. Confusion Detection: 2 questions do not trigger, 3rd question triggers alert', async () => {
    try {
      await pool.execute('DELETE FROM confusion_events WHERE care_space_id = 1');
      await pool.execute("DELETE FROM ai_questions WHERE care_space_id = 1 AND question_text LIKE '%মানিব্যাগ%'");

      // 1st question
      const q1 = await fetch(`${API_URL}/ask`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${rahimToken}` },
        body: JSON.stringify({ question: 'আমার মানিব্যাগ কোথায়?' })
      }).then(r => r.json());
      assert.strictEqual(q1.success, true);
      assert.strictEqual(q1.confusion.detected, false, '1st query must not trigger confusion');
      assertions += 2;

      // Check DB
      const [events1] = await pool.execute('SELECT * FROM confusion_events WHERE care_space_id = 1');
      assert.strictEqual(events1.length, 0, 'No confusion event after 1 question');
      assertions++;

      // 2nd question (paraphrase)
      const q2 = await fetch(`${API_URL}/ask`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${rahimToken}` },
        body: JSON.stringify({ question: 'মানিব্যাগটা কোথায় রেখেছি?' })
      }).then(r => r.json());
      assert.strictEqual(q2.success, true);
      assert.strictEqual(q2.confusion.detected, false, '2nd query must not trigger confusion');
      assertions += 2;

      const [events2] = await pool.execute('SELECT * FROM confusion_events WHERE care_space_id = 1');
      assert.strictEqual(events2.length, 0, 'No confusion event after 2 questions');
      assertions++;

      // 3rd question (paraphrase on same topic: wallet)
      const q3 = await fetch(`${API_URL}/ask`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${rahimToken}` },
        body: JSON.stringify({ question: 'আমার মানিব্যাগ মনে নেই কোথায়' })
      }).then(r => r.json());
      assert.strictEqual(q3.success, true);
      // The answer is returned before the background confusion analysis finishes;
      // detection itself is verified through confusion_events below.
      assert.ok(q3.confusion, 'Response must include a confusion field');
      assertions += 3;

      // Confusion analysis runs in the background after the answer is sent, so poll briefly.
      let events3 = [];
      for (let i = 0; i < 20 && events3.length === 0; i++) {
        await new Promise(r => setTimeout(r, 500));
        [events3] = await pool.execute('SELECT * FROM confusion_events WHERE care_space_id = 1');
      }
      assert.strictEqual(events3.length, 1, 'Exactly one confusion event must be created');
      assert.ok(events3[0].topic_name.includes('মানিব্যাগ'), 'Topic name must reference wallet');
      assert.strictEqual(events3[0].status, 'Active');
      assert.ok(events3[0].question_count >= 3, 'Event must record at least 3 related questions');
      assertions += 3;

      // Caregiver sees the Confusion alert in GET /api/alerts
      const alertsRes = await fetch(`${API_URL}/alerts`, {
        headers: { Authorization: `Bearer ${niraToken}` }
      }).then(r => r.json());
      const confusionAlert = alertsRes.find(a => a.alert_type === 'Confusion');
      assert.ok(confusionAlert, 'Caregiver must see confusion alert');
      assert.strictEqual(confusionAlert.status, 'Active');
      assertions += 2;

      // Caregiver acknowledges the confusion event
      const ackRes = await fetch(`${API_URL}/alerts/confusion/${confusionAlert.id}/ack`, {
        method: 'POST',
        headers: { Authorization: `Bearer ${niraToken}` }
      }).then(r => r.json());
      assert.strictEqual(ackRes.success, true);

      const [ackCheck] = await pool.execute('SELECT status FROM confusion_events WHERE id = ?', [confusionAlert.id]);
      assert.strictEqual(ackCheck[0].status, 'Acknowledged');
      assertions += 2;
    } catch (err) {
      console.error('TEST 1 FAILED AT:', err);
      throw err;
    }
  });

  await t.test('2. Daily Summary: Generates grounded summary with late-medicine and confusion facts', async () => {
    // Ensure today's medicine log includes one 'Taken Late' dose for Rahim
    // ("now" is always inside the patient's local today; CURDATE() is the DB's UTC date,
    //  which is yesterday for Bangladesh between 00:00 and 06:00.)
    await pool.execute(`
      UPDATE medicine_logs 
      SET status = 'Taken Late', scheduled_for = UTC_TIMESTAMP(), action_time = UTC_TIMESTAMP()
      WHERE care_space_id = 1 LIMIT 1
    `);

    // Fetch daily summary
    const sumRes = await fetch(`${API_URL}/summaries/today`, {
      headers: { Authorization: `Bearer ${niraToken}` }
    }).then(r => r.json());

    assert.strictEqual(sumRes.success, true);
    assert.ok(sumRes.summary, 'Summary object must exist');
    const s = sumRes.summary;
    assert.ok(s.doses_late > 0, 'Must record late doses');
    assert.ok(s.confusion_count > 0, 'Must record confusion event count');
    assert.ok(s.summary_text.includes('দেরিতে'), 'Summary text must mention late medicine');
    assert.ok(s.summary_text.includes('মানিব্যাগ') || s.summary_text.includes('বিভ্রান্তি'), 'Summary text must mention confusion');
    assertions += 6;

    // Cron endpoint: closed without the configured secret, works with it.
    const deniedRes = await fetch(`${API_URL}/cron/daily-summary`, {
      method: 'POST',
      headers: { 'x-cron-secret': 'caremind_cron_secret' }
    });
    assert.ok([401, 503].includes(deniedRes.status), 'Cron must reject the old default secret');
    assertions += 1;

    if (process.env.CRON_SECRET) {
      const cronRes = await fetch(`${API_URL}/cron/daily-summary`, {
        method: 'POST',
        headers: { 'x-cron-secret': process.env.CRON_SECRET }
      }).then(r => r.json());
      assert.strictEqual(cronRes.success, true);
      assert.ok(cronRes.count >= 1, 'Cron must process at least one care space');
      assertions += 2;
    }
  });

  console.log(`Phase 9 tests passed successfully! Total assertions: ${assertions}`);
  t.after(async () => {
    await pool.end();
  });
});
