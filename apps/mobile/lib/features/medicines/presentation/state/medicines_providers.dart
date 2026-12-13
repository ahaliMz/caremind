import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/cached.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/medicines_repository_impl.dart';
import '../../domain/medicine.dart';

/// Every medicine of the care space (the caregiver's Medicine tab).
final caregiverMedicinesProvider = FutureProvider<List<Medicine>>((ref) {
  ref.watch(currentUserIdProvider);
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

class TodayDosesController extends AsyncNotifier<Cached<List<TodayDose>>> {
  final _recording = <int>{};

  @override
  Future<Cached<List<TodayDose>>> build() {
    ref.watch(currentUserIdProvider);
    return ref.read(medicinesRepositoryProvider).today();
  }

  /// Reloads; a failure keeps the list on screen.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(medicinesRepositoryProvider).today(),
    );
    if (next.hasValue || !state.hasValue) state = next;
  }

  bool isRecording(int logId) => _recording.contains(logId);

  /// Records a dose. Returns the failure so the person knows it was NOT
  /// recorded (otherwise the caregiver gets a missed-dose alert for a dose
  /// that was taken). A second tap while recording is ignored.
  Future<Failure?> record(TodayDose dose, DoseStatus status) async {
    final logId = dose.logId;
    if (logId == null || !_recording.add(logId)) return null;
    // Rebuild so the card shows its loader.
    if (state.hasValue) state = AsyncData(state.requireValue);
    try {
      await ref.read(medicinesRepositoryProvider).confirm(logId, status);
      await refresh();
      return null;
    } on Failure catch (failure) {
      return failure;
    } finally {
      _recording.remove(logId);
      if (state.hasValue) state = AsyncData(state.requireValue);
    }
  }
}
