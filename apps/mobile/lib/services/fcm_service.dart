import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/navigation/deep_link_resolver.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_service.dart';
import 'emergency_alarm_service.dart';
import '../api_client.dart';
import '../app_navigator.dart';
import '../screens/caregiver_alerts_screen.dart';
import '../screens/elderly_medicines_today_screen.dart';

Future<void> _handleSyncRemindersPayload(Map<String, dynamic> data) async {
  final action = data['action']?.toString() ?? 'ADD';
  if (action == 'MEDICINE_ADD') {
    final medName = data['medicine_name']?.toString() ?? 'Medicine';
    final dosage = data['dosage']?.toString() ?? '1 dose';
    try {
      final rawScheds = data['schedules'];
      final List scheds = rawScheds is String ? jsonDecode(rawScheds) : (rawScheds as List? ?? []);
      for (final s in scheds) {
        final schedId = int.tryParse('${s['schedule_id'] ?? 0}') ?? 0;
        final parsed = NotificationService.parseTimeOfDay(s['time_of_day']?.toString());
        if (schedId > 0 && parsed != null) {
          await NotificationService().scheduleMedicineReminder(
            id: 200000 + schedId,
            medicineName: medName,
            dosage: dosage,
            hour: parsed.hour,
            minute: parsed.minute,
          );
        }
      }
    } catch (_) {}
    return;
  }

  if (action == 'MEDICINE_CANCEL') {
    try {
      final rawIds = data['schedule_ids'];
      final List ids = rawIds is String ? jsonDecode(rawIds) : (rawIds as List? ?? []);
      for (final rawId in ids) {
        final schedId = int.tryParse('$rawId') ?? 0;
        if (schedId > 0) {
          await NotificationService().cancelNotification(200000 + schedId);
        }
      }
    } catch (_) {}
    return;
  }

  final remId = int.tryParse('${data['reminder_id'] ?? 0}') ?? 0;
  if (remId > 0) {
    if (action == 'CANCEL') {
      await NotificationService().cancelNotification(100000 + remId);
    } else {
      final parsed = NotificationService.parseTimeOfDay(data['time_of_day']?.toString());
      if (parsed != null) {
        await NotificationService().scheduleHealthReminder(
          reminderId: remId,
          title: data['title']?.toString() ?? 'Health Reminder',
          hour: parsed.hour,
          minute: parsed.minute,
          repeatType: data['repeat_type']?.toString() ?? 'daily',
        );
      }
    }
  }
}

({String channelId, String channelName}) _resolveAlertChannel(String type) {
  if (type == 'MEDICINE_REMINDER_DUE') {
    return (channelId: 'caremind_medicines_channel_v2', channelName: 'CareMind Medicine Reminders');
  }
  if (type == 'HEALTH_REMINDER_DUE') {
    return (channelId: 'caremind_reminders_channel_v2', channelName: 'CareMind Health Reminders');
  }
  return (channelId: 'caremind_alerts_channel_v2', channelName: 'CareMind Caregiver Alerts');
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Runs in Background & Terminated/Killed state!
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
    await NotificationService().init(requestPermissions: false);

    final data = message.data;
    final type = data['type'] ?? '';

    if (type == 'EMERGENCY_SOS_ALARM') {
      final patientName = data['patient_name'] ?? 'প্রবীণ সদস্য';
      final title = message.notification?.title ?? data['title'] ?? '🚨 জরুরি SOS অ্যালার্ম সতর্কতা!';
      final body = message.notification?.body ?? data['body'] ?? '$patientName সাহায্য চেয়েছেন! অবিলম্বে ব্যবস্থা নিন!';

      await NotificationService().showEmergencyAlarmNotification(
        id: 9991,
        title: title,
        body: body,
        data: data,
      );
      return;
    }

    if (type == 'SYNC_REMINDERS') {
      await _handleSyncRemindersPayload(data);
      return;
    }

    // If FCM already carried a `notification` block, Android OS displays it automatically
    // in Background/Terminated states. Only show a local notification for data-only pushes.
    if (message.notification == null) {
      final title = data['title'] ?? 'CareMind Alert';
      final body = data['body'] ?? 'New notification received.';
      final channel = _resolveAlertChannel(type.toString());
      await NotificationService().showInstantNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        payload: jsonEncode(data),
        channelId: channel.channelId,
        channelName: channel.channelName,
      );
    }
  } catch (e) {
    if (kDebugMode) debugPrint('[FCM Background Error]: $e');
  }
}

