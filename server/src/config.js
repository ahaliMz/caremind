require('dotenv').config();

const jwtSecret = process.env.JWT_SECRET || 'supersecret_for_dev_only';
if (process.env.NODE_ENV === 'production' && jwtSecret === 'supersecret_for_dev_only') {
  console.warn('[SECURITY WARNING] JWT_SECRET is not set in production! Using insecure default fallback.');
}

module.exports = {
  port: parseInt(process.env.PORT, 10) || 4000,
  aiEngineUrl: process.env.AI_ENGINE_URL || 'http://127.0.0.1:5050',
  jwtSecret,
  db: {
    host: process.env.MYSQL_HOST || '127.0.0.1',
    port: parseInt(process.env.MYSQL_PORT, 10) || 3306,
    user: process.env.MYSQL_USER || 'root',
    password: process.env.MYSQL_PASSWORD || '',
    database: process.env.MYSQL_DATABASE || 'caremind',
    ssl: process.env.MYSQL_SSL === 'true' ? { rejectUnauthorized: false } : undefined,
  }
};
