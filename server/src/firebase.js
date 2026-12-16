const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');
const { withLocalDigits } = require('./utils/localDigits');
const pool = require('./db');

let firebaseInitialized = false;

try {
  const serviceAccountPath = path.join(__dirname, '../firebase-service-account.json');
  if (fs.existsSync(serviceAccountPath)) {
    const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, 'utf8'));
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    firebaseInitialized = true;
    console.log('[Firebase Admin] Successfully initialized with service account file.');
  } else if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
    const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    firebaseInitialized = true;
    console.log('[Firebase Admin] Successfully initialized from environment variable.');
  } else {
    console.warn('[Firebase Admin] Service account file not found. Push notifications will be mocked.');
  }
} catch (err) {
  console.error('[Firebase Admin Init Error]:', err.message);
}

/**
 * Register or update device FCM token for a user
 */
async function registerDeviceToken(userId, fcmToken, deviceType = 'android') {
  if (!userId || !fcmToken) return false;
  try {
    await pool.execute(
      `INSERT INTO user_device_tokens (user_id, fcm_token, device_type)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE updated_at = NOW()`,
      [userId, fcmToken, deviceType]
    );
    return true;
  } catch (err) {
    console.error('[Register Token Error]:', err.message);
    return false;
  }
}

/**
 * Fetch device FCM tokens for members matching roles (and optionally a specific user_id) in a Care Space
 */
async function getTokensForCareSpace(careSpaceId, roles = ['Caregiver'], targetUserId = null) {
  if (!careSpaceId || !Array.isArray(roles) || roles.length === 0) return [];
  const rolePlaceholders = roles.map(() => '?').join(',');
  let query = `SELECT DISTINCT t.fcm_token
               FROM care_space_members m
               JOIN users u ON m.user_id = u.id
               JOIN user_device_tokens t ON t.user_id = u.id
               WHERE m.care_space_id = ? AND u.role IN (${rolePlaceholders})`;
  const params = [careSpaceId, ...roles];

  if (targetUserId) {
    query += ` AND u.id = ?`;
    params.push(targetUserId);
  }

  const [rows] = await pool.execute(query, params);
  return rows.map(r => r.fcm_token).filter(Boolean);
}

/**
 * Generic multicast FCM dispatcher supporting notification+data and data-only pushes
 */
async function dispatchMulticast(tokens, { title: rawTitle, body: rawBody, data: rawData = {}, channelId = 'caremind_alerts_channel_v2', sound = 'reminder_chime', dataOnly = false, isCritical = false }) {
  // Bangla messages show their numbers in Bangla digits, like the app.
  const title = withLocalDigits(rawTitle);
  const body = withLocalDigits(rawBody);
  const data = { ...rawData };
  for (const key of ['title', 'body']) if (data[key]) data[key] = withLocalDigits(String(data[key]));
  if (!tokens || tokens.length === 0) {
    return { success: false, reason: 'No registered devices' };
  }

  // Ensure all data values are strings as required by FCM
  const stringData = {};
  for (const [k, v] of Object.entries(data)) {
    if (v !== undefined && v !== null) {
      stringData[k] = String(v);
    }
  }

  const message = {
    tokens,
    data: stringData,
    android: {
      priority: 'high',
      ttl: isCritical ? 300 : 60 * 60,
    },
  };

  if (!dataOnly && title) {
    message.notification = { title, body: body || '' };
    message.android.notification = {
      channelId,
      sound,
      priority: isCritical ? 'max' : 'high',
      visibility: 'public',
      defaultVibrateTimings: true,
      defaultSound: false,
      clickAction: 'FLUTTER_NOTIFICATION_CLICK',
    };
    message.apns = {
      payload: {
        aps: {
          alert: { title, body: body || '' },
          sound: 'default',
          ...(isCritical ? { 'interruption-level': 'critical' } : {}),
        },
      },
    };
  } else {
    message.apns = {
      headers: { 'apns-priority': '10' },
      payload: {
        aps: isCritical
          ? { 'content-available': 1, sound: 'default', 'interruption-level': 'critical' }
          : { 'content-available': 1 },
      },
    };
  }

  if (!firebaseInitialized) {
    console.warn(`[Firebase Unavailable] (${stringData.type || 'PUSH'}) -> ${tokens.length} device(s) skipped (credentials missing)`);
    return { success: false, error: 'Firebase credentials not configured' };
  }

  try {
    const response = await admin.messaging().sendEachForMulticast(message);
    console.log(`[Firebase Push] (${stringData.type || 'PUSH'}) Sent: ${response.successCount} ok, ${response.failureCount} failed`);

    if (response.failureCount > 0) {
      response.responses.forEach(async (resp, idx) => {
        if (!resp.success) {
          const errCode = resp.error?.code;
          if (errCode === 'messaging/invalid-registration-token' || errCode === 'messaging/registration-token-not-registered') {
            const badToken = tokens[idx];
            await pool.execute('DELETE FROM user_device_tokens WHERE fcm_token = ?', [badToken]).catch(() => {});
          }
        }
      });
    }

    return { success: true, count: response.successCount };
  } catch (err) {
    console.error('[Firebase Dispatch Error]:', err.message);
    return { success: false, error: err.message };
  }
}

