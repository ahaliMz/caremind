const admin = require('firebase-admin');
const path = require('path');
const fs = require('fs');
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
    console.log('[Firebase Admin] Successfully initialized with service account.');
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
 * Send High-Priority Emergency SOS Alarm to all Caregivers & Doctors in the Care Space
 */
async function sendSosAlarmToCaregivers(careSpaceId, alertData = {}) {
  try {
    // 1. Get all Caregiver and Doctor user IDs in this care space
    const [recipients] = await pool.execute(
      `SELECT m.user_id 
       FROM care_space_members m
       JOIN users u ON m.user_id = u.id
       WHERE m.care_space_id = ? AND u.role IN ('Caregiver', 'Doctor')`,
      [careSpaceId]
    );

    if (recipients.length === 0) {
      console.log(`[Firebase SOS] No caregivers found for care space ${careSpaceId}`);
      return { success: false, reason: 'No caregivers found' };
    }

    const userIds = recipients.map(r => r.user_id);
    const placeholders = userIds.map(() => '?').join(',');

    // 2. Fetch device FCM tokens for those users
    const [tokenRows] = await pool.execute(
      `SELECT user_id, fcm_token FROM user_device_tokens WHERE user_id IN (${placeholders})`,
      userIds
    );

    if (tokenRows.length === 0) {
      console.log(`[Firebase SOS] No device tokens registered yet for caregivers in care space ${careSpaceId}`);
      return { success: false, reason: 'No registered devices' };
    }

    const tokens = tokenRows.map(r => r.fcm_token);
    const patientName = alertData.patientName || 'প্রবীণ সদস্য';
    const alertId = String(alertData.alertId || '');

    const title = '🚨 জরুরি SOS অ্যালার্ম সতর্কতা!';
    const body = `${patientName} সাহায্য চেয়েছেন! অবিলম্বে ব্যবস্থা নিন!`;

    // 3. Build High-Priority Emergency Full-Screen Intent Payload
    const message = {
      tokens: tokens,
      notification: {
        title: title,
        body: body,
      },
      data: {
        type: 'EMERGENCY_SOS_ALARM',
        alert_id: alertId,
        patient_name: patientName,
        care_space_id: String(careSpaceId),
        click_action: 'FLUTTER_NOTIFICATION_CLICK',
        priority: 'high',
      },
      android: {
        priority: 'high',
        ttl: 60 * 60, // 1 hour
        notification: {
          channelId: 'caremind_emergency_channel',
          sound: 'default',
          priority: 'max',
          visibility: 'public',
          defaultVibrateTimings: true,
          defaultSound: true,
          clickAction: 'FLUTTER_NOTIFICATION_CLICK',
        },
      },
      apns: {
        payload: {
          aps: {
            alert: {
              title: title,
              body: body,
            },
            sound: 'default',
            'interruption-level': 'critical',
          },
        },
      },
    };

    if (firebaseInitialized) {
      const response = await admin.messaging().sendEachForMulticast(message);
      console.log(`[Firebase SOS] Sent: ${response.successCount} success, ${response.failureCount} failed`);

      // Clean up invalid or expired tokens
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
    } else {
      console.log('[Firebase SOS Mock] Mock notification dispatched to tokens:', tokens.length);
      return { success: true, mock: true };
    }
  } catch (err) {
    console.error('[Firebase SOS Dispatch Error]:', err.message);
    return { success: false, error: err.message };
  }
}

module.exports = {
  firebaseInitialized,
  registerDeviceToken,
  sendSosAlarmToCaregivers,
};
