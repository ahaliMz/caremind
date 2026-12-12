import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/navigation/deep_link_resolver.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_service.dart';
import '../api_client.dart';
import '../app_navigator.dart';
import '../features/alerts/data/device_sos_alarm.dart';
import '../features/alerts/domain/alert.dart';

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

  /// Called when an SOS push arrives in the foreground (set in bootstrap), so
  /// the alert list refreshes and the SOS dialog shows the alert.
  void Function()? onSosPush;

  /// The location of the notification that launched the app (cold start), or
  /// null. Read in bootstrap before the router exists, so the app opens there
  /// directly (CLAUDE.md 9C-F).
  Future<String?> launchLocation() async {
    try {
      await Firebase.initializeApp();
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) return resolveNotificationLocation(initial.data);
    } catch (e) {
      if (kDebugMode) debugPrint('[FCM Launch Message Error]: $e');
    }
    final local = await NotificationService().getLaunchPayload();
    if (local == null || local.isEmpty) return null;
    try {
      final decoded = jsonDecode(local);
      if (decoded is Map<String, dynamic>) {
        return resolveNotificationLocation(decoded);
      }
    } on FormatException catch (e) {
      if (kDebugMode) debugPrint('[Local Launch Payload Error]: $e');
    }
    return null;
  }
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

      // 3. TERMINATED / KILLED: handled before the router exists, see
      // launchLocation().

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

    if (type == 'SYNC_REMINDERS') {
      _handleSyncRemindersPayload(data);
      return;
    }

    if (type == 'EMERGENCY_SOS_ALARM') {
      // An alarm rings at once, like an incoming call, and the SOS dialog opens.
      final alertId = int.tryParse('${data['alert_id'] ?? 0}') ?? 0;
      final alarm = DeviceSosAlarm.instance;
      if (alertId <= 0 || alarm.isAcknowledged(alertId)) return;
      final phone = data['patient_phone']?.toString().trim() ?? '';
      alarm.start(
        CareAlert(
          id: alertId,
          kind: AlertKind.sos,
          active: true,
          patientName: data['patient_name']?.toString() ?? '',
          patientPhone: phone.isEmpty ? null : phone,
        ),
        title: message.notification?.title ?? data['title']?.toString() ?? '',
        body: message.notification?.body ?? data['body']?.toString() ?? '',
      );
      onSosPush?.call();
      _handleNotificationNavigation(data);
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

    // The allow-listed resolver gives the full location and `go` builds the
    // whole stack beneath it (CLAUDE.md 9C-F). Unknown payloads go nowhere.
    final location = resolveNotificationLocation(data);
    if (location != null) GoRouter.of(ctx).go(location);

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
