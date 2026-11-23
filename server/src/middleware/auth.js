const jwt = require('jsonwebtoken');
const config = require('../config');
const pool = require('../db');

const auth = async (req, res, next) => {
  try {
    let token = null;
    const authHeader = req.headers.authorization;
    if (authHeader && authHeader.startsWith('Bearer ')) {
      token = authHeader.split(' ')[1];
    } else if (req.query && req.query.token) {
      token = req.query.token;
    }

    if (!token) {
      return res.status(401).json({ error: 'Missing or invalid token' });
    }

    const decoded = jwt.verify(token, config.jwtSecret);
    
    // Check if user exists and get their care_space_id
    const [users] = await pool.execute('SELECT * FROM users WHERE id = ?', [decoded.id]);
    if (users.length === 0) {
      return res.status(401).json({ error: 'User not found' });
    }

    const user = users[0];
    if (user.is_active === 0 || user.is_active === false) {
      return res.status(403).json({ error: 'User account is disabled' });
    }
    let careSpaceId = null;

    if (user.role !== 'Admin') {
      const [memberships] = await pool.execute('SELECT care_space_id FROM care_space_members WHERE user_id = ?', [user.id]);
      if (memberships.length > 0) {
        careSpaceId = memberships[0].care_space_id;
      }
    }

    req.user = {
      id: user.id,
      role: user.role,
      care_space_id: careSpaceId
    };

    next();
  } catch (err) {
    return res.status(401).json({ error: 'Invalid token' });
  }
};

module.exports = auth;
