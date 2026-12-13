import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:caremind_device/caremind_device.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../logger/app_logger.dart';
import 'alarm_ids.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  void Function(String? payload)? onNotificationTap;

  Future<void> init({
    void Function(String? payload)? onTap,
    bool requestPermissions = true,
  }) async {
    if (onTap != null) {
      onNotificationTap = onTap;
    }
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      _configureLocalTimeZone();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          onNotificationTap?.call(response.payload);
        },
      );

      final androidPlatform = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlatform != null) {
        await _createChannels(androidPlatform);
        if (requestPermissions) {
          try {
            await androidPlatform.requestNotificationsPermission();
          } on Object catch (e) {
            AppLogger.warn('Notification permission request failed', e);
          }
          try {
            final canExact = await androidPlatform
                .canScheduleExactNotifications();
            if (canExact != true) {
              await androidPlatform.requestExactAlarmsPermission();
            }
          } on Object catch (e) {
            AppLogger.warn('Exact alarm permission failed', e);
          }
          try {
            await androidPlatform.requestFullScreenIntentPermission();
          } on Object catch (e) {
            AppLogger.warn('Full-screen intent permission failed', e);
          }
        }
      }

      _initialized = true;
    } catch (e) {
      AppLogger.warn('NotificationService Init Error', e);
    }
  }

  /// Ensures tz.local matches the device's actual timezone offset (e.g., Asia/Dhaka +06:00)
  void _configureLocalTimeZone() {
    try {
      final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
      if (offsetMs == 6 * 3600 * 1000 &&
          tz.timeZoneDatabase.locations.containsKey('Asia/Dhaka')) {
        tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
        return;
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.timeZone(nowMs).offset == offsetMs) {
          tz.setLocalLocation(loc);
          return;
        }
      }
    } on Object catch (e) {
      AppLogger.warn('Time zone setup failed', e);
    }
  }

  /// Explicitly register all high-priority channels on Android 8+
  /// so Background/Terminated FCM & scheduled alarms always ring loudly.
  Future<void> _createChannels(
    AndroidFlutterLocalNotificationsPlugin androidPlatform,
  ) async {
    final Int64List sosVib = Int64List.fromList(<int>[
      0,
      600,
      250,
      600,
      250,
      800,
    ]);
    final Int64List remVib = Int64List.fromList(<int>[0, 350, 200, 350]);

    final emergencyChannel = AndroidNotificationChannel(
      'caremind_emergency_alarm_v2',
      'CareMind Emergency & SOS Alarm',
      description:
          'Critical SOS emergency alarms that ring loudly even when screen is locked or app is closed',
      importance: Importance.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('sos_alarm'),
      enableVibration: true,
      vibrationPattern: sosVib,
      enableLights: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    final medicineChannel = AndroidNotificationChannel(
      'caremind_medicines_channel_v2',
      'CareMind Medicine Reminders',
      description: 'Timely alarm reminders for scheduled medicines',
      importance: Importance.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('reminder_chime'),
      enableVibration: true,
      vibrationPattern: remVib,
      enableLights: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    final reminderChannel = AndroidNotificationChannel(
      'caremind_reminders_channel_v2',
      'CareMind Health Reminders',
      description: 'Daily and scheduled health care reminders',
      importance: Importance.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('reminder_chime'),
      enableVibration: true,
      vibrationPattern: remVib,
      enableLights: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    final alertsChannel = AndroidNotificationChannel(
      'caremind_alerts_channel_v2',
      'CareMind Caregiver Alerts',
      description: 'Missed medication and confusion alerts for caregivers',
      importance: Importance.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('reminder_chime'),
      enableVibration: true,
      vibrationPattern: remVib,
    );

    try {
      await androidPlatform.createNotificationChannel(emergencyChannel);
      await androidPlatform.createNotificationChannel(
        AndroidNotificationChannel(
          _sosVibrateChannelId,
          'CareMind SOS Alarm (silent / vibrate mode)',
          description:
              'Used for SOS alarms while the phone is on silent or vibrate: no sound, the phone vibrates until the alarm is acknowledged',
          importance: Importance.max,
          playSound: false,
          enableVibration: false,
          enableLights: true,
        ),
      );
      await androidPlatform.createNotificationChannel(medicineChannel);
      await androidPlatform.createNotificationChannel(reminderChannel);
      await androidPlatform.createNotificationChannel(alertsChannel);
    } on Object catch (e) {
      AppLogger.warn('Notification channel setup failed', e);
    }
  }

  Future<String?> getLaunchPayload() async {
    try {
      final details = await _notificationsPlugin
          .getNotificationAppLaunchDetails();
      if (details != null && details.didNotificationLaunchApp) {
        return details.notificationResponse?.payload;
      }
    } on Object catch (e) {
      AppLogger.warn('Launch payload read failed', e);
    }
    return null;
  }

  /// Show an instant high-priority notification (Foreground, Background, Terminated)
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = 'caremind_alerts_channel_v2',
    String channelName = 'CareMind Caregiver Alerts',
  }) async {
    try {
      if (!_initialized) await init(requestPermissions: false);
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: 'Urgent notifications from CareMind',
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound('reminder_chime'),
            enableVibration: true,
            visibility: NotificationVisibility.public,
          );

      final NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      );

      await _notificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: platformDetails,
        payload: payload,
      );
    } on Object catch (e) {
      AppLogger.warn('Instant notification failed', e);
    }
  }

  static const String _sosVibrateChannelId = 'caremind_sos_vibrate_v1';

  /// Show full-screen insistent SOS Alarm notification (wakes locked screen & rings persistently)
  ///
  /// Follows the caregiver phone's ring mode:
  /// - normal: siren sound (alarm stream) + vibration
  /// - vibrate / silent: no sound; an alarm-type vibration repeats until the alarm is
  ///   acknowledged ([EmergencyAlarmService.stopAlarm]) or 5 minutes pass.
  Future<void> showEmergencyAlarmNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      if (!_initialized) await init(requestPermissions: false);
      final mode = await CaremindDevice.ringerMode();
      // Unknown (e.g. platform error) is treated as normal: an emergency must never be
      // silenced by mistake.
      final quiet = mode == RingerMode.vibrate || mode == RingerMode.silent;
      if (quiet) {
        await _showQuietEmergencyNotification(
          id: id,
          title: title,
          body: body,
          data: data,
        );
        await CaremindDevice.startAlarmVibration();
        return;
      }
      final Int32List insistentFlag = Int32List.fromList(<int>[
        4,
      ]); // FLAG_INSISTENT
      final Int64List sosVib = Int64List.fromList(<int>[
        0,
        600,
        250,
        600,
        250,
        800,
      ]);

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'caremind_emergency_alarm_v2',
            'CareMind Emergency & SOS Alarm',
            channelDescription: 'Critical SOS emergency alarms',
            importance: Importance.max,
            priority: Priority.max,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            visibility: NotificationVisibility.public,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound('sos_alarm'),
            enableVibration: true,
            vibrationPattern: sosVib,
            enableLights: true,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            additionalFlags: insistentFlag,
          );

      final NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.critical,
        ),
      );

      await _notificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: platformDetails,
        payload: data != null ? jsonEncode(data) : null,
      );
    } catch (e) {
      AppLogger.warn('Emergency Notification Error', e);
    }
  }

  /// Parses "09:30", "09:30 AM", "9:30 PM", "21:15" into (hour, minute)
  static ({int hour, int minute})? parseTimeOfDay(String? raw) {
    if (raw == null) return null;
    final str = raw.trim().toUpperCase();
    final match = RegExp(r'^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$').firstMatch(str);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1)!) ?? 0;
    final minute = int.tryParse(match.group(2)!) ?? 0;
    final ampm = match.group(3);

    if (ampm == 'PM' && hour < 12) hour += 12;
    if (ampm == 'AM' && hour == 12) hour = 0;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

    return (hour: hour, minute: minute);
  }

  /// Schedules a zoned alarm with reliable fallback (alarmClock -> exactAllowWhileIdle -> inexactAllowWhileIdle)
  Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    final modes = [
      AndroidScheduleMode.alarmClock,
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ];

    for (final mode in modes) {
      try {
        await _notificationsPlugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: mode,
          matchDateTimeComponents: matchDateTimeComponents,
          payload: payload,
        );
        return;
      } catch (e) {
        AppLogger.warn('Schedule mode $mode failed for id=$id', e);
      }
    }
  }

  /// Schedule a medicine reminder that works in Foreground, Background, and Terminated/Killed states
  /// [id] comes from [AlarmIds]; [scheduleId] (null for a medicine saved
  /// offline) lets a tap open today's dose of that schedule.
  Future<void> scheduleMedicineReminder({
    required int id,
    int? scheduleId,
    required String medicineName,
    required String dosage,
    required int hour,
    required int minute,
    bool isBn = true,
  }) async {
    try {
      if (!_initialized) await init();

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'caremind_medicines_channel_v2',
            'CareMind Medicine Reminders',
            channelDescription:
                'Timely alarm reminders for scheduled medicines',
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            sound: RawResourceAndroidNotificationSound('reminder_chime'),
            enableVibration: true,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            visibility: NotificationVisibility.public,
          );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      );

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _zonedScheduleWithFallback(
        id: id,
        title: isBn
            ? '💊 ওষুধ খাবার সময়: $medicineName'
            : '💊 Medicine Time: $medicineName',
        body: isBn
            ? 'দয়া করে আপনার নির্ধারিত মাত্রা ($dosage) গ্রহণ করুন।'
            : 'Please take your scheduled dose: $dosage.',
        scheduledDate: scheduled,
        details: platformDetails,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: jsonEncode({
          'type': 'MEDICINE_REMINDER_DUE',
          'schedule_id': ?scheduleId,
        }),
      );
    } catch (e) {
      AppLogger.warn('Schedule Medicine Error', e);
    }
  }

  /// Schedule a Care Space Health Reminder (daily / weekly / once) on Android AlarmManager
  /// [reminderId] is the server's id (null for one saved offline, which then
  /// needs [notificationId] from [AlarmIds.reminderOffline]).
  Future<void> scheduleHealthReminder({
    int? reminderId,
    int? notificationId,
    required String title,
    required int hour,
    required int minute,
    String repeatType = 'daily',
    bool isBn = true,

    /// For weekly reminders: the weekday (DateTime.monday..sunday) they repeat on.
    /// The server anchors weekly reminders to the day they were created.
    int? weekday,
  }) async {
    try {
      if (!_initialized) await init();

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'caremind_reminders_channel_v2',
            'CareMind Health Reminders',
            channelDescription: 'Daily and scheduled health care reminders',
            importance: Importance.max,
            priority: Priority.max,
            playSound: true,
            sound: RawResourceAndroidNotificationSound('reminder_chime'),
            enableVibration: true,
            fullScreenIntent: true,
            category: AndroidNotificationCategory.alarm,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            visibility: NotificationVisibility.public,
          );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      );

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      if (repeatType == 'weekly' && weekday != null) {
        // First occurrence must already fall on the right weekday; otherwise a weekly
        // reminder rang on "tomorrow's" weekday (and was re-armed almost daily).
        while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
      }

      DateTimeComponents? matchComponents;
      if (repeatType == 'daily') {
        matchComponents = DateTimeComponents.time;
      } else if (repeatType == 'weekly') {
        matchComponents = DateTimeComponents.dayOfWeekAndTime;
      } else {
        matchComponents = null;
      }

      await _zonedScheduleWithFallback(
        id: notificationId ?? AlarmIds.reminder(reminderId ?? 0),
        title: isBn ? '⏰ স্বাস্থ্য রিমাইন্ডার' : '⏰ Health Reminder',
        body: title,
        scheduledDate: scheduled,
        details: platformDetails,
        matchDateTimeComponents: matchComponents,
        payload: jsonEncode({
          'type': 'HEALTH_REMINDER_DUE',
          'reminder_id': ?reminderId,
        }),
      );
    } catch (e) {
      AppLogger.warn('Schedule Health Reminder Error', e);
    }
  }

  /// SOS notification for silent / vibrate mode: same full-screen alarm UI, no sound.
  /// The vibration is driven natively (CaremindDevice) because notification vibration is
  /// muted in silent mode.
  Future<void> _showQuietEmergencyNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          _sosVibrateChannelId,
          'CareMind SOS Alarm (silent / vibrate mode)',
          channelDescription:
              'SOS alarms while the phone is on silent or vibrate',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
          playSound: false,
          enableVibration: false,
          enableLights: true,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
        );
    await _notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: data != null ? jsonEncode(data) : null,
    );
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _notificationsPlugin.cancel(id: id);
    } on Object catch (e) {
      AppLogger.warn('Cancel notification failed', e);
    }
  }

  /// Cancels alarms that should no longer ring: those of the given kind
  /// whose schedule or reminder is gone, alarms of things saved offline once
  /// they are on the server ([dropOffline]), and every alarm of the old id
  /// scheme (they were scheduled again under [AlarmIds] just before).
  Future<void> keepAlarms({
    Set<int>? medicineSchedules,
    Set<int>? reminders,
    bool dropOffline = false,
  }) async {
    try {
      if (!_initialized) await init(requestPermissions: false);
      final keepMedicines = medicineSchedules?.map(AlarmIds.medicine).toSet();
      final keepReminders = reminders?.map(AlarmIds.reminder).toSet();
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      for (final req in pending) {
        final id = req.id;
        final stale =
            AlarmIds.isLegacy(id) ||
            (keepMedicines != null &&
                ((AlarmIds.isMedicine(id) && !keepMedicines.contains(id)) ||
                    (dropOffline && AlarmIds.isMedicineOffline(id)))) ||
            (keepReminders != null &&
                ((AlarmIds.isReminder(id) && !keepReminders.contains(id)) ||
                    (dropOffline && AlarmIds.isReminderOffline(id))));
        if (stale) await cancelNotification(id);
      }
    } on Object catch (e) {
      AppLogger.warn('Alarm sync failed', e);
    }
  }

  /// Cancel all scheduled reminders
  Future<void> cancelAll() async {
    try {
      await _notificationsPlugin.cancelAll();
    } on Object catch (e) {
      AppLogger.warn('Cancel all notifications failed', e);
    }
  }
}
