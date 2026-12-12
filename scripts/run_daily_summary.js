const http = require('http');

if (!process.env.CRON_SECRET) {
  console.error('[Daily Summary Cron] Set CRON_SECRET (same value as the API server) before running.');
  process.exit(1);
}

const options = {
  hostname: '127.0.0.1',
  port: 4000,
  path: '/api/cron/daily-summary',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'x-cron-secret': process.env.CRON_SECRET
  }
};

const req = http.request(options, (res) => {
  let body = '';
  res.on('data', chunk => body += chunk);
  res.on('end', () => {
    console.log(`[Daily Summary Cron] Status: ${res.statusCode}`);
    console.log(`[Daily Summary Cron] Response:`, body);
  });
});

req.on('error', (err) => {
  console.error(`[Daily Summary Cron Error]:`, err.message);
});

req.end();
