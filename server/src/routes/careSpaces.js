const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/current', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }

  try {
    const [spaces] = await pool.execute('SELECT * FROM care_spaces WHERE id = ?', [req.user.care_space_id]);
    if (spaces.length === 0) {
      return res.status(404).json({ error: 'Care space not found' });
    }
    const space = spaces[0];
    res.json({
      ...space,
      family_code: `CARE-${space.id}`
    });
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.get('/current/members', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    return res.status(404).json({ error: 'No care space assigned' });
  }

  try {
    const [members] = await pool.execute(
      `SELECT u.id, u.email, u.role, u.first_name, u.last_name, u.phone, m.joined_at 
       FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ?`,
      [req.user.care_space_id]
    );
    res.json(members);
  } catch (err) {
    res.status(500).json({ error: 'Internal server error' });
  }
});

router.post('/join', auth, async (req, res) => {
  const { family_code } = req.body;
  if (!family_code) {
    return res.status(400).json({ error: 'ফ্যামিলি কোড আবশ্যক (Family code required)' });
  }

  const match = String(family_code).match(/\d+/);
  const targetSpaceId = match ? parseInt(match[0], 10) : null;
  if (!targetSpaceId) {
    return res.status(400).json({ error: 'সঠিক ফ্যামিলি কোড দিন (যেমন: CARE-1)' });
  }

  try {
    const [spaces] = await pool.execute('SELECT id, name FROM care_spaces WHERE id = ?', [targetSpaceId]);
    if (spaces.length === 0) {
      return res.status(404).json({ error: 'প্রদত্ত কোডের কোনো কেয়ার স্পেস পাওয়া যায়নি' });
    }

    // Check if already a member
    const [existing] = await pool.execute(
      'SELECT id FROM care_space_members WHERE care_space_id = ? AND user_id = ?',
      [targetSpaceId, req.user.id]
    );

    if (existing.length === 0) {
      // Remove any existing care space membership
      await pool.execute('DELETE FROM care_space_members WHERE user_id = ?', [req.user.id]);
      await pool.execute(
        'INSERT INTO care_space_members (care_space_id, user_id) VALUES (?, ?)',
        [targetSpaceId, req.user.id]
      );

      // If elderly, point elderly_profiles to this care space
      if (req.user.role === 'Elderly') {
        await pool.execute(
          'UPDATE elderly_profiles SET care_space_id = ? WHERE user_id = ?',
          [targetSpaceId, req.user.id]
        );
      }
    }

    res.json({
      success: true,
      care_space_id: targetSpaceId,
      name: spaces[0].name,
      family_code: `CARE-${targetSpaceId}`
    });
  } catch (err) {
    console.error('Join care space error:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
