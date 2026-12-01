const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireRole = require('../middleware/requireRole');

const router = express.Router();

// Helper to log admin actions to audit_logs
async function logAudit(adminId, action, targetType, targetId, details, ip) {
  try {
    await pool.execute(
      `INSERT INTO audit_logs (admin_id, action, target_type, target_id, details, ip_address)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [adminId, action, targetType, targetId, JSON.stringify(details || {}), ip || '']
    );
  } catch (err) {
    console.error('[Audit Log Error]:', err.message);
  }
}

/**
 * GET /api/admin/users
 * Returns list of all system users.
 */
router.get('/users', auth, requireRole(['Admin']), async (req, res) => {
  try {
    const [users] = await pool.execute(
      `SELECT id, email, role, first_name, last_name, phone, is_active, created_at, updated_at
       FROM users ORDER BY id ASC`
    );
    res.json(users);
  } catch (err) {
    console.error('[Admin Users Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * POST /api/admin/users/:id/disable
 * Disables a user and records an audit log.
 */
router.post('/users/:id/disable', auth, requireRole(['Admin']), async (req, res) => {
  const targetUserId = parseInt(req.params.id);
  if (targetUserId === req.user.id) {
    return res.status(400).json({ error: 'Admin cannot disable own account' });
  }

  try {
    const [existing] = await pool.execute('SELECT id, email, role FROM users WHERE id = ?', [targetUserId]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    await pool.execute('UPDATE users SET is_active = FALSE WHERE id = ?', [targetUserId]);
    
    // Revoke any active refresh tokens immediately
    await pool.execute('DELETE FROM refresh_tokens WHERE user_id = ?', [targetUserId]);

    await logAudit(
      req.user.id,
      'disable_user',
      'user',
      targetUserId,
      { email: existing[0].email, role: existing[0].role },
      req.ip
    );

    res.json({ success: true, message: `User ${existing[0].email} disabled successfully` });
  } catch (err) {
    console.error('[Admin Disable User Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * POST /api/admin/users/:id/enable
 * Enables a user and records an audit log.
 */
router.post('/users/:id/enable', auth, requireRole(['Admin']), async (req, res) => {
  const targetUserId = parseInt(req.params.id);

  try {
    const [existing] = await pool.execute('SELECT id, email, role FROM users WHERE id = ?', [targetUserId]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    await pool.execute('UPDATE users SET is_active = TRUE WHERE id = ?', [targetUserId]);

    await logAudit(
      req.user.id,
      'enable_user',
      'user',
      targetUserId,
      { email: existing[0].email, role: existing[0].role },
      req.ip
    );

    res.json({ success: true, message: `User ${existing[0].email} enabled successfully` });
  } catch (err) {
    console.error('[Admin Enable User Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * PATCH /api/admin/users/:id/status
 * Unified status toggle endpoint matching mobile Admin UI.
 */
router.patch('/users/:id/status', auth, requireRole(['Admin']), async (req, res) => {
  const targetUserId = parseInt(req.params.id, 10);
  const { is_active } = req.body;

  if (typeof is_active !== 'boolean') {
    return res.status(400).json({ error: 'is_active boolean is required' });
  }
  if (targetUserId === req.user.id && !is_active) {
    return res.status(400).json({ error: 'Admin cannot disable own account' });
  }

  try {
    const [existing] = await pool.execute('SELECT id, email, role FROM users WHERE id = ?', [targetUserId]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    await pool.execute('UPDATE users SET is_active = ? WHERE id = ?', [is_active ? 1 : 0, targetUserId]);
    if (!is_active) {
      await pool.execute('DELETE FROM refresh_tokens WHERE user_id = ?', [targetUserId]);
    }

    await logAudit(
      req.user.id,
      is_active ? 'enable_user' : 'disable_user',
      'user',
      targetUserId,
      { email: existing[0].email, role: existing[0].role },
      req.ip
    );

    res.json({ success: true, is_active });
  } catch (err) {
    console.error('[Admin Toggle User Status Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /api/admin/logs
 * Returns both audit_logs and system_logs.
 */
router.get('/logs', auth, requireRole(['Admin']), async (req, res) => {
  try {
    const [auditLogs] = await pool.execute(
      `SELECT al.*, u.email as admin_email, u.first_name, u.last_name
       FROM audit_logs al
       LEFT JOIN users u ON al.admin_id = u.id
       ORDER BY al.created_at DESC
       LIMIT 50`
    );

    const [systemLogs] = await pool.execute(
      `SELECT * FROM system_logs ORDER BY created_at DESC LIMIT 50`
    );

    res.json({
      audit_logs: auditLogs,
      system_logs: systemLogs
    });
  } catch (err) {
    console.error('[Admin Logs Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /api/admin/prompt-templates
 * Returns all configured NLG prompt templates.
 */
router.get('/prompt-templates', auth, requireRole(['Admin']), async (req, res) => {
  try {
    const [templates] = await pool.execute(
      'SELECT * FROM ai_prompt_templates ORDER BY id ASC'
    );
    res.json(templates);
  } catch (err) {
    console.error('[Admin Templates Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * PATCH /api/admin/prompt-templates/:id
 * Updates template bounded text (freeform model prompting forbidden).
 */
router.patch('/prompt-templates/:id', auth, requireRole(['Admin']), async (req, res) => {
  const templateId = parseInt(req.params.id);
  const { template_text, description } = req.body;

  if (!template_text) {
    return res.status(400).json({ error: 'template_text is required' });
  }

  try {
    const [existing] = await pool.execute('SELECT * FROM ai_prompt_templates WHERE id = ?', [templateId]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Template not found' });
    }

    await pool.execute(
      'UPDATE ai_prompt_templates SET template_text = ?, description = COALESCE(?, description) WHERE id = ?',
      [template_text, description || null, templateId]
    );

    await logAudit(
      req.user.id,
      'update_prompt_template',
      'ai_prompt_template',
      templateId,
      { template_key: existing[0].template_key, old_text: existing[0].template_text, new_text: template_text },
      req.ip
    );

    res.json({ success: true, message: 'Template updated successfully' });
  } catch (err) {
    console.error('[Admin Template Update Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * GET /api/admin/issues
 * Returns issue reports.
 */
router.get('/issues', auth, requireRole(['Admin']), async (req, res) => {
  try {
    const [issues] = await pool.execute(
      `SELECT ir.*, u.email as reporter_email, cs.name as care_space_name
       FROM issue_reports ir
       LEFT JOIN users u ON ir.user_id = u.id
       LEFT JOIN care_spaces cs ON ir.care_space_id = cs.id
       ORDER BY ir.created_at DESC`
    );
    res.json(issues);
  } catch (err) {
    console.error('[Admin Issues Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * POST /api/admin/issues
 * Any logged in user or admin can create an issue report.
 */
router.post('/issues', auth, async (req, res) => {
  const { title, description, priority } = req.body;
  if (!title || !description) {
    return res.status(400).json({ error: 'title and description are required' });
  }

  try {
    const [result] = await pool.execute(
      `INSERT INTO issue_reports (user_id, care_space_id, title, description, priority)
       VALUES (?, ?, ?, ?, ?)`,
      [req.user.id, req.user.care_space_id || null, title, description, priority || 'Medium']
    );

    res.json({ success: true, id: result.insertId });
  } catch (err) {
    console.error('[Create Issue Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * PATCH /api/admin/issues/:id
 * Admin updates status or priority of an issue.
 */
router.patch('/issues/:id', auth, requireRole(['Admin']), async (req, res) => {
  const issueId = parseInt(req.params.id);
  const { status, priority } = req.body;

  try {
    const [existing] = await pool.execute('SELECT * FROM issue_reports WHERE id = ?', [issueId]);
    if (existing.length === 0) {
      return res.status(404).json({ error: 'Issue not found' });
    }

    await pool.execute(
      `UPDATE issue_reports 
       SET status = COALESCE(?, status), priority = COALESCE(?, priority)
       WHERE id = ?`,
      [status || null, priority || null, issueId]
    );

    await logAudit(
      req.user.id,
      'update_issue',
      'issue_report',
      issueId,
      { status, priority },
      req.ip
    );

    res.json({ success: true, message: 'Issue updated' });
  } catch (err) {
    console.error('[Admin Issue Update Error]:', err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
