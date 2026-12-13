import '../../../core/navigation/app_paths.dart';
import 'state/reminders_providers.dart';

/// The reminder locations of each role, so one page serves both.
extension ReminderOwnerPaths on ReminderOwner {
  String get list => switch (this) {
    ReminderOwner.caregiver => AppPaths.caregiverRemindersRoot,
    ReminderOwner.elderly => AppPaths.elderlyReminders,
  };

  String get add => switch (this) {
    ReminderOwner.caregiver => AppPaths.caregiverReminderNew,
    ReminderOwner.elderly => AppPaths.elderlyReminderNew,
  };

  String edit(int id) => switch (this) {
    ReminderOwner.caregiver => AppPaths.caregiverReminderEdit(id),
    ReminderOwner.elderly => AppPaths.elderlyReminderEdit(id),
  };

  String delete(int id) => switch (this) {
    ReminderOwner.caregiver => AppPaths.caregiverReminderDelete(id),
    ReminderOwner.elderly => AppPaths.elderlyReminderDelete(id),
  };
}
