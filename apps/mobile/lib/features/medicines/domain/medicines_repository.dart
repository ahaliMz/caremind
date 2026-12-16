import 'medicine.dart';
import '../../../core/utils/cached.dart';

/// Medicines and today's doses. Every method throws a `Failure` on error.
abstract interface class MedicinesRepository {
  /// Every medicine of the care space (the caregiver's list).
  Future<List<Medicine>> medicines();

  /// Today's doses, offline-first: the saved copy when the server cannot be
  /// reached, with medicines added offline shown as waiting to sync.
  Future<Cached<List<TodayDose>>> today({int? elderlyId});

  /// Saves a medicine; offline (elderly app), it is queued instead.
  Future<AddMedicineResult> add(MedicineDraft draft, {bool queueOffline});

  Future<void> update(int medicineId, MedicineDraft draft, {int? scheduleId});

  Future<void> delete(int medicineId);

  /// Records a dose as taken, taken late or skipped. Offline it is kept on the
  /// phone and shown as recorded, so nobody takes it a second time.
  Future<DoseRecording> confirm(int logId, DoseStatus status);
}

/// The elderly phone's medicine alarms.
abstract interface class MedicineAlarms {
  Future<void> schedule({
    required int scheduleId,
    required String name,
    required String dosage,
    required ClockTime time,
  });

  /// An alarm for a medicine added offline (no schedule id yet).
  Future<void> scheduleOffline({
    required String name,
    required String dosage,
    required ClockTime time,
  });

  Future<void> cancel(int scheduleId);

  /// Cancels the alarms of schedules that are no longer active, and those of
  /// medicines added offline once nothing is waiting to sync ([dropOffline]).
  Future<void> keepOnly(Set<int> scheduleIds, {bool dropOffline = false});
}
