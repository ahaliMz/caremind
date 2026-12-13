import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../core/utils/clock_time.dart';
import '../../../services/notification_service.dart';
import '../domain/reminder.dart';
import '../domain/reminders_repository.dart';

final reminderAlarmsProvider = Provider<ReminderAlarms>(
  (ref) => DeviceReminderAlarms(() => ref.read(localeStateProvider).isBengali),
);

/// Health-reminder alarms on this phone, with the ids the app has always used
/// (the notification id is 100000 + reminder id; offline ones 250000+).
class DeviceReminderAlarms implements ReminderAlarms {
  DeviceReminderAlarms(this._bangla);

  final bool Function() _bangla;

  static const notificationBase = 100000;
  static const offlineBase = 250000;
  static const _offlineRange = 50000;

  @override
  Future<void> schedule({
    required int reminderId,
    required String title,
    required ClockTime time,
    required RepeatType repeat,
  }) => NotificationService().scheduleHealthReminder(
    reminderId: reminderId,
    title: title,
    hour: time.hour,
    minute: time.minute,
    repeatType: repeat.wire,
    isBn: _bangla(),
  );

  @override
  Future<void> scheduleOffline({
    required String title,
    required ClockTime time,
    required RepeatType repeat,
  }) => NotificationService().scheduleHealthReminder(
    reminderId:
        offlineBase + DateTime.now().millisecondsSinceEpoch % _offlineRange,
    title: title,
    hour: time.hour,
    minute: time.minute,
    repeatType: repeat.wire,
    isBn: _bangla(),
  );

  @override
  Future<void> cancel(int reminderId) =>
      NotificationService().cancelNotification(notificationBase + reminderId);

  @override
  Future<void> keepOnly(Set<int> reminderIds) =>
      NotificationService().syncScheduledAlarms(activeReminderIds: reminderIds);
}
