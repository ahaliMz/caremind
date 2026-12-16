import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/cached.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/device_medicine_alarms.dart';
import '../../data/medicines_repository_impl.dart';
import '../../domain/medicine.dart';

/// Every medicine of the care space (the caregiver's Medicine tab).
final caregiverMedicinesProvider = FutureProvider<List<Medicine>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(medicinesRepositoryProvider).medicines();
});

/// One medicine of the caregiver's list, null when it no longer exists.
final caregiverMedicineProvider = Provider.family<AsyncValue<Medicine?>, int>(
  (ref, id) => ref
      .watch(caregiverMedicinesProvider)
      .whenData((list) => list.where((m) => m.id == id).firstOrNull),
);

/// The elderly person's doses for today, offline-first.
final todayDosesProvider =
    AsyncNotifierProvider<TodayDosesController, Cached<List<TodayDose>>>(
      TodayDosesController.new,
    );

/// One dose of today by its log id, null when it is not on today's list.
final todayDoseProvider = Provider.family<AsyncValue<TodayDose?>, int>(
  (ref, logId) => ref
      .watch(todayDosesProvider)
      .whenData((c) => c.value.where((d) => d.logId == logId).firstOrNull),
);

/// Today's dose of a schedule (the first one still to take, if several),
/// null when that schedule has no dose today.
final todayDoseForScheduleProvider =
    Provider.family<AsyncValue<TodayDose?>, int>(
      (ref, scheduleId) => ref.watch(todayDosesProvider).whenData((c) {
        final doses = c.value.where((d) => d.scheduleId == scheduleId);
        return doses.where((d) => d.status == DoseStatus.pending).firstOrNull ??
            doses.firstOrNull;
      }),
    );

class TodayDosesController extends AsyncNotifier<Cached<List<TodayDose>>> {
  final _recording = <int>{};

  @override
  Future<Cached<List<TodayDose>>> build() async {
    ref.watch(sessionScopeProvider);
    final today = await ref.read(medicinesRepositoryProvider).today();
    unawaited(_syncAlarms(today));
    return today;
  }

  /// Reloads; a failure keeps the list on screen.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(medicinesRepositoryProvider).today(),
    );
    if (next.hasValue || !state.hasValue) state = next;
    if (next case AsyncData(:final value)) unawaited(_syncAlarms(value));
  }

  /// Every pending dose rings on this phone, including medicines a caregiver
  /// added from their own phone. Alarms of removed schedules are cancelled,
  /// but only when the list came from the server.
  ///
  /// Only while the elderly person this list belongs to is signed in: signing
  /// out rebuilds this list from the cache, and its alarms must not come back
  /// after sign-out has cancelled them.
  Future<void> _syncAlarms(Cached<List<TodayDose>> today) async {
    final user = ref.read(currentUserProvider);
    if (user == null || user.role != UserRole.elderly) return;
    bool stillSignedIn() => ref.read(currentUserProvider)?.id == user.id;
    final alarms = ref.read(medicineAlarmsProvider);
    for (final dose in today.value) {
      if (!stillSignedIn()) return;
      if (dose case TodayDose(
        status: DoseStatus.pending,
        scheduleId: final id?,
        time: final time?,
      )) {
        await alarms.schedule(
          scheduleId: id,
          name: dose.name,
          dosage: dose.dosage,
          time: time,
        );
      }
    }
    if (!today.fromCache && stillSignedIn()) {
      await alarms.keepOnly(
        {
          for (final dose in today.value)
            if (dose.scheduleId case final id?) id,
        },
        dropOffline: !today.value.any(
          (d) => d.status == DoseStatus.waitingToSync,
        ),
      );
    }
  }

  bool isRecording(int logId) => _recording.contains(logId);

  /// Records a dose. Null when it could NOT be recorded, so the person is told
  /// (otherwise the caregiver gets a missed-dose alert for a dose that was
  /// taken). A second tap while recording is ignored.
  Future<DoseRecording?> record(TodayDose dose, DoseStatus status) async {
    final logId = dose.logId;
    if (logId == null || !_recording.add(logId)) return null;
    // Rebuild so the card shows its loader.
    if (state.hasValue) state = AsyncData(state.requireValue);
    try {
      final recording = await ref
          .read(medicinesRepositoryProvider)
          .confirm(logId, status);
      await refresh();
      return recording;
    } on Failure {
      return null;
    } finally {
      _recording.remove(logId);
      if (state.hasValue) state = AsyncData(state.requireValue);
    }
  }
}
