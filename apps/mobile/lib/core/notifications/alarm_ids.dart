/// Notification ids of the alarms this phone schedules. Every kind has its own
/// range, wide enough for any database id, so the clean-up of one kind never
/// touches another (the old scheme, 100000 + id and 200000 + id, overlapped
/// as soon as ids passed 100000).
abstract final class AlarmIds {
  static const _span = 390000000;
  static const _offlineSpan = 100000000;

  static const _medicine = 10000000;
  static const _medicineOffline = 400000000;
  static const _reminder = 500000000;
  static const _reminderOffline = 890000000;
  static const _end = 990000000;

  /// Ids of the scheme used before 2026-12-13; cleared and rescheduled.
  static const _legacyStart = 100000;
  static const _legacyEnd = _medicine;

  static int medicine(int scheduleId) => _medicine + scheduleId % _span;

  static int reminder(int reminderId) => _reminder + reminderId % _span;

  /// A new id for an alarm of something saved offline (no server id yet).
  static int medicineOffline(DateTime now) =>
      _medicineOffline + now.millisecondsSinceEpoch % _offlineSpan;

  static int reminderOffline(DateTime now) =>
      _reminderOffline + now.millisecondsSinceEpoch % _offlineSpan;

  static bool isMedicine(int id) => id >= _medicine && id < _medicineOffline;

  static bool isMedicineOffline(int id) =>
      id >= _medicineOffline && id < _reminder;

  static bool isReminder(int id) => id >= _reminder && id < _reminderOffline;

  static bool isReminderOffline(int id) => id >= _reminderOffline && id < _end;

  static bool isLegacy(int id) => id >= _legacyStart && id < _legacyEnd;
}
