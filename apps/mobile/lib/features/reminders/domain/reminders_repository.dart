import '../../../core/utils/cached.dart';
import '../../../core/utils/clock_time.dart';
import 'reminder.dart';

/// Health reminders. Every method throws a `Failure` on error.
abstract interface class RemindersRepository {
  /// Active reminders, offline-first: the saved copy when the server cannot
  /// be reached, with reminders added offline first.
  Future<Cached<List<HealthReminder>>> reminders();

  Future<AddReminderResult> add(ReminderDraft draft, {bool queueOffline});

  Future<void> update(int id, ReminderDraft draft);

  Future<void> delete(int id);
}

/// The elderly phone's reminder alarms.
abstract interface class ReminderAlarms {
  Future<void> schedule({
    required int reminderId,
    required String title,
    required ClockTime time,
    required RepeatType repeat,
  });

  /// An alarm for a reminder added offline (no id yet).
  Future<void> scheduleOffline({
    required String title,
    required ClockTime time,
    required RepeatType repeat,
  });

  Future<void> cancel(int reminderId);

  /// Cancels the alarms of reminders that are no longer active, and those of
  /// reminders added offline once nothing is waiting to sync ([dropOffline]).
  Future<void> keepOnly(Set<int> reminderIds, {bool dropOffline = false});
}
