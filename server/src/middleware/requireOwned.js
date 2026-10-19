const pool = require('../db');

/**
 * requireOwned(table, idParam)
 * Middleware that SELECTs a row scoped by care_space_id to ensure the user has access to it.
 * Assigns req.row as a pre-handler snapshot.
 * HANDLERS MUST USE req.row instead of re-selecting.
 * After an UPDATE, you must re-read mutable columns if needed.
 */
const requireOwned = (table, idParam = 'id') => {
  return async (req, res, next) => {
    try {
      const resourceId = req.params[idParam];
      const careSpaceId = req.user.care_space_id;

      if (!careSpaceId && req.user.role !== 'Admin') {
        return res.status(403).json({ error: 'No care space assigned to user' });
      }

      // using string interpolation for table name as pool.execute doesn't support ?? placeholder
      let query = `SELECT * FROM ${table} WHERE id = ?`;
      let params = [resourceId];

      if (req.user.role !== 'Admin') {
        query += ` AND care_space_id = ?`;
        params.push(careSpaceId);
      }

      const [rows] = await pool.execute(query, params);

      if (rows.length === 0) {
        return res.status(404).json({ error: `${table} not found or access denied` });
      }

      req.row = rows[0];
      next();
    } catch (err) {
      console.error(`requireOwned error:`, err);
      res.status(500).json({ error: 'Internal server error' });
    }
  };
};

module.exports = requireOwned;
