require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const config = require('./config');

const app = express();
app.disable('x-powered-by');
// Render (and most hosts) put the app behind one reverse proxy; without this every
// client shares the proxy's IP and per-IP rate limits lock everyone out together.
app.set('trust proxy', 1);

// Lightweight security headers (Helmet-equivalent without extra dependency bloat)
app.use((req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-site');
  next();
});

// Lightweight in-memory rate limiter for auth & AI endpoints
function createRateLimiter(windowMs, maxRequests, message) {
  const hits = new Map();
  setInterval(() => {
    const now = Date.now();
    for (const [k, v] of hits.entries()) {
      if (v.resetAt <= now) hits.delete(k);
    }
  }, windowMs).unref();
  return (req, res, next) => {
    const key = req.ip || req.socket?.remoteAddress || 'unknown';
    const now = Date.now();
    const rec = hits.get(key);
    if (!rec || rec.resetAt <= now) {
      hits.set(key, { count: 1, resetAt: now + windowMs });
      return next();
    }
    rec.count += 1;
    if (rec.count > maxRequests) {
      return res.status(429).json({ error: message });
    }
    return next();
  };
}

app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '1mb' }));
app.use(morgan('dev'));
app.use('/api/auth/register', createRateLimiter(15 * 60 * 1000, 25, 'Too many registration attempts. Try again later.'));
app.use('/api/auth/login', createRateLimiter(15 * 60 * 1000, 60, 'Too many login attempts. Try again later.'));
app.use(['/api/auth/forgot-password', '/api/auth/reset-password'], createRateLimiter(15 * 60 * 1000, 20, 'Too many password reset attempts. Try again later.'));
app.use('/api/care-spaces/join', createRateLimiter(15 * 60 * 1000, 30, 'Too many join attempts. Try again later.'));
app.use('/api/ask', createRateLimiter(60 * 1000, 60, 'Too many AI requests. Please slow down.'));

const { runMigrations } = require('./migrations');
const { startBackgroundScheduler } = require('./scheduler');

const authRoutes = require('./routes/auth');
const meRoutes = require('./routes/me');
const careSpacesRoutes = require('./routes/careSpaces');
const memoriesRoutes = require('./routes/memories');
const { router: medicinesRoutes } = require('./routes/medicines');
const alertsRoutes = require('./routes/alerts');
const moodsRoutes = require('./routes/moods');
const calmRoutes = require('./routes/calm');
const activitiesRoutes = require('./routes/activities');
const askRoutes = require('./routes/ask');
const summariesRoutes = require('./routes/summaries');
const doctorRoutes = require('./routes/doctor');
const adminRoutes = require('./routes/admin');
const reportsRoutes = require('./routes/reports');
const aiClient = require('./aiClient');
const { isFirebaseInitialized } = require('./firebase');

app.use('/api/auth', authRoutes);
app.use('/api', meRoutes);
app.use('/api/care-spaces', careSpacesRoutes);
app.use('/api/memories', memoriesRoutes);
app.use('/api/medicines', medicinesRoutes);
app.use('/api/alerts', alertsRoutes);
app.use('/api/moods', moodsRoutes);
app.use('/api/calm', calmRoutes);
app.use('/api/activities', activitiesRoutes);
app.use('/api/ask', askRoutes);
app.use('/api/summaries', summariesRoutes);
app.use('/api', summariesRoutes);
app.use('/api/doctor', doctorRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/reports', reportsRoutes);

app.get('/', (req, res) => {
  res.send(`<!DOCTYPE html>
<html>
<head>
    <title>CareMind API Server</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: #0b1920; color: #f8fafc; padding: 40px; }
        .card { max-width: 650px; margin: 40px auto; background: #16262e; border-radius: 16px; padding: 32px; border: 1px solid #233b47; box-shadow: 0 10px 25px rgba(0,0,0,0.3); }
        .status { display: inline-block; padding: 6px 14px; border-radius: 9999px; font-size: 14px; font-weight: 600; background: #064e3b; color: #34d399; margin-bottom: 20px; }
        h1 { margin: 0 0 12px 0; font-size: 26px; color: #2dd4bf; }
        p { color: #94a3b8; line-height: 1.6; }
        .endpoints { background: #0b1920; border-radius: 8px; padding: 16px; margin-top: 20px; font-family: monospace; font-size: 13px; color: #99f6e4; }
        .endpoints div { margin: 8px 0; }
        a { color: #2dd4bf; text-decoration: none; }
    </style>
</head>
<body>
    <div class="card">
        <span class="status">&#9679; API Server Active</span>
        <h1>CareMind Node.js API Server</h1>
        <p>Main backend server running on port <strong>${config.port}</strong> for authentication, memory records, medicine adherence, and role-based access control.</p>
        <div class="endpoints">
            <div><strong>Health Check:</strong> <a href="/health">/health</a></div>
            <div><strong>Clinical Adherence PDF:</strong> /api/reports/adherence.pdf (Bearer token)</div>
            <div><strong>Doctor Clinical Overview:</strong> /api/doctor/overview</div>
            <div><strong>Admin Management:</strong> /api/admin/users, /api/admin/logs</div>
            <div><strong>Python AI Engine:</strong> <a href="http://127.0.0.1:5050/">http://127.0.0.1:5050/</a></div>
        </div>
    </div>
</body>
</html>`);
});

app.get(['/health', '/api/health'], async (req, res) => {
  const aiHealth = await aiClient.health();
  res.json({
    ok: true,
    firebase: isFirebaseInitialized(),
    ai: aiHealth.ok ? (aiHealth.model_loaded ? "ready" : "starting") : "offline"
  });
});

// Open the port only after schema migrations finish, so the first requests after a
// deploy never see a half-migrated database (e.g. a missing join_code column).
// A migration failure is logged but does not keep the API down.
runMigrations()
  .catch(err => console.error('[Startup Migration Error]:', err.message))
  .finally(() => {
    app.listen(config.port, () => {
      console.log(`Server is running on port ${config.port}`);
      startBackgroundScheduler();
    });
  });
