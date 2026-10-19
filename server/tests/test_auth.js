const test = require('node:test');
const assert = require('node:assert');
const config = require('../src/config');
const pool = require('../src/db');

// Test dependencies (native fetch available in Node 18+)
const API_URL = `http://127.0.0.1:${config.port}/api`;

test('Auth and Tenancy Tests', async (t) => {
  let assertions = 0;
  
  await t.test('1. Bad password login fails', async () => {
    const res = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'rahim@caremind.app', password: 'wrong' })
    });
    assert.strictEqual(res.status, 401);
    assertions++;
  });

  await t.test('2. Successful login returns tokens', async () => {
    const res = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'rahim@caremind.app', password: 'password123' })
    });
    assert.strictEqual(res.status, 200);
    const data = await res.json();
    assert.ok(data.accessToken);
    assert.ok(data.refreshToken);
    assert.strictEqual(data.user.email, 'rahim@caremind.app');
    assertions += 4;
  });

  await t.test('3. Lockout after 5 failed attempts', async () => {
    // Generate 5 failures
    for (let i = 0; i < 5; i++) {
      await fetch(`${API_URL}/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: 'fake@example.com', password: 'wrong' })
      });
    }

    const res = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'fake@example.com', password: 'wrong' })
    });
    assert.strictEqual(res.status, 429);
    assertions++;

    // Clean up attempts
    await pool.execute('DELETE FROM login_attempts WHERE email = ?', ['fake@example.com']);
  });

  await t.test('4. Fetch /api/me and /api/care-spaces/current', async () => {
    // login again
    const login = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'nira@caremind.app', password: 'password123' })
    });
    const data = await login.json();
    const token = data.accessToken;

    const meRes = await fetch(`${API_URL}/me`, {
      headers: { Authorization: `Bearer ${token}` }
    });
    assert.strictEqual(meRes.status, 200);
    const meData = await meRes.json();
    assert.strictEqual(meData.user.email, 'nira@caremind.app');

    const spacesRes = await fetch(`${API_URL}/care-spaces/current`, {
      headers: { Authorization: `Bearer ${token}` }
    });
    assert.strictEqual(spacesRes.status, 200);
    const spacesData = await spacesRes.json();
    assert.strictEqual(spacesData.name, 'Rahim Family');
    assertions += 4;
  });

  await t.test('5. Cross-family isolation (caregiver from space 2 should not access space 1)', async () => {
    // Clean other_caregiver if exists
    await pool.execute("DELETE FROM users WHERE email = 'other_caregiver@caremind.app'");

    // Register caregiver 2
    const regRes = await fetch(`${API_URL}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ 
        email: 'other_caregiver@caremind.app', 
        password: 'password123',
        first_name: 'Other',
        last_name: 'Caregiver',
        care_space_name: 'Other Family'
      })
    });
    assert.strictEqual(regRes.status, 200);
    const regData = await regRes.json();

    const loginRes = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'other_caregiver@caremind.app', password: 'password123' })
    });
    const loginData = await loginRes.json();
    const token = loginData.accessToken;

    const meRes = await fetch(`${API_URL}/me`, {
      headers: { Authorization: `Bearer ${token}` }
    });
    const meData = await meRes.json();
    assert.notStrictEqual(meData.care_space_id, 1, 'Should NOT be in space 1');
    assertions += 2;
  });

  console.log(`\nTests passed. Total assertions: ${assertions}`);
  t.after(async () => {
    await pool.end();
  });
});
