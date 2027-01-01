const test = require('node:test');
const assert = require('node:assert/strict');

const API_BASE = 'http://127.0.0.1:4000';

test('Phase 10 Tests: Admin Management', async (t) => {
  let adminToken = null;
  let totalAssertions = 0;

  // 1. Authenticate Admin
  await t.test('1. Authentication for Admin role', async () => {
    // Admin login
    const adminRes = await fetch(`${API_BASE}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'admin@caremind.app', password: 'password123' })
    });
    assert.strictEqual(adminRes.status, 200, 'Admin login must succeed');
    const adminData = await adminRes.json();
    adminToken = adminData.accessToken;
    assert.strictEqual(adminData.user.role, 'Admin', 'Role must be Admin');
    totalAssertions += 2;
  });

  // 3. Admin: Memories Default-Deny & Audited Impersonation
  await t.test('3. Admin Memory Access: Default Deny and Audited Impersonation', async () => {
    // Admin calls /api/memories without impersonation header -> MUST return 403
    const deniedRes = await fetch(`${API_BASE}/api/memories`, {
      headers: { 'Authorization': `Bearer ${adminToken}` }
    });
    assert.strictEqual(deniedRes.status, 403, 'Admin memory access without header must be 403 default-deny');
    totalAssertions += 1;

    // Admin calls with x-audit-impersonate-space: 1 -> allowed
    const impRes = await fetch(`${API_BASE}/api/memories`, {
      headers: {
        'Authorization': `Bearer ${adminToken}`,
        'x-audit-impersonate-space': '1'
      }
    });
    assert.strictEqual(impRes.status, 200, 'Audited impersonation access must return 200');
    const memories = await impRes.json();
    assert.ok(Array.isArray(memories), 'Should return memories array');
    totalAssertions += 2;
  });

  // 4. Admin: User Management, Disable/Enable User, and Audit Logging
  await t.test('4. Admin User Disable/Enable and Audit Logging', async () => {
    // Get user list
    const usersRes = await fetch(`${API_BASE}/api/admin/users`, {
      headers: { 'Authorization': `Bearer ${adminToken}` }
    });
    assert.strictEqual(usersRes.status, 200, 'Admin can list users');
    const users = await usersRes.json();
    assert.ok(users.length >= 4, 'Must have at least 4 seeded users');
    totalAssertions += 2;

    // Disable Rahim (user id 1)
    const disableRes = await fetch(`${API_BASE}/api/admin/users/1/disable`, {
      method: 'POST',
      headers: { 'Authorization': `Bearer ${adminToken}` }
    });
    assert.strictEqual(disableRes.status, 200, 'Admin disable user should succeed');
    totalAssertions += 1;

    // Verify Rahim login fails while disabled
    const failLoginRes = await fetch(`${API_BASE}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'rahim@caremind.app', password: 'password123' })
    });
    assert.strictEqual(failLoginRes.status, 403, 'Disabled user login must return 403 Forbidden');
    totalAssertions += 1;

    // Re-enable Rahim
    const enableRes = await fetch(`${API_BASE}/api/admin/users/1/enable`, {
      method: 'POST',
      headers: { 'Authorization': `Bearer ${adminToken}` }
    });
    assert.strictEqual(enableRes.status, 200, 'Admin enable user should succeed');
    totalAssertions += 1;

    // Verify Rahim can login again
    const okLoginRes = await fetch(`${API_BASE}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: 'rahim@caremind.app', password: 'password123' })
    });
    assert.strictEqual(okLoginRes.status, 200, 'Re-enabled user login must succeed');
    totalAssertions += 1;

    // Check audit_logs
    const logsRes = await fetch(`${API_BASE}/api/admin/logs`, {
      headers: { 'Authorization': `Bearer ${adminToken}` }
    });
    assert.strictEqual(logsRes.status, 200, 'Admin can fetch logs');
    const logsData = await logsRes.json();
    assert.ok(Array.isArray(logsData.audit_logs), 'Audit logs must be an array');
    assert.ok(logsData.audit_logs.length > 0, 'Audit logs must contain entries');
    const disableAction = logsData.audit_logs.find(l => l.action === 'disable_user');
    assert.ok(disableAction, 'Must contain disable_user action in audit_logs');
    totalAssertions += 4;
  });

  // 5. Admin: Prompt Templates CRUD (Bounded NLG)
  await t.test('5. Admin AI Prompt Templates Management', async () => {
    // Get templates
    const tmplRes = await fetch(`${API_BASE}/api/admin/prompt-templates`, {
      headers: { 'Authorization': `Bearer ${adminToken}` }
    });
    assert.strictEqual(tmplRes.status, 200, 'Admin can fetch prompt templates');
    const templates = await tmplRes.json();
    assert.ok(templates.length >= 4, 'Must have default seeded templates');
    totalAssertions += 2;

    const firstTmpl = templates[0];
    const updateRes = await fetch(`${API_BASE}/api/admin/prompt-templates/${firstTmpl.id}`, {
      method: 'PATCH',
      headers: {
        'Authorization': `Bearer ${adminToken}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        template_text: '{object} রাখা আছে {location}-এ। {person} রেখেছিলেন। (যাচাইকৃত)'
      })
    });
    assert.strictEqual(updateRes.status, 200, 'Template update should succeed');
    totalAssertions += 1;
  });

  console.log(`Phase 10 tests passed successfully! Total assertions: ${totalAssertions}`);
});
