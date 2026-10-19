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
    res.json(spaces[0]);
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
      `SELECT u.id, u.email, u.role, u.first_name, u.last_name, m.joined_at 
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

module.exports = router;
