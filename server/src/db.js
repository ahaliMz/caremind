const mysql = require('mysql2/promise');
const config = require('./config');

const poolConfig = {
  host: config.db.host,
  port: config.db.port,
  user: config.db.user,
  password: config.db.password,
  database: config.db.database,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
};

if (config.db.ssl) {
  poolConfig.ssl = config.db.ssl;
}

const pool = mysql.createPool(poolConfig);

module.exports = pool;
