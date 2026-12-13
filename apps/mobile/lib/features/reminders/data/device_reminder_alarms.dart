import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../core/utils/clock_time.dart';
import '../../../core/notifications/alarm_ids.dart';
import '../../../core/notifications/notification_service.dart';
import '../domain/reminder.dart';
import '../domain/reminders_repository.dart';

final reminderAlarmsProvider = Provider<ReminderAlarms>(
  (ref) => DeviceReminderAlarms(() => ref.read(isBanglaProvider)),
);

/// Health-reminder alarms on this phone, with ids from [AlarmIds].
class DeviceReminderAlarms implements ReminderAlarms {
  DeviceReminderAlarms(this._bangla);

  final bool Function() _bangla;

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
    notificationId: AlarmIds.reminderOffline(DateTime.now()),
    title: title,
    hour: time.hour,
    minute: time.minute,
    repeatType: repeat.wire,
    isBn: _bangla(),
  );

  @override
  Future<void> cancel(int reminderId) =>
      NotificationService().cancelNotification(AlarmIds.reminder(reminderId));

  @override
  Future<void> keepOnly(Set<int> reminderIds, {bool dropOffline = false}) =>
      NotificationService().keepAlarms(
        reminders: reminderIds,
        dropOffline: dropOffline,
      );
}
