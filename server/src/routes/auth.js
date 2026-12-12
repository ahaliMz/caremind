const express = require('express');
const crypto = require('crypto');
const bcrypt = require('bcryptjs');
const { signAccessToken, signRefreshToken, verify, isRefreshPayload } = require('../utils/tokens');
const { createUniqueFamilyCode, findSpaceByFamilyCode, normalizeFamilyCode } = require('../utils/familyCode');
const pool = require('../db');
const auth = require('../middleware/auth');
const { sendAlertPushToCaregivers } = require('../firebase');

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const MIN_PASSWORD_LENGTH = 6;

const router = express.Router();

const LOCK_TIME_MINUTES = 15;
const MAX_ATTEMPTS = 5;

router.post('/login', async (req, res) => {
  const { email: rawEmail, password } = req.body;
  
  if (!rawEmail || !String(rawEmail).trim() || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }
  const email = String(rawEmail).trim().toLowerCase();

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

    const accessToken = signAccessToken(user.id);
    const refreshToken = signRefreshToken(user.id);
    // Drop this user's expired refresh tokens so the table does not grow forever.
    await pool.execute('DELETE FROM refresh_tokens WHERE user_id = ? AND expires_at <= NOW()', [user.id]);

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

  if (!email || !password || typeof email !== 'string' || typeof password !== 'string') {
    return res.status(400).json({ error: 'Email and password required' });
  }
  if (!EMAIL_RE.test(email.trim())) {
    return res.status(400).json({ error: 'সঠিক ইমেইল ঠিকানা দিন (Please enter a valid email address)' });
  }
  if (password.length < MIN_PASSWORD_LENGTH) {
    return res.status(400).json({ error: 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে (Password must be at least 6 characters)' });
  }
  if (!first_name || !String(first_name).trim()) {
    return res.status(400).json({ error: 'প্রথম নাম আবশ্যক (First name is required)' });
  }

  const validRoles = ['Elderly', 'Caregiver'];
  const assignedRole = validRoles.includes(role) ? role : 'Caregiver';
  const spaceName = (care_space_name && care_space_name.trim()) 
    ? care_space_name.trim() 
    : `${first_name ? first_name.trim() : 'Care'} Family`;

  const contactPhone = phone || emergency_contact || null;

  const [existing] = await pool.execute('SELECT id FROM users WHERE email = ?', [email.trim().toLowerCase()]);
  if (existing.length > 0) {
    return res.status(400).json({ error: 'এই ইমেইল দিয়ে ইতিমধ্যে অ্যাকাউন্ট তৈরি করা আছে (Email already exists)' });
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
    let familyCode = null;
    if (family_code && String(family_code).trim().length > 0) {
      const { code, space } = await findSpaceByFamilyCode(connection, family_code);
      if (!code) {
        await connection.rollback();
        return res.status(400).json({
          error: 'ফ্যামিলি কোডের ফরম্যাট সঠিক নয় (যেমন: CARE-7KQ2PM) (Invalid family code format).'
        });
      }
      if (!space) {
        await connection.rollback();
        return res.status(404).json({
          error: 'প্রদত্ত ফ্যামিলি কোডের কোনো কেয়ার স্পেস পাওয়া যায়নি। অনুগ্রহ করে সঠিক কোড দিন (Invalid family code).'
        });
      }
      spaceId = space.id;
      spaceTitle = space.name;
      familyCode = space.join_code;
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
      familyCode = await createUniqueFamilyCode(connection);
      const [spaceRes] = await connection.execute(
        'INSERT INTO care_spaces (name, join_code) VALUES (?, ?)',
        [spaceTitle, familyCode]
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

    const accessToken = signAccessToken(userId);
    const refreshToken = signRefreshToken(userId);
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
      family_code: familyCode,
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
  const { refreshToken } = req.body || {};
  if (!refreshToken || typeof refreshToken !== 'string') return res.status(400).json({ error: 'Token required' });

  let decoded;
  try {
    decoded = verify(refreshToken);
  } catch (err) {
    return res.status(401).json({ error: 'Invalid token' });
  }
  if (!isRefreshPayload(decoded)) {
    return res.status(401).json({ error: 'Invalid token type' });
  }

  try {
    const [users] = await pool.execute('SELECT is_active FROM users WHERE id = ?', [decoded.id]);
    if (users.length === 0 || users[0].is_active === 0 || users[0].is_active === false) {
      return res.status(401).json({ error: 'Account unavailable' });
    }
    const [tokens] = await pool.execute('SELECT * FROM refresh_tokens WHERE user_id = ? AND expires_at > NOW()', [decoded.id]);

    let validToken = null;
    for (const row of tokens) {
      if (await bcrypt.compare(refreshToken, row.token_hash)) {
        validToken = row;
        break;
      }
    }

    if (!validToken) return res.status(401).json({ error: 'Invalid refresh token' });

    const accessToken = signAccessToken(decoded.id);
    res.json({ accessToken });
  } catch (err) {
    // Database/network trouble must not look like an expired session, otherwise the
    // app logs the patient out and discards unsynced offline data.
    console.error('[Refresh Error]:', err.message);
    res.status(503).json({ error: 'Service temporarily unavailable' });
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

// POST /api/auth/forgot-password
router.post('/forgot-password', async (req, res) => {
  const rawEmail = req.body?.email;
  if (!rawEmail || !String(rawEmail).trim()) {
    return res.status(400).json({ error: 'ইমেইল প্রদান করুন (Email required)' });
  }
  const email = String(rawEmail).trim().toLowerCase();

  try {
    const [attempts] = await pool.execute(
      `SELECT COUNT(*) as count FROM login_attempts
       WHERE email = ? AND attempt_time > DATE_SUB(NOW(), INTERVAL ? MINUTE)`,
      [`reset:${email}`, LOCK_TIME_MINUTES]
    );
    if (attempts[0].count >= MAX_ATTEMPTS) {
      return res.status(429).json({
        error: 'অতিরিক্ত রিসেট চেষ্টার কারণে সাময়িকভাবে ব্লক করা হয়েছে। ১৫ মিনিট পর চেষ্টা করুন। (Too many reset attempts. Try again in 15 min.)',
      });
    }

    const [users] = await pool.execute(
      'SELECT id, email, first_name, role, phone, is_active FROM users WHERE email = ?',
      [email]
    );

    const hasResend = Boolean(process.env.RESEND_API_KEY);
    if (users.length === 0 || users[0].is_active === 0 || users[0].is_active === false) {
      await pool.execute('INSERT INTO login_attempts (email, ip_address) VALUES (?, ?)', [`reset:${email}`, req.ip || '']);
      return res.json({
        success: true,
        email_sent: hasResend,
        has_phone: true,
        caregiver_notified: false,
      });
    }

    const user = users[0];
    const otp = String(crypto.randomInt(100000, 999999));
    const otpHash = await bcrypt.hash(otp, 10);

    await pool.execute('UPDATE password_reset_otps SET used = 1 WHERE user_id = ? AND used = 0', [user.id]);
    await pool.execute(
      `INSERT INTO password_reset_otps (user_id, otp_hash, expires_at)
       VALUES (?, ?, DATE_ADD(UTC_TIMESTAMP(), INTERVAL 15 MINUTE))`,
      [user.id, otpHash]
    );

    let emailSent = false;
    if (hasResend) {
      try {
        const fromEmail = process.env.RESEND_FROM_EMAIL || 'CareMind <onboarding@resend.dev>';
        const mailRes = await fetch('https://api.resend.com/emails', {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${process.env.RESEND_API_KEY}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            from: fromEmail,
            to: [user.email],
            subject: 'CareMind Password Reset Code',
            html: `<p>Your CareMind password reset code is: <strong style="font-size:20px;">${otp}</strong></p><p>This code expires in 15 minutes.</p>`,
          }),
        });
        emailSent = mailRes.ok;
      } catch (_) {}
    }

    let caregiverNotified = false;
    if (user.role === 'Elderly') {
      try {
        const [spaces] = await pool.execute(
          'SELECT care_space_id FROM care_space_members WHERE user_id = ? LIMIT 1',
          [user.id]
        );
        if (spaces.length > 0) {
          const spaceId = spaces[0].care_space_id;
          const [caregivers] = await pool.execute(
            `SELECT m.user_id FROM care_space_members m
             JOIN users u ON m.user_id = u.id
             WHERE m.care_space_id = ? AND u.role = 'Caregiver'`,
            [spaceId]
          );
          const title = '🔑 পাসওয়ার্ড রিসেট কোড (Password Reset OTP)';
          const body = `${user.first_name || 'প্রবীণ সদস্য'}-এর পাসওয়ার্ড রিসেট কোড: ${otp} (১৫ মিনিট মেয়াদ)`;
          for (const cg of caregivers) {
            await pool.execute(
              'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
              [cg.user_id, title, body]
            );
          }
          if (caregivers.length > 0) {
            await sendAlertPushToCaregivers(spaceId, {
              type: 'PASSWORD_RESET_OTP',
              title,
              body,
              // A tap opens a dialog showing the code (it is already in the body).
              data: { code: otp, elderly_name: String(user.first_name || '') },
            }).catch(() => {});
            caregiverNotified = true;
          }
        }
      } catch (_) {}
    }

    return res.json({
      success: true,
      email_sent: emailSent,
      has_phone: Boolean(user.phone && user.phone.trim().length >= 6),
      caregiver_notified: caregiverNotified,
    });
  } catch (err) {
    console.error('[Forgot Password Error]:', err.message);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// POST /api/auth/reset-password
router.post('/reset-password', async (req, res) => {
  const { email: rawEmail, new_password, otp_code, phone, family_code } = req.body || {};
  if (!rawEmail || !new_password) {
    return res.status(400).json({ error: 'ইমেইল এবং নতুন পাসওয়ার্ড প্রয়োজন (Email and new password required)' });
  }
  if (String(new_password).length < 6) {
    return res.status(400).json({ error: 'নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে (Password must be at least 6 characters)' });
  }

  const email = String(rawEmail).trim().toLowerCase();
  const attemptKey = `reset:${email}`;

  try {
    const [attempts] = await pool.execute(
      `SELECT COUNT(*) as count FROM login_attempts
       WHERE email = ? AND attempt_time > DATE_SUB(NOW(), INTERVAL ? MINUTE)`,
      [attemptKey, LOCK_TIME_MINUTES]
    );
    if (attempts[0].count >= MAX_ATTEMPTS) {
      return res.status(429).json({
        error: 'অতিরিক্ত ভুল চেষ্টার কারণে সাময়িকভাবে ব্লক করা হয়েছে। ১৫ মিনিট পর চেষ্টা করুন। (Too many failed attempts. Wait 15 min.)',
      });
    }

    const [users] = await pool.execute('SELECT * FROM users WHERE email = ?', [email]);
    if (users.length === 0) {
      await pool.execute('INSERT INTO login_attempts (email, ip_address) VALUES (?, ?)', [attemptKey, req.ip || '']);
      return res.status(401).json({ error: 'যাচাইকরণ তথ্য সঠিক নয় (Verification failed)' });
    }
    const user = users[0];

    let verified = false;

    // Mode A: 6-digit OTP verification (Email or Caregiver notification)
    if (otp_code && String(otp_code).trim().length > 0) {
      const cleanOtp = String(otp_code).trim();
      const [otpRows] = await pool.execute(
        `SELECT * FROM password_reset_otps
         WHERE user_id = ? AND used = 0 AND expires_at > UTC_TIMESTAMP()
         ORDER BY id DESC LIMIT 1`,
        [user.id]
      );
      if (otpRows.length > 0 && otpRows[0].attempts < 5) {
        const match = await bcrypt.compare(cleanOtp, otpRows[0].otp_hash);
        if (match) {
          verified = true;
        } else {
          await pool.execute('UPDATE password_reset_otps SET attempts = attempts + 1 WHERE id = ?', [otpRows[0].id]);
        }
      }
    }

    // Mode B: Registered Phone + Family Connect Code verification (CareMind self-service recovery)
    if (!verified && phone && family_code) {
      const normalizeDigits = (val) => String(val || '').replace(/\D/g, '');
      const userPhoneDigits = normalizeDigits(user.phone);
      const inputPhoneDigits = normalizeDigits(phone);
      const normalizedCode = normalizeFamilyCode(family_code);

      if (userPhoneDigits.length >= 6 && inputPhoneDigits.length >= 6 && normalizedCode) {
        const suffixLen = Math.min(10, userPhoneDigits.length, inputPhoneDigits.length);
        const phoneMatched = userPhoneDigits.slice(-suffixLen) === inputPhoneDigits.slice(-suffixLen);

        if (phoneMatched) {
          const [memberRows] = await pool.execute(
            `SELECT m.id FROM care_space_members m
             JOIN care_spaces cs ON cs.id = m.care_space_id
             WHERE m.user_id = ? AND cs.join_code = ? LIMIT 1`,
            [user.id, normalizedCode]
          );
          if (memberRows.length > 0) {
            verified = true;
          }
        }
      }
    }

    if (!verified) {
      await pool.execute('INSERT INTO login_attempts (email, ip_address) VALUES (?, ?)', [attemptKey, req.ip || '']);
      return res.status(401).json({
        error: 'ভুল OTP কোড অথবা ফোন নম্বর ও ফ্যামিলি কোড মিলেনি (Invalid OTP code or phone/family code mismatch)',
      });
    }

    const newHash = await bcrypt.hash(String(new_password), 10);
    await pool.execute('UPDATE users SET password_hash = ? WHERE id = ?', [newHash, user.id]);
    await pool.execute('UPDATE password_reset_otps SET used = 1 WHERE user_id = ?', [user.id]);
    await pool.execute('DELETE FROM refresh_tokens WHERE user_id = ?', [user.id]);
    await pool.execute('DELETE FROM login_attempts WHERE email IN (?, ?)', [email, attemptKey]);

    res.json({ success: true });
  } catch (err) {
    console.error('[Reset Password Error]:', err.message);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
