const mysql = require('../server/node_modules/mysql2/promise');
const bcrypt = require('../server/node_modules/bcryptjs');
const assert = require('assert');

async function verify() {
  // Try default XAMPP credentials
  const connection = await mysql.createConnection({
    host: '127.0.0.1',
    user: 'root',
    password: '',
    database: 'caremind'
  });

  try {
    // 1. User count
    const [users] = await connection.execute('SELECT * FROM users');
    assert.strictEqual(users.length, 4, 'Should have exactly 4 users');
    
    // 2. bcrypt compare for rahim
    const rahim = users.find(u => u.email === 'rahim@caremind.app');
    assert.ok(rahim, 'Rahim not found');
    const isMatch = await bcrypt.compare('password123', rahim.password_hash);
    assert.ok(isMatch, 'Bcrypt compare failed for Rahim');

    // 3. Membership rows (should be 3, admin not included)
    const [members] = await connection.execute('SELECT * FROM care_space_members');
    assert.strictEqual(members.length, 3, 'Should have exactly 3 care space members');
    const adminMember = members.find(m => m.user_id === 4);
    assert.ok(!adminMember, 'Admin should not be a member of a care space');

    // 4. Memory count
    const [memories] = await connection.execute('SELECT * FROM memories');
    assert.strictEqual(memories.length, 5, 'Should have exactly 5 memories');

    // 5. No login_attempts FK
    const [fks] = await connection.execute(`
      SELECT CONSTRAINT_NAME
      FROM information_schema.KEY_COLUMN_USAGE
      WHERE TABLE_SCHEMA = 'caremind' 
        AND TABLE_NAME = 'login_attempts' 
        AND REFERENCED_TABLE_NAME IS NOT NULL
    `);
    assert.strictEqual(fks.length, 0, 'login_attempts should have NO foreign keys');
    
    console.log('✅ All verify script checks passed successfully!');
  } catch (error) {
    console.error('❌ Verification failed:', error.message);
    process.exit(1);
  } finally {
    await connection.end();
  }
}

verify();
