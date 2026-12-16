const pool = require('../db');

/**
 * Which elderly person a request is about: the person themself, or for family,
 * doctors and admins an elderly member of their care space (?elderly_id=, else
 * the first one). Returns null when there is none they may see.
 */
async function resolveElderly(req) {
  if (req.user.role === 'Elderly') return { id: req.user.id };
  const wanted = parseInt(req.query.elderly_id, 10);
  const [rows] = await pool.execute(
    `SELECT u.id FROM care_space_members m JOIN users u ON m.user_id = u.id
     WHERE m.care_space_id = ? AND u.role = 'Elderly' ORDER BY u.id ASC`,
    [req.user.care_space_id]
  );
  if (rows.length === 0) return null;
  const match = Number.isFinite(wanted) ? rows.find(r => Number(r.id) === wanted) : rows[0];
  return match ? { id: Number(match.id) } : null;
}

module.exports = { resolveElderly };
