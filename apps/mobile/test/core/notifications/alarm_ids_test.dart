import 'package:caremind/core/notifications/alarm_ids.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every kind of alarm stays in its own range, even for large ids', () {
    for (final id in [1, 21, 99999, 100000, 150001, 2000001, 389999999]) {
      final medicine = AlarmIds.medicine(id);
      final reminder = AlarmIds.reminder(id);
      expect(AlarmIds.isMedicine(medicine), isTrue, reason: 'medicine $id');
      expect(AlarmIds.isReminder(medicine), isFalse, reason: 'medicine $id');
      expect(AlarmIds.isReminder(reminder), isTrue, reason: 'reminder $id');
      expect(AlarmIds.isMedicine(reminder), isFalse, reason: 'reminder $id');
      expect(AlarmIds.isLegacy(medicine), isFalse);
      expect(AlarmIds.isLegacy(reminder), isFalse);
    }
    final now = DateTime(2026, 12, 13, 22, 43);
    expect(AlarmIds.isMedicineOffline(AlarmIds.medicineOffline(now)), isTrue);
    expect(AlarmIds.isReminderOffline(AlarmIds.reminderOffline(now)), isTrue);
    expect(AlarmIds.isMedicine(AlarmIds.medicineOffline(now)), isFalse);
    expect(AlarmIds.isReminder(AlarmIds.reminderOffline(now)), isFalse);
  });

  test('alarms of the old scheme are recognised, other notifications not', () {
    expect(AlarmIds.isLegacy(100000 + 150001), isTrue);
    expect(AlarmIds.isLegacy(200000 + 21), isTrue);
    expect(AlarmIds.isLegacy(300000 + 5), isTrue);
    // The SOS alarm and instant notifications (epoch seconds) are untouched.
    for (final id in [999, 9991, 1765650000]) {
      expect(AlarmIds.isLegacy(id), isFalse);
      expect(AlarmIds.isMedicine(id), isFalse);
      expect(AlarmIds.isReminder(id), isFalse);
      expect(AlarmIds.isMedicineOffline(id), isFalse);
      expect(AlarmIds.isReminderOffline(id), isFalse);
    }
  });
}
