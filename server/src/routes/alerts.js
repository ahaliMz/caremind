const express = require('express');
const pool = require('../db');
const auth = require('../middleware/auth');
const requireOwned = require('../middleware/requireOwned');
const { sendSosAlarmToCaregivers, registerDeviceToken } = require('../firebase');

const router = express.Router();

router.post('/device-token', auth, async (req, res) => {
  const { fcm_token, device_type } = req.body;
  if (!fcm_token) {
    return res.status(400).json({ error: 'fcm_token is required' });
  }
  const success = await registerDeviceToken(req.user.id, fcm_token, device_type || 'android');
  res.json({ success });
});

router.post('/sos', auth, async (req, res) => {
  if (!req.user.care_space_id) {
    // Nobody would receive this alert; tell the app so it offers a direct phone call instead.
    return res.status(409).json({ error: 'No care space linked. Please call your caregiver directly.', code: 'NO_CARE_SPACE' });
  }
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const [alertRes] = await connection.execute(
      'INSERT INTO emergency_alerts (care_space_id, triggered_by, status) VALUES (?, ?, ?)',
      [req.user.care_space_id, req.user.id, 'Active']
    );
    const alertId = alertRes.insertId;

    // Fetch patient name & phone
    const [elderlyUser] = await connection.execute('SELECT first_name, last_name, phone FROM users WHERE id = ?', [req.user.id]);
    const patientName = elderlyUser.length > 0 
      ? `${elderlyUser[0].first_name} ${elderlyUser[0].last_name}`.trim() 
      : 'প্রবীণ সদস্য';
    const patientPhone = elderlyUser.length > 0 ? (elderlyUser[0].phone || '') : '';

    const [recipients] = await connection.execute(
      `SELECT m.user_id FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
      [req.user.care_space_id]
    );

    for (const r of recipients) {
      await connection.execute(
        'INSERT INTO alert_recipients (alert_id, user_id) VALUES (?, ?)',
        [alertId, r.user_id]
      );
      await connection.execute(
        'INSERT INTO notifications (user_id, title, body) VALUES (?, ?, ?)',
        [r.user_id, 'জরুরী অবস্থা (Emergency)', `${patientName} জরুরি SOS অ্যালার্ট ট্রিগার করেছেন!`]
      );
    }

    await connection.commit();

    // Trigger Cloud Push High-Priority Alarm to Caregivers
    const pushResult = await sendSosAlarmToCaregivers(req.user.care_space_id, {
      alertId,
      patientName,
      patientPhone,
    }).catch(err => ({ success: false, error: err.message }));

    res.json({ success: true, id: alertId, push: pushResult });
  } catch (err) {
    console.error('[SOS Error]:', err.message);
    try { await connection.rollback(); } catch (_) {}
    res.status(500).json({ error: 'Internal error' });
  } finally {
    connection.release();
  }
});

router.get('/', auth, async (req, res) => {
  const elderlyId = req.query.elderly_id ? parseInt(req.query.elderly_id, 10) : null;
  try {
    let sosQuery = `SELECT ea.id, ea.care_space_id, ea.status, ea.created_at, 'SOS' as alert_type, 
              u.first_name, u.last_name, u.phone as patient_phone, NULL as topic_name, NULL as question_count
       FROM emergency_alerts ea
       JOIN users u ON ea.triggered_by = u.id
       WHERE ea.care_space_id = ?`;
    const sosParams = [req.user.care_space_id];
    if (elderlyId) {
      sosQuery += ` AND ea.triggered_by = ?`;
      sosParams.push(elderlyId);
    }
    sosQuery += ` ORDER BY ea.id DESC`;
    const [sosAlerts] = await pool.execute(sosQuery, sosParams);

    let confQuery = `SELECT ce.id, ce.care_space_id, ce.status, ce.created_at, 'Confusion' as alert_type,
              u.first_name, u.last_name, u.phone as patient_phone, ce.topic_name, ce.question_count
       FROM confusion_events ce
       JOIN users u ON ce.elderly_id = u.id
       WHERE ce.care_space_id = ?`;
    const confParams = [req.user.care_space_id];
    if (elderlyId) {
      confQuery += ` AND ce.elderly_id = ?`;
      confParams.push(elderlyId);
    }
    confQuery += ` ORDER BY ce.id DESC`;
    const [confusionAlerts] = await pool.execute(confQuery, confParams);

    let missedQuery = `SELECT ml.id, ml.care_space_id,
              CASE WHEN ml.action_by IS NOT NULL THEN 'Acknowledged' ELSE 'Active' END as status,
              ml.scheduled_for as created_at, 'MissedDose' as alert_type,
              u.first_name, u.last_name, u.phone as patient_phone, m.name as topic_name, m.dosage, NULL as question_count
       FROM medicine_logs ml
       JOIN medicine_schedules ms ON ml.schedule_id = ms.id
       JOIN medicines m ON ms.medicine_id = m.id
       JOIN users u ON m.elderly_id = u.id
       WHERE ml.care_space_id = ?
         AND ml.status = 'Missed'
         AND COALESCE(ml.auto_closed, 0) = 0
         AND ml.scheduled_for >= DATE_SUB(UTC_TIMESTAMP(), INTERVAL 7 DAY)`;
    const missedParams = [req.user.care_space_id];
    if (elderlyId) {
      missedQuery += ` AND m.elderly_id = ?`;
      missedParams.push(elderlyId);
    }
    missedQuery += ` ORDER BY ml.id DESC`;
    const [missedAlerts] = await pool.execute(missedQuery, missedParams);

    const combined = [...sosAlerts, ...confusionAlerts, ...missedAlerts].sort(
      (a, b) => new Date(b.created_at) - new Date(a.created_at)
    );

    res.json(combined);
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.post('/:id/ack', auth, requireOwned('emergency_alerts'), async (req, res) => {
  try {
    await pool.execute('UPDATE emergency_alerts SET status = ? WHERE id = ?', ['Acknowledged', req.row.id]);
    await pool.execute('UPDATE alert_recipients SET acknowledged_at = NOW() WHERE alert_id = ? AND user_id = ?', [req.row.id, req.user.id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.post('/confusion/:id/ack', auth, requireOwned('confusion_events'), async (req, res) => {
  try {
    await pool.execute('UPDATE confusion_events SET status = ? WHERE id = ?', ['Acknowledged', req.row.id]);
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

router.post('/missed/:id/ack', auth, requireOwned('medicine_logs'), async (req, res) => {
  try {
    await pool.execute(
      'UPDATE medicine_logs SET action_time = NOW(), action_by = ? WHERE id = ?',
      [req.user.id, req.row.id]
    );
    res.json({ success: true });
  } catch (err) {
    res.status(500).json({ error: 'Internal error' });
  }
});

module.exports = router;
