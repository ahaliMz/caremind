const mysql = require('../server/node_modules/mysql2/promise');
const fs = require('fs');
const path = require('path');

async function setupDB() {
  console.log('==============================================================================');
  console.log('               CareMind Complete Database Initializer                         ');
  console.log('==============================================================================\n');

  const host = process.env.MYSQL_HOST || '127.0.0.1';
  const port = parseInt(process.env.MYSQL_PORT, 10) || 3306;
  const user = process.env.MYSQL_USER || 'root';
  const password = process.env.MYSQL_PASSWORD || '';
  const database = process.env.MYSQL_DATABASE || 'caremind';
  const ssl = process.env.MYSQL_SSL === 'true' ? { rejectUnauthorized: false } : undefined;

  const connConfig = {
    host,
    port,
    user,
    password,
    multipleStatements: true
  };
  if (ssl) connConfig.ssl = ssl;

  const connection = await mysql.createConnection(connConfig);

  try {
    const isLocal = host === '127.0.0.1' || host === 'localhost';
    if (isLocal) {
      console.log(`[1/6] Recreating \`${database}\` database with utf8mb4 encoding...`);
      await connection.query(`DROP DATABASE IF EXISTS \`${database}\``);
      await connection.query(`CREATE DATABASE \`${database}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`);
    } else {
      console.log(`[1/6] Preparing cloud database \`${database}\` with utf8mb4 encoding...`);
      await connection.query(`CREATE DATABASE IF NOT EXISTS \`${database}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`);
    }
    await connection.query(`USE \`${database}\``);

    const dbDir = path.join(__dirname, '../db');

    console.log('[2/6] Loading core schema (schema_core.sql)...');
    const schemaCore = fs.readFileSync(path.join(dbDir, 'schema_core.sql'), 'utf8');
    await connection.query(schemaCore);

    const fileAiQa = fs.existsSync(path.join(dbDir, 'schema_ai_qa.sql')) 
      ? 'schema_ai_qa.sql' : 'schema_phase8.sql';
    if (fs.existsSync(path.join(dbDir, fileAiQa))) {
      console.log(`[3/6] Loading AI Q&A schema (${fileAiQa})...`);
      const schemaAi = fs.readFileSync(path.join(dbDir, fileAiQa), 'utf8');
      await connection.query(schemaAi);
    }

    const fileConfusion = fs.existsSync(path.join(dbDir, 'schema_confusion_summary.sql')) 
      ? 'schema_confusion_summary.sql' : 'schema_phase9.sql';
    if (fs.existsSync(path.join(dbDir, fileConfusion))) {
      console.log(`[4/6] Loading confusion & summary schema (${fileConfusion})...`);
      const schemaConf = fs.readFileSync(path.join(dbDir, fileConfusion), 'utf8');
      await connection.query(schemaConf);
    }

    const fileDoctor = fs.existsSync(path.join(dbDir, 'schema_doctor_admin.sql')) 
      ? 'schema_doctor_admin.sql' : 'schema_phase10.sql';
    if (fs.existsSync(path.join(dbDir, fileDoctor))) {
      console.log(`[5/6] Loading doctor & admin schema (${fileDoctor})...`);
      const schemaDoc = fs.readFileSync(path.join(dbDir, fileDoctor), 'utf8');
      await connection.query(schemaDoc);
    }

    const fileSeed = fs.existsSync(path.join(dbDir, 'seed_demo_data.sql'))
      ? 'seed_demo_data.sql' : 'seed_core.sql';
    console.log(`[6/6] Seeding initial data (${fileSeed})...`);
    const seedData = fs.readFileSync(path.join(dbDir, fileSeed), 'utf8');
    await connection.query(seedData);

    console.log('\n>>> Database initialized successfully with all tables and demo seed! <<<\n');
  } catch (err) {
    console.error('Database setup failed:', err.message);
  } finally {
    await connection.end();
  }
}

if (require.main === module) {
  setupDB();
}

module.exports = setupDB;
