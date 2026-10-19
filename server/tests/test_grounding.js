const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');

const API_URL = `http://127.0.0.1:${config.port}/api`;

test('Grounded Q&A Tests: Zero Hallucination and Honest Abstention', async (t) => {
  let assertions = 0;

  // 1. Login as Rahim
  const loginRes = await fetch(`${API_URL}/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'rahim@caremind.app', password: 'password123' })
  });
  assert.strictEqual(loginRes.status, 200, 'Login must succeed');
  const loginData = await loginRes.json();
  const token = loginData.accessToken;
  assertions++;

  // 2. Ask for an ungrounded non-existent item -> Must abstain
  const abstainRes = await fetch(`${API_URL}/ask`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`
    },
    body: JSON.stringify({ question: 'আমার জাপানি গাড়ি কোথায়?' })
  });

  assert.strictEqual(abstainRes.status, 200);
  const abstainData = await abstainRes.json();
  assert.strictEqual(abstainData.success, true);
  assert.strictEqual(abstainData.is_grounded, false, 'Non-existent item must not be grounded');
  assert.ok(
    abstainData.answer.includes('এই তথ্য আমার কাছে নেই'),
    'Must honestly abstain when information is not in memory bank'
  );
  assertions += 4;

  // 3. Ask for a seeded grounded item (glasses) -> Must find drawer
  const foundRes = await fetch(`${API_URL}/ask`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`
    },
    body: JSON.stringify({ question: 'আমার চশমা কোথায়?' })
  });

  assert.strictEqual(foundRes.status, 200);
  const foundData = await foundRes.json();
  assert.strictEqual(foundData.success, true);
  assert.strictEqual(foundData.is_grounded, true, 'Known memory must be grounded');
  assert.ok(
    foundData.answer.includes('ড্রয়ার') || foundData.answer.includes('চশমা'),
    'Answer must reference drawer or spectacles from grounded memory'
  );
  assertions += 4;

  console.log(`Grounding tests passed. Assertions: ${assertions}. Abstention and grounded responses verified.`);
});
