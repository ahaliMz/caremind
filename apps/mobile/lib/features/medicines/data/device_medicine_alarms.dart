import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../core/notifications/alarm_ids.dart';
import '../../../core/notifications/notification_service.dart';
import '../domain/medicine.dart';
import '../domain/medicines_repository.dart';

final medicineAlarmsProvider = Provider<MedicineAlarms>(
  (ref) => DeviceMedicineAlarms(() => ref.read(isBanglaProvider)),
);

/// Medicine alarms on this phone, with ids from [AlarmIds].
class DeviceMedicineAlarms implements MedicineAlarms {
  DeviceMedicineAlarms(this._bangla);

  final bool Function() _bangla;

  @override
  Future<void> schedule({
    required int scheduleId,
    required String name,
    required String dosage,
    required ClockTime time,
  }) => NotificationService().scheduleMedicineReminder(
    id: AlarmIds.medicine(scheduleId),
    scheduleId: scheduleId,
    medicineName: name,
    dosage: dosage,
    hour: time.hour,
    minute: time.minute,
    isBn: _bangla(),
  );

  @override
  Future<void> scheduleOffline({
    required String name,
    required String dosage,
    required ClockTime time,
  }) => NotificationService().scheduleMedicineReminder(
    id: AlarmIds.medicineOffline(DateTime.now()),
    medicineName: name,
    dosage: dosage,
    hour: time.hour,
    minute: time.minute,
    isBn: _bangla(),
  );

  @override
  Future<void> cancel(int scheduleId) =>
      NotificationService().cancelNotification(AlarmIds.medicine(scheduleId));

  @override
  Future<void> keepOnly(Set<int> scheduleIds, {bool dropOffline = false}) =>
      NotificationService().keepAlarms(
        medicineSchedules: scheduleIds,
        dropOffline: dropOffline,
      );
}
