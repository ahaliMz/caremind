const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../db');
const config = require('../config');
const auth = require('../middleware/auth');

const router = express.Router();

const LOCK_TIME_MINUTES = 15;
const MAX_ATTEMPTS = 5;

router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }

  try {
    // Check login_attempts
    const [attempts] = await pool.execute(
      `SELECT COUNT(*) as count FROM login_attempts 
       WHERE email = ? AND attempt_time > DATE_SUB(NOW(), INTERVAL ? MINUTE)`,
      [email, LOCK_TIME_MINUTES]
    );
    
    if (attempts[0].count >= MAX_ATTEMPTS) {
      return res.status(429).json({ error: 'Too many attempts. Account locked temporarily.' });
    }

    const [users] = await pool.execute('SELECT * FROM users WHERE email = ?', [email]);
    if (users.length === 0) {
      await pool.execute('INSERT INTO login_attempts (email, ip_address) VALUES (?, ?)', [email, req.ip || '']);
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = users[0];
    if (user.is_active === 0 || user.is_active === false) {
      return res.status(403).json({ error: 'Account has been disabled. Contact support.' });
    }

    const isMatch = await bcrypt.compare(password, user.password_hash);
    
    if (!isMatch) {
      await pool.execute('INSERT INTO login_attempts (email, ip_address) VALUES (?, ?)', [email, req.ip || '']);
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    // Success, clear attempts
    await pool.execute('DELETE FROM login_attempts WHERE email = ?', [email]);

    const accessToken = jwt.sign({ id: user.id }, config.jwtSecret, { expiresIn: '15m' });
    const refreshToken = jwt.sign({ id: user.id }, config.jwtSecret, { expiresIn: '7d' });

    // Store refresh token
    const tokenHash = await bcrypt.hash(refreshToken, 10);
    await pool.execute(
      'INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 7 DAY))',
      [user.id, tokenHash]
    );

    res.json({
      accessToken,
      refreshToken,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        first_name: user.first_name,
        last_name: user.last_name
      }
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.post('/register', async (req, res) => {
  const { 
    email, 
    password, 
    first_name, 
    last_name, 
    phone, 
    care_space_name, 
    role,
    age,
    medical_condition,
    emergency_contact,
    relationship,
    family_code
  } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }

  const validRoles = ['Elderly', 'Caregiver'];
  const assignedRole = validRoles.includes(role) ? role : 'Caregiver';
  const spaceName = (care_space_name && care_space_name.trim()) 
    ? care_space_name.trim() 
    : `${first_name ? first_name.trim() : 'Care'} Family`;

  const contactPhone = phone || emergency_contact || null;

  const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [email.trim().toLowerCase()]);
  if (existing.length > 0) {
    return res.status(400).json({ error: 'এই ইমেইল দিয়ে ইতিমধ্যে অ্যাকাউন্ট তৈরি করা আছে (Email already exists)' });
  }

  // Elderly account requires mandatory family connect code
  if (assignedRole === 'Elderly') {
    if (!family_code || !String(family_code).trim()) {
      return res.status(400).json({ 
        error: 'বয়োজ্যেষ্ঠ নিবন্ধনের জন্য ফ্যামিলি কানেক্ট কোড আবশ্যক (Family Connect Code is required for Elderly registration).' 
      });
    }
  }

  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    let spaceId = null;
    let spaceTitle = spaceName;

    // If family_code is provided, connect to that existing care space
    if (family_code && String(family_code).trim().length > 0) {
      const match = String(family_code).trim().toUpperCase().match(/^CARE-(\d+)$/);
      const parsedSpaceId = match ? parseInt(match[1], 10) : null;
      if (parsedSpaceId) {
        const [existingSpace] = await connection.execute(
          'SELECT id, name FROM care_spaces WHERE id = ?',
          [parsedSpaceId]
        );
        if (existingSpace.length > 0) {
          spaceId = existingSpace[0].id;
          spaceTitle = existingSpace[0].name;
        } else {
          await connection.rollback();
          return res.status(404).json({ 
            error: 'প্রদত্ত ফ্যামিলি কোডের কোনো কেয়ার স্পেস পাওয়া যায়নি। অনুগ্রহ করে সঠিক কোড দিন (Invalid family code).' 
          });
        }
      } else {
        await connection.rollback();
        return res.status(400).json({ 
          error: 'ফ্যামিলি কোডের ফরম্যাট সঠিক নয় (যেমন: CARE-1) (Invalid family code format).' 
        });
      }
    }

    const hash = await bcrypt.hash(password, 10);
    const [userRes] = await connection.execute(
      'INSERT INTO users (email, password_hash, role, first_name, last_name, phone, is_active) VALUES (?, ?, ?, ?, ?, ?, 1)',
      [
        email.trim().toLowerCase(), 
        hash, 
        assignedRole, 
        first_name ? first_name.trim() : '', 
        last_name ? last_name.trim() : '',
        contactPhone
      ]
    );
    const userId = userRes.insertId;

    if (!spaceId) {
      const [spaceRes] = await connection.execute(
        'INSERT INTO care_spaces (name) VALUES (?)',
        [spaceTitle]
      );
      spaceId = spaceRes.insertId;
    }

    await connection.execute(
      'INSERT INTO care_space_members (care_space_id, user_id) VALUES (?, ?)',
      [spaceId, userId]
    );

    // If registering as Elderly, create an elderly_profile
    if (assignedRole === 'Elderly') {
      let dob = null;
      if (age && !isNaN(parseInt(age, 10))) {
        const birthYear = new Date().getFullYear() - parseInt(age, 10);
        dob = `${birthYear}-01-01`;
      }
      const notes = [
        medical_condition ? `স্বাস্থ্যাবস্থা: ${medical_condition}` : '',
        emergency_contact ? `জরুরি নম্বর: ${emergency_contact}` : ''
      ].filter(Boolean).join(' | ');

      await connection.execute(
        'INSERT INTO elderly_profiles (user_id, care_space_id, date_of_birth, care_level, medical_notes) VALUES (?, ?, ?, ?, ?)',
        [userId, spaceId, dob, 'Needs Reminder', notes || null]
      );
    }

    const accessToken = jwt.sign({ id: userId }, config.jwtSecret, { expiresIn: '15m' });
    const refreshToken = jwt.sign({ id: userId }, config.jwtSecret, { expiresIn: '7d' });
    const tokenHash = await bcrypt.hash(refreshToken, 10);

    await connection.execute(
      'INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 7 DAY))',
      [userId, tokenHash]
    );

    await connection.commit();
    res.json({
      success: true,
      userId,
      spaceId,
      family_code: `CARE-${spaceId}`,
      care_space_name: spaceTitle,
      accessToken,
      refreshToken,
      user: {
        id: userId,
        email: email.trim().toLowerCase(),
        role: assignedRole,
        first_name: first_name || '',
        last_name: last_name || ''
      }
    });
  } catch (err) {
    try {
      await connection.rollback();
    } catch (_) {}
    console.error('Registration error:', err);
    res.status(500).json({ error: 'অভ্যন্তরীণ সার্ভার ত্রুটি (Internal server error)' });
  } finally {
    connection.release();
  }
});

router.post('/refresh', async (req, res) => {
  const { refreshToken } = req.body;
  if (!refreshToken) return res.status(400).json({ error: 'Token required' });

  try {
    const decoded = jwt.verify(refreshToken, config.jwtSecret);
    const [tokens] = await pool.execute('SELECT * FROM refresh_tokens WHERE user_id = ? AND expires_at > NOW()', [decoded.id]);
    
    let validToken = null;
    for (const row of tokens) {
      if (await bcrypt.compare(refreshToken, row.token_hash)) {
        validToken = row;
        break;
      }
    }

    if (!validToken) return res.status(401).json({ error: 'Invalid refresh token' });

    const accessToken = jwt.sign({ id: decoded.id }, config.jwtSecret, { expiresIn: '15m' });
    res.json({ accessToken });
  } catch (err) {
    res.status(401).json({ error: 'Invalid token' });
  }
});

router.post('/logout', auth, async (req, res) => {
  try {
    await pool.execute('DELETE FROM refresh_tokens WHERE user_id = ?', [req.user.id]);
    const { fcm_token } = req.body || {};
    if (fcm_token) {
      await pool.execute('DELETE FROM user_device_tokens WHERE user_id = ? AND fcm_token = ?', [req.user.id, fcm_token]);
    } else {
      await pool.execute('DELETE FROM user_device_tokens WHERE user_id = ?', [req.user.id]);
    }
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

module.exports = router;