class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  bool _initialized = false;
  Future<void>? _initInFlight;

  /// Safe to call from several screens at once: listeners are registered exactly once
  /// (registering them twice opened every tapped notification's screen twice).
  Future<void> init([BuildContext? _]) {
    if (_initialized) return syncDeviceToken();
    return _initInFlight ??= _init().whenComplete(() => _initInFlight = null);
  }

  /// Called on logout: the device token is deleted so this phone stops receiving the
  /// previous user's alerts; the next login registers a fresh token.
  Future<void> unregisterDevice() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }

  Future<void> _init() async {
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
      _initialized = true;

      // 1. FOREGROUND handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (kDebugMode) debugPrint('[FCM Foreground]: ${message.data}');
        _handleForegroundMessage(message);
      });

      // 2. BACKGROUND -> Opened via Notification Tap
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (kDebugMode) debugPrint('[FCM Opened from Background]: ${message.data}');
        _handleNotificationNavigation(message.data);
      });

      // 3. TERMINATED / KILLED -> Launched via Notification Tap
      final initialMsg = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMsg != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationNavigation(initialMsg.data);
        });
      }

      // Also handle local notification taps (from Terminated or Foreground/Background)
      NotificationService().onNotificationTap = (payload) {
        if (payload == null || payload.isEmpty) return;
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map<String, dynamic>) {
            _handleNotificationNavigation(decoded);
          }
        } catch (_) {}
      };

      final localLaunchPayload = await NotificationService().getLaunchPayload();
      if (localLaunchPayload != null && localLaunchPayload.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          try {
            final decoded = jsonDecode(localLaunchPayload);
            if (decoded is Map<String, dynamic>) {
              _handleNotificationNavigation(decoded);
            }
          } catch (_) {}
        });
      }

      await syncDeviceToken();

      messaging.onTokenRefresh.listen((newToken) {
        _sendTokenToBackend(newToken);
      });

      _initialized = true;
    } catch (e) {
      if (kDebugMode) debugPrint('[FCM Init Error]: $e');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'] ?? '';
    final navCtx = rootNavigatorKey.currentContext;

    if (type == 'SYNC_REMINDERS') {
      _handleSyncRemindersPayload(data);
      return;
    }

    if (type == 'EMERGENCY_SOS_ALARM') {
      final alertId = int.tryParse('${data['alert_id'] ?? 0}') ?? 0;
      if (EmergencyAlarmService().isAcknowledged(alertId)) return;
      if (navCtx != null && navCtx.mounted) {
        EmergencyAlarmService().triggerAlarm(
          context: navCtx,
          alert: {
            'id': data['alert_id'] ?? 0,
            'first_name': data['patient_name'] ?? 'প্রবীণ সদস্য',
            'last_name': '',
            'patient_phone': data['patient_phone'] ?? '',
          },
          onAcknowledge: (aid) async {
            try {
              await ApiClient.post('/alerts/$aid/ack', {});
            } catch (_) {}
          },
        );
      } else {
        NotificationService().showEmergencyAlarmNotification(
          id: 9991,
          title: message.notification?.title ?? data['title'] ?? '🚨 জরুরি SOS অ্যালার্ম সতর্কতা!',
          body: message.notification?.body ?? data['body'] ?? 'সাহায্য চেয়েছেন! অবিলম্বে ব্যবস্থা নিন!',
          data: data,
        );
      }
      return;
    }

    final title = message.notification?.title ?? data['title'] ?? '🚨 CareMind Alert';
    final body = message.notification?.body ?? data['body'] ?? '';
    final channel = _resolveAlertChannel(type.toString());

    NotificationService().showInstantNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      payload: jsonEncode(data),
      channelId: channel.channelId,
      channelName: channel.channelName,
    );
  }

  void _handleNotificationNavigation(Map<String, dynamic> data, {int retry = 0}) {
    final nav = rootNavigatorKey.currentState;
    final ctx = rootNavigatorKey.currentContext;
    if (nav == null || ctx == null) {
      if (retry < 6) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _handleNotificationNavigation(data, retry: retry + 1);
        });
      }
      return;
    }

    // Types already migrated to the router: the allow-listed resolver gives the
    // full location and `go` builds the whole stack beneath it (CLAUDE.md 9C-F).
    final location = resolveNotificationLocation(data);
    if (location != null) {
      GoRouter.of(ctx).go(location);
      return;
    }

    final type = data['type']?.toString() ?? '';
    if (type == 'EMERGENCY_SOS_ALARM') {
      final alertId = int.tryParse('${data['alert_id'] ?? 0}') ?? 0;
      if (EmergencyAlarmService().isAcknowledged(alertId)) return;
      EmergencyAlarmService().triggerAlarm(
        context: ctx,
        triggerNotification: false,
        alert: {
          'id': data['alert_id'] ?? 0,
          'first_name': data['patient_name'] ?? 'প্রবীণ সদস্য',
          'last_name': '',
          'patient_phone': data['patient_phone'] ?? '',
        },
        onAcknowledge: (aid) async {
          try {
            await ApiClient.post('/alerts/$aid/ack', {});
          } catch (_) {}
        },
      );
    } else if (type == 'CONFUSION_ALERT' || type == 'MISSED_DOSE_ALERT' || type == 'CAREGIVER_ALERT') {
      nav.push(MaterialPageRoute(builder: (_) => const CaregiverAlertsScreen()));
    } else if (type == 'MEDICINE_REMINDER_DUE') {
      nav.push(MaterialPageRoute(builder: (_) => const ElderlyMedicinesTodayScreen()));
    }
  }

  Future<void> syncDeviceToken() async {
    try {
      final accessToken = await ApiClient.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;

      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        if (kDebugMode) debugPrint('[FCM Token]: $token');
        await _sendTokenToBackend(token);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[FCM GetToken Error]: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      await ApiClient.post('/alerts/device-token', {
        'fcm_token': token,
        'device_type': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      });
      if (kDebugMode) debugPrint('[FCM Token Registered with Server]');
    } catch (e) {
      if (kDebugMode) debugPrint('[FCM Token Register Failed]: $e');
    }
  }
}
