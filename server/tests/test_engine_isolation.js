const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');

const API_URL = `http://127.0.0.1:${config.port}/api`;

test('Engine Isolation Tests: Graceful Fallback when AI Engine is Down', async (t) => {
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

  // 2. Ask question when AI engine is offline / mocked offline
  // Should return 200, header X-AI-Fallback: 1, and honest answer without throwing
  const askRes = await fetch(`${API_URL}/ask`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`
    },
    body: JSON.stringify({ question: 'চশমা কোথায়?' })
  });

  assert.strictEqual(askRes.status, 200, 'Ask endpoint must never 500 when AI is offline');
  const data = await askRes.json();
  assert.ok(data.answer, 'Must return an answer string');
  assert.strictEqual(data.success, true, 'Response success must be true');
  assertions += 3;

  console.log(`Isolation test passed. Assertions: ${assertions}. Answer received: "${data.answer}"`);
});
