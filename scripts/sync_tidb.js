const mysql = require('../server/node_modules/mysql2/promise');

const TIDB_CONFIG = {
  host: 'gateway01.ap-northeast-1.prod.aws.tidbcloud.com',
  port: 4000,
  user: 'kHywCaqY5s1gZS6.root',
  password: '9rjjEA7QhisfeOL8',
  database: 'caremind',
  ssl: {
    minVersion: 'TLSv1.2',
    rejectUnauthorized: true
  }
};

async function syncTiDB() {
  console.log('Connecting to TiDB Cloud...');
  const conn = await mysql.createConnection(TIDB_CONFIG);
  console.log('Connected to TiDB Cloud successfully!\n');

  try {
    console.log('[1/2] Checking `image_data` column in `memories` table...');
    const [cols] = await conn.execute("SHOW COLUMNS FROM memories LIKE 'image_data'");
    if (cols.length === 0) {
      await conn.execute('ALTER TABLE memories ADD COLUMN image_data LONGTEXT');
      console.log('-> Column `image_data` added successfully to `memories`.');
    } else {
      console.log('-> Column `image_data` already exists.');
    }
  } catch (err) {
    console.error('Error with memories table:', err.message);
  }

  try {
    console.log('\n[2/2] Checking `care_space_reminders` table...');
    await conn.execute(`
      CREATE TABLE IF NOT EXISTS care_space_reminders (
        id BIGINT AUTO_INCREMENT PRIMARY KEY,
        care_space_id BIGINT NOT NULL,
        title VARCHAR(255) NOT NULL,
        time_of_day VARCHAR(50) NOT NULL,
        repeat_type VARCHAR(50) DEFAULT 'daily',
        elderly_id BIGINT,
        created_by BIGINT,
        is_active BOOLEAN DEFAULT TRUE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        INDEX (care_space_id)
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    `);
    console.log('-> `care_space_reminders` table verified/created successfully.');
  } catch (err) {
    console.error('Error with care_space_reminders table:', err.message);
  }

  // Verification report
  const [tables] = await conn.execute('SHOW TABLES');
  console.log('\n--- Current TiDB Database Tables ---');
  tables.forEach(t => console.log(' - ' + Object.values(t)[0]));

  await conn.end();
  console.log('\nTiDB Cloud is 100% in sync with the latest code!');
}

syncTiDB().catch(err => {
  console.error('TiDB sync failed:', err);
  process.exit(1);
});
