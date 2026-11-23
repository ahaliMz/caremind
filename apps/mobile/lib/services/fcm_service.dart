import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_service.dart';
import 'emergency_alarm_service.dart';
import '../api_client.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Wakes up device and triggers instant high priority siren notification
  // even when app is closed / killed or phone is locked!
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
    await NotificationService().init();

    final data = message.data;
    final isSos = data['type'] == 'EMERGENCY_SOS_ALARM';
    final patientName = data['patient_name'] ?? 'প্রবীণ সদস্য';

    final title = message.notification?.title ?? (isSos ? '🚨 জরুরি SOS অ্যালার্ম সতর্কতা!' : 'CareMind Alert');
    final body = message.notification?.body ?? (isSos ? '$patientName সাহায্য চেয়েছেন! অবিলম্বে ব্যবস্থা নিন!' : 'New alert received.');

    await NotificationService().showInstantNotification(
      id: 9991,
      title: title,
      body: body,
      payload: message.data.toString(),
    );
  } catch (e) {
    debugPrint('[FCM Background Error]: $e');
  }
}

class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  bool _initialized = false;

  Future<void> init(BuildContext? context) async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp();

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        announcement: true,
        badge: true,
        carPlay: false,
        criticalAlert: true,
        provisional: false,
        sound: true,
      );

      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('[FCM Foreground]: ${message.data}');
        final isSos = message.data['type'] == 'EMERGENCY_SOS_ALARM';
        if (isSos && context != null) {
          EmergencyAlarmService().triggerAlarm(
            context: context,
            alert: {
              'id': message.data['alert_id'] ?? 0,
              'first_name': message.data['patient_name'] ?? 'প্রবীণ সদস্য',
              'last_name': '',
            },
            onAcknowledge: (alertId) async {
              try {
                await ApiClient.post('/alerts/$alertId/ack', {});
              } catch (_) {}
            },
          );
        } else {
          final title = message.notification?.title ?? message.data['title'] ?? '🚨 জরুরি সতর্কতা!';
          final body = message.notification?.body ?? message.data['body'] ?? '';
          NotificationService().showInstantNotification(
            id: 9992,
            title: title,
            body: body,
          );
        }
      });

      await syncDeviceToken();

      messaging.onTokenRefresh.listen((newToken) {
        _sendTokenToBackend(newToken);
      });

      _initialized = true;
    } catch (e) {
      debugPrint('[FCM Init Error]: $e');
    }
  }

  Future<void> syncDeviceToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        debugPrint('[FCM Token]: $token');
        await _sendTokenToBackend(token);
      }
    } catch (e) {
      debugPrint('[FCM GetToken Error]: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      await ApiClient.post('/alerts/device-token', {
        'fcm_token': token,
        'device_type': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      });
      debugPrint('[FCM Token Registered with Server]');
    } catch (e) {
      debugPrint('[FCM Token Register Failed]: $e');
    }
  }
}