/**
 * Send High-Priority Emergency SOS Alarm to all Caregivers & Doctors in the Care Space
 */
async function sendSosAlarmToCaregivers(careSpaceId, alertData = {}) {
  try {
    const tokens = await getTokensForCareSpace(careSpaceId, ['Caregiver', 'Doctor']);
    const patientName = alertData.patientName || 'প্রবীণ সদস্য';
    const alertId = String(alertData.alertId || '');

    // Send high-priority data-only push so Android wakes our background handler in Terminated/Background
    // and triggers FLAG_INSISTENT looping siren + fullScreenIntent lockscreen alarm directly.
    return await dispatchMulticast(tokens, {
      dataOnly: true,
      isCritical: true,
      data: {
        type: 'EMERGENCY_SOS_ALARM',
        title: '🚨 জরুরি SOS অ্যালার্ম সতর্কতা!',
        body: `${patientName} সাহায্য চেয়েছেন! অবিলম্বে ব্যবস্থা নিন!`,
        alert_id: alertId,
        patient_name: patientName,
        patient_phone: String(alertData.patientPhone || ''),
        care_space_id: String(careSpaceId),
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        priority: 'high',
      },
    });
  } catch (err) {
    console.error('[Firebase SOS Dispatch Error]:', err.message);
    return { success: false, error: err.message };
  }
}

/**
 * Send Alert Push (Confusion / Sundowning / Missed Dose) to Caregivers in Care Space
 */
async function sendAlertPushToCaregivers(careSpaceId, { type = 'CAREGIVER_ALERT', title, body, data = {} }) {
  try {
    const tokens = await getTokensForCareSpace(careSpaceId, ['Caregiver', 'Doctor']);
    return await dispatchMulticast(tokens, {
      title,
      body,
      channelId: 'caremind_alerts_channel_v2',
      sound: 'reminder_chime',
      isCritical: false,
      data: {
        type,
        title,
        body,
        care_space_id: String(careSpaceId),
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        ...data,
      },
    });
  } catch (err) {
    console.error('[Firebase Alert Push Error]:', err.message);
    return { success: false, error: err.message };
  }
}

/**
 * Send silent data-only reminder sync to Elderly device(s) so AlarmManager schedules/cancels
 * even when app is in Background or Terminated state.
 */
async function sendReminderSyncToElderly(careSpaceId, elderlyId = null, payload = {}) {
  try {
    const tokens = await getTokensForCareSpace(careSpaceId, ['Elderly'], elderlyId || null);
    return await dispatchMulticast(tokens, {
      dataOnly: true,
      data: {
        type: 'SYNC_REMINDERS',
        care_space_id: String(careSpaceId),
        ...payload,
      },
    });
  } catch (err) {
    console.error('[Firebase Reminder Sync Error]:', err.message);
    return { success: false, error: err.message };
  }
}

/**
 * Send high-priority due reminder / medicine push directly to Elderly device(s)
 */
async function sendReminderDueToElderly(careSpaceId, elderlyId = null, { type = 'HEALTH_REMINDER_DUE', title, body, channelId = 'caremind_reminders_channel_v2', data = {} }) {
  try {
    const tokens = await getTokensForCareSpace(careSpaceId, ['Elderly'], elderlyId || null);
    return await dispatchMulticast(tokens, {
      title,
      body,
      channelId,
      sound: 'reminder_chime',
      isCritical: true,
      data: {
        type,
        title,
        body,
        care_space_id: String(careSpaceId),
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        ...data,
      },
    });
  } catch (err) {
    console.error('[Firebase Due Reminder Error]:', err.message);
    return { success: false, error: err.message };
  }
}

function isFirebaseInitialized() {
  return firebaseInitialized;
}

module.exports = {
  firebaseInitialized,
  isFirebaseInitialized,
  registerDeviceToken,
  sendSosAlarmToCaregivers,
  sendAlertPushToCaregivers,
  sendReminderSyncToElderly,
  sendReminderDueToElderly,
};
