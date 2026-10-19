const mysql = require('../server/node_modules/mysql2/promise');
const fs = require('fs');
const path = require('path');

const TIDB_CONFIG = {
  host: 'gateway01.ap-northeast-1.prod.aws.tidbcloud.com',
  port: 4000,
  user: 'kHywCaqY5s1gZS6.root',
  password: '9rjjEA7QhisfeOL8',
  ssl: {
    minVersion: 'TLSv1.2',
    rejectUnauthorized: true
  },
  multipleStatements: true
};

async function initTiDB() {
  console.log('==============================================================================');
  console.log('           Initializing CareMind Database on TiDB Cloud Serverless            ');
  console.log('==============================================================================\n');

  const connection = await mysql.createConnection(TIDB_CONFIG);

  try {
    console.log('[1/6] Creating `caremind` database on TiDB Cloud...');
    await connection.query('CREATE DATABASE IF NOT EXISTS caremind CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci');
    await connection.query('USE caremind');

    const dbDir = path.join(__dirname, '../db');

    console.log('[2/6] Loading core schema (schema_core.sql)...');
    const schemaCore = fs.readFileSync(path.join(dbDir, 'schema_core.sql'), 'utf8');
    await connection.query(schemaCore);

    console.log('[3/6] Loading AI Q&A schema (schema_ai_qa.sql)...');
    const schemaAi = fs.readFileSync(path.join(dbDir, 'schema_ai_qa.sql'), 'utf8');
    await connection.query(schemaAi);

    console.log('[4/6] Loading confusion & summary schema (schema_confusion_summary.sql)...');
    const schemaConf = fs.readFileSync(path.join(dbDir, 'schema_confusion_summary.sql'), 'utf8');
    await connection.query(schemaConf);

    console.log('[5/6] Loading doctor & admin schema (schema_doctor_admin.sql)...');
    const schemaDoc = fs.readFileSync(path.join(dbDir, 'schema_doctor_admin.sql'), 'utf8');
    await connection.query(schemaDoc);

    console.log('[6/6] Seeding initial data (seed_demo_data.sql)...');
    const seedData = fs.readFileSync(path.join(dbDir, 'seed_demo_data.sql'), 'utf8');
    await connection.query(seedData);

    console.log('\n>>> TiDB Cloud Database initialized successfully! <<<');

    // Verification
    const [tables] = await connection.query('SHOW TABLES');
    console.log('\nCreated Tables:');
    tables.forEach(t => console.log(' - ' + Object.values(t)[0]));

    const [users] = await connection.query('SELECT id, name, email, role FROM users');
    console.log('\nSeeded Users Count:', users.length);
    users.forEach(u => console.log(`   [${u.role}] ${u.name} <${u.email}>`));

  } catch (err) {
    console.error('Initialization error:', err);
  } finally {
    await connection.end();
  }
}

initTiDB();
