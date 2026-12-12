const express = require('express');
const bcrypt = require('bcryptjs');
const pool = require('../db');
const auth = require('../middleware/auth');
const { getFamilyCode } = require('../utils/familyCode');

const router = express.Router();

router.get('/me', auth, async (req, res) => {
  try {
    const [users] = await pool.execute(
      'SELECT id, email, role, first_name, last_name, phone, created_at FROM users WHERE id = ?', 
      [req.user.id]
    );
    if (users.length === 0) return res.status(404).json({ error: 'User not found' });
    
    // Fetch elderly profile details if role == 'Elderly'
    let elderlyProfile = null;
    if (users[0].role === 'Elderly') {
      const [ep] = await pool.execute(
        'SELECT date_of_birth, care_level, medical_notes, blood_group, allergies, chronic_conditions, emergency_contact_name, emergency_contact_phone, primary_doctor_name, primary_doctor_phone FROM elderly_profiles WHERE user_id = ?',
        [req.user.id]
      );
      if (ep.length > 0) elderlyProfile = ep[0];
    }

    // Fetch Care Space name and family code
    let careSpaceName = null;
    let familyCode = null;
    if (req.user.care_space_id) {
      const [cs] = await pool.execute('SELECT name FROM care_spaces WHERE id = ?', [req.user.care_space_id]);
      if (cs.length > 0) careSpaceName = cs[0].name;
      familyCode = await getFamilyCode(pool, req.user.care_space_id);
    }

    res.json({ 
      user: users[0], 
      elderly_profile: elderlyProfile,
      care_space_id: req.user.care_space_id,
      care_space_name: careSpaceName,
      family_code: familyCode
    });
  } catch (err) {
    console.error('GET /me error:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.patch('/me', auth, async (req, res) => {
  const { 
    first_name, 
    last_name, 
    phone, 
    current_password, 
    new_password, 
    medical_notes, 
    care_level, 
    date_of_birth,
    blood_group,
    allergies,
    chronic_conditions,
    emergency_contact_name,
    emergency_contact_phone,
    primary_doctor_name,
    primary_doctor_phone
  } = req.body;

  try {
    const updates = [];
    const values = [];

    if (first_name !== undefined && String(first_name).trim()) {
      updates.push('first_name = ?');
      values.push(String(first_name).trim());
    }
    if (last_name !== undefined) {
      updates.push('last_name = ?');
      values.push(String(last_name).trim());
    }
    if (phone !== undefined) {
      updates.push('phone = ?');
      values.push(String(phone).trim());
    }

    // Password update handling
    if (new_password) {
      if (typeof new_password !== 'string' || new_password.length < 6) {
        return res.status(400).json({ error: 'নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে (Password min 6 chars)' });
      }

      if (!current_password) {
        return res.status(400).json({ error: 'পাসওয়ার্ড পরিবর্তন করতে বর্তমান পাসওয়ার্ড আবশ্যক (Current password required)' });
      }

      const [u] = await pool.execute('SELECT password_hash FROM users WHERE id = ?', [req.user.id]);
      if (u.length > 0) {
        const match = await bcrypt.compare(current_password, u[0].password_hash);
        if (!match) {
          return res.status(400).json({ error: 'বর্তমান পাসওয়ার্ডটি সঠিক নয় (Incorrect current password)' });
        }
      }

      const hash = await bcrypt.hash(new_password, 10);
      updates.push('password_hash = ?');
      values.push(hash);
    }

    if (updates.length > 0) {
      values.push(req.user.id);
      await pool.execute(`UPDATE users SET ${updates.join(', ')} WHERE id = ?`, values);
    }

    // If elderly, update elderly_profiles
    if (req.user.role === 'Elderly') {
      const epUpdates = [];
      const epValues = [];

      if (medical_notes !== undefined) {
        epUpdates.push('medical_notes = ?');
        epValues.push(String(medical_notes).trim());
      }
      if (care_level !== undefined) {
        epUpdates.push('care_level = ?');
        epValues.push(care_level);
      }
      if (date_of_birth !== undefined && date_of_birth) {
        epUpdates.push('date_of_birth = ?');
        epValues.push(date_of_birth);
      }
      if (blood_group !== undefined) {
        epUpdates.push('blood_group = ?');
        epValues.push(String(blood_group).trim());
      }
      if (allergies !== undefined) {
        epUpdates.push('allergies = ?');
        epValues.push(String(allergies).trim());
      }
      if (chronic_conditions !== undefined) {
        epUpdates.push('chronic_conditions = ?');
        epValues.push(String(chronic_conditions).trim());
      }
      if (emergency_contact_name !== undefined) {
        epUpdates.push('emergency_contact_name = ?');
        epValues.push(String(emergency_contact_name).trim());
      }
      if (emergency_contact_phone !== undefined) {
        epUpdates.push('emergency_contact_phone = ?');
        epValues.push(String(emergency_contact_phone).trim());
      }
      if (primary_doctor_name !== undefined) {
        epUpdates.push('primary_doctor_name = ?');
        epValues.push(String(primary_doctor_name).trim());
      }
      if (primary_doctor_phone !== undefined) {
        epUpdates.push('primary_doctor_phone = ?');
        epValues.push(String(primary_doctor_phone).trim());
      }

      if (epUpdates.length > 0) {
        const [existingEp] = await pool.execute('SELECT id FROM elderly_profiles WHERE user_id = ? LIMIT 1', [req.user.id]);
        if (existingEp.length === 0) {
          if (!req.user.care_space_id) {
            // Never attach a medical profile to someone else's care space.
            return res.status(409).json({ error: 'Join a care space before saving medical details' });
          }
          await pool.execute(
            'INSERT INTO elderly_profiles (user_id, care_space_id) VALUES (?, ?)',
            [req.user.id, req.user.care_space_id]
          );
        }
        epValues.push(req.user.id);
        await pool.execute(
          `UPDATE elderly_profiles SET ${epUpdates.join(', ')} WHERE user_id = ?`,
          epValues
        );
      }
    }

    // Fetch updated user
    const [updatedUsers] = await pool.execute(
      'SELECT id, email, role, first_name, last_name, phone, created_at FROM users WHERE id = ?',
      [req.user.id]
    );

    res.json({
      success: true,
      message: 'প্রোফাইল সফলভাবে আপডেট করা হয়েছে (Profile updated successfully)',
      user: updatedUsers[0]
    });
  } catch (err) {
    console.error('PATCH /me error:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
