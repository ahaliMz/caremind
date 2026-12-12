const pool = require('../db');
const { verify, isAccessPayload } = require('../utils/tokens');

const auth = async (req, res, next) => {
  let decoded;
  try {
    const authHeader = req.headers.authorization;
    if (authHeader && authHeader.startsWith('Bearer ')) {
      decoded = verify(authHeader.split(' ')[1]);
      if (!isAccessPayload(decoded)) {
        return res.status(401).json({ error: 'Invalid token type' });
      }
    } else if (req.query && req.query.token) {
      // Query-string tokens end up in logs and browser history, so only short-lived
      // download tokens bound to this exact path are accepted here.
      decoded = verify(String(req.query.token));
      const path = (req.originalUrl || '').split('?')[0];
      if (decoded.typ !== 'download' || decoded.path !== path) {
        return res.status(401).json({ error: 'Invalid download link' });
      }
    } else {
      return res.status(401).json({ error: 'Missing or invalid token' });
    }
  } catch (err) {
    return res.status(401).json({ error: 'Invalid token' });
  }

  try {
    const [users] = await pool.execute('SELECT id, role, is_active FROM users WHERE id = ?', [decoded.id]);
    if (users.length === 0) {
      return res.status(401).json({ error: 'User not found' });
    }

    const user = users[0];
    if (user.is_active === 0 || user.is_active === false) {
      return res.status(403).json({ error: 'User account is disabled' });
    }

    let careSpaceId = null;
    if (user.role !== 'Admin') {
      // Deterministic choice if a user somehow belongs to several spaces: the most recent one.
      const [memberships] = await pool.execute(
        'SELECT care_space_id FROM care_space_members WHERE user_id = ? ORDER BY id DESC LIMIT 1',
        [user.id]
      );
      if (memberships.length > 0) {
        careSpaceId = memberships[0].care_space_id;
      }
    }

    req.user = {
      id: user.id,
      role: user.role,
      care_space_id: careSpaceId,
    };

    next();
  } catch (err) {
    // A database hiccup is not an authentication failure; returning 401 here would
    // make the app log the patient out.
    console.error('[Auth Middleware Error]:', err.message);
    return res.status(503).json({ error: 'Service temporarily unavailable' });
  }
};

module.exports = auth;
