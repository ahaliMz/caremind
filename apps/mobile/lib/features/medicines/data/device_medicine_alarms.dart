import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../services/notification_service.dart';
import '../domain/medicine.dart';
import '../domain/medicines_repository.dart';

final medicineAlarmsProvider = Provider<MedicineAlarms>(
  (ref) => DeviceMedicineAlarms(() => ref.read(localeStateProvider).isBengali),
);

/// Medicine alarms on this phone. Ids are 200000 + schedule id everywhere in
/// the app (sync, push, cancel); alarms for medicines added offline use their
/// own 300000+ range so the stale-alarm clean-up never cancels them.
class DeviceMedicineAlarms implements MedicineAlarms {
  DeviceMedicineAlarms(this._bangla);

  final bool Function() _bangla;

  static const scheduledBase = 200000;
  static const offlineBase = 300000;
  static const _offlineRange = 50000;

  @override
  Future<void> schedule({
    required int scheduleId,
    required String name,
    required String dosage,
    required ClockTime time,
  }) => NotificationService().scheduleMedicineReminder(
    id: scheduledBase + scheduleId,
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
    id: offlineBase + DateTime.now().millisecondsSinceEpoch % _offlineRange,
    medicineName: name,
    dosage: dosage,
    hour: time.hour,
    minute: time.minute,
    isBn: _bangla(),
  );

  @override
  Future<void> cancel(int scheduleId) =>
      NotificationService().cancelNotification(scheduledBase + scheduleId);

  @override
  Future<void> keepOnly(Set<int> scheduleIds) => NotificationService()
      .syncScheduledAlarms(activeMedicineScheduleIds: scheduleIds);
}
