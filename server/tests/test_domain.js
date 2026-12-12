const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');

const API_URL = `http://127.0.0.1:${config.port}/api`;

test('Domain API Tests', async (t) => {
  let elderlyToken;
  let caregiverToken;
  let assertions = 0;

  // Setup tokens
  const elRes = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'rahim@caremind.app', password: 'password123' })
  });
  const elData = await elRes.json();
  elderlyToken = elData.accessToken;

  const cgRes = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'nira@caremind.app', password: 'password123' })
  });
  const cgData = await cgRes.json();
  caregiverToken = cgData.accessToken;

  await t.test('1. Create and read Memory (utf8mb4 roundtrip)', async () => {
    const raw_text = 'মেয়ে চশমা ড্রয়ারে রেখেছে';
    const postRes = await fetch(`${API_URL}/memories`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${elderlyToken}` },
      body: JSON.stringify({ raw_text })
    });
    assert.strictEqual(postRes.status, 200);
    const postData = await postRes.json();
    assert.ok(postData.id);

    const getRes = await fetch(`${API_URL}/memories/${postData.id}`, {
      headers: { Authorization: `Bearer ${elderlyToken}` }
    });
    const getData = await getRes.json();
    assert.strictEqual(getData.raw_text, raw_text, 'Bangla text should roundtrip exactly');
    assertions += 3;
  });

  await t.test('2. Confirm Medicine Dose', async () => {
    // Ensure at least one log for today is Pending for test idempotency
    const [existing] = await pool.execute("SELECT id FROM medicine_logs WHERE care_space_id = 1 AND DATE(scheduled_for) = CURDATE()");
    if (existing.length === 0) {
      await pool.execute(`
        INSERT INTO medicine_logs (care_space_id, schedule_id, scheduled_for, status) VALUES
        (1, 1, CONCAT(CURDATE(), ' 08:00:00'), 'Taken'),
        (1, 2, CONCAT(CURDATE(), ' 09:00:00'), 'Pending'),
        (1, 3, CONCAT(CURDATE(), ' 20:00:00'), 'Pending')
      `);
    }
    // Make one dose due right now so the run does not depend on the time of day: "now" is
    // always inside today's local bounds (a later time can fall into tomorrow near
    // midnight) and is not overdue (doses 45+ minutes late are escalated to Missed).
    const [todayRows] = await pool.execute(`
      SELECT ml.id FROM medicine_logs ml
      JOIN medicine_schedules ms ON ms.id = ml.schedule_id
      JOIN medicines m ON m.id = ms.medicine_id
      WHERE ml.care_space_id = 1 AND m.elderly_id = 1 ORDER BY ml.id DESC LIMIT 1`);
    if (todayRows.length > 0) {
      await pool.execute(
        "UPDATE medicine_logs SET status = 'Pending', scheduled_for = UTC_TIMESTAMP() WHERE id = ?",
        [todayRows[0].id]
      );
    }

    // Get today's medicines
    const listRes = await fetch(`${API_URL}/medicines/today`, {
      headers: { Authorization: `Bearer ${elderlyToken}` }
    });
    const listData = await listRes.json();
    assert.ok(listData.length > 0);
    const pendingLog = listData.find(l => l.status === 'Pending');
    assert.ok(pendingLog, 'Should have a pending log from seed');

    const confirmRes = await fetch(`${API_URL}/medicines/logs/${pendingLog.id}/confirm`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${elderlyToken}` },
      body: JSON.stringify({ status: 'Taken' })
    });
    assert.strictEqual(confirmRes.status, 200);
    
    // Verify
    const verifyRes = await fetch(`${API_URL}/medicines/today`, {
      headers: { Authorization: `Bearer ${elderlyToken}` }
    });
    const verifyData = await verifyRes.json();
    const updatedLog = verifyData.find(l => l.id === pendingLog.id);
    assert.strictEqual(updatedLog.status, 'Taken');
    assertions += 4;
  });

  await t.test('3. SOS creates Alert and adds Recipients', async () => {
    const postRes = await fetch(`${API_URL}/alerts/sos`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${elderlyToken}` }
    });
    assert.strictEqual(postRes.status, 200);
    const data = await postRes.json();
    assert.ok(data.id);

    // Verify recipients added via DB
    const [recipients] = await pool.execute('SELECT * FROM alert_recipients WHERE alert_id = ?', [data.id]);
    assert.ok(recipients.length > 0, 'Should have recipients');
    assertions += 3;
  });

  await t.test('4. Elderly can add only their own medicine', async () => {
    // Elderly users manage their own medicines (feature added in 58951d7); the server
    // always attributes the medicine to the caller, whatever elderly_id is sent.
    const postRes = await fetch(`${API_URL}/medicines`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${elderlyToken}` },
      body: JSON.stringify({ name: 'Vitamins', elderly_id: 999 })
    });
    assert.strictEqual(postRes.status, 200);
    const data = await postRes.json();
    const [rows] = await pool.execute('SELECT elderly_id FROM medicines WHERE id = ?', [data.id]);
    assert.strictEqual(rows[0].elderly_id, 1, 'Medicine must belong to the calling elderly user');
    await pool.execute('DELETE FROM medicines WHERE id = ?', [data.id]);
    assertions += 2;
  });

  console.log(`\nTests passed. Total assertions: ${assertions}`);
  t.after(async () => {
    await pool.end();
  });
});
