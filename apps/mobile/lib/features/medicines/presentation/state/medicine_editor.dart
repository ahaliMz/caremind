import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../data/device_medicine_alarms.dart';
import '../../data/medicines_repository_impl.dart';
import '../../domain/medicine.dart';
import 'medicines_providers.dart';

/// Why a medicine form cannot be saved yet.
enum MedicineProblem { missingName, missingPerson }

/// A medicine form's submit state.
class MedicineFormState {
  const MedicineFormState({
    this.submitting = false,
    this.problem,
    this.failure,
  });

  final bool submitting;
  final MedicineProblem? problem;
  final Failure? failure;

  static const idle = MedicineFormState();
  static const busy = MedicineFormState(submitting: true);
}

/// Who is using the form: the caregiver (for someone in the care space) or the
/// elderly person (for themselves, with alarms and an offline queue).
enum MedicineOwner { caregiver, elderly }

final medicineEditorProvider = NotifierProvider.autoDispose
    .family<MedicineEditor, MedicineFormState, MedicineOwner>(
      MedicineEditor.new,
    );

/// Adds, changes and deletes medicines; keeps the lists and the phone's
/// alarms in step. Validation lives here, not in the form.
class MedicineEditor
    extends AutoDisposeFamilyNotifier<MedicineFormState, MedicineOwner> {
  bool _disposed = false;

  @override
  MedicineFormState build(MedicineOwner owner) {
    ref.onDispose(() => _disposed = true);
    return MedicineFormState.idle;
  }

  void _set(MedicineFormState next) {
    if (!_disposed) state = next;
  }

  bool get _forElderly => arg == MedicineOwner.elderly;

  MedicineProblem? _check(MedicineDraft draft, {required bool needsPerson}) {
    if (draft.name.trim().isEmpty) return MedicineProblem.missingName;
    if (needsPerson && draft.elderlyId == null) {
      return MedicineProblem.missingPerson;
    }
    return null;
  }

  void _refreshLists() {
    ref.invalidate(caregiverMedicinesProvider);
    if (_forElderly) ref.read(todayDosesProvider.notifier).refresh();
  }

  /// Null while invalid or failed (the state says why); otherwise how it was
  /// saved. [needsPerson]: the caregiver has to choose who it is for.
  Future<AddMedicineResult?> add(
    MedicineDraft draft, {
    bool needsPerson = false,
  }) async {
    if (state.submitting) return null;
    final problem = _check(draft, needsPerson: needsPerson);
    if (problem != null) {
      _set(MedicineFormState(problem: problem));
      return null;
    }
    _set(MedicineFormState.busy);
    final repository = ref.read(medicinesRepositoryProvider);
    final alarms = ref.read(medicineAlarmsProvider);
    try {
      final result = await repository.add(draft, queueOffline: _forElderly);
      if (_forElderly) {
        switch (result) {
          case MedicineSaved(:final schedules):
            for (final s in schedules) {
              await alarms.schedule(
                scheduleId: s.id,
                name: draft.name,
                dosage: draft.dosage,
                time: s.time,
              );
            }
          case MedicineQueued():
            for (final time in draft.times) {
              await alarms.scheduleOffline(
                name: draft.name,
                dosage: draft.dosage,
                time: time,
              );
            }
        }
      }
      _refreshLists();
      _set(MedicineFormState.idle);
      return result;
    } on Failure catch (failure) {
      _set(MedicineFormState(failure: failure));
      return null;
    }
  }

  /// True when saved.
  Future<bool> update(
    int medicineId,
    MedicineDraft draft, {
    int? scheduleId,
  }) async {
    if (state.submitting) return false;
    final problem = _check(draft, needsPerson: false);
    if (problem != null) {
      _set(MedicineFormState(problem: problem));
      return false;
    }
    _set(MedicineFormState.busy);
    final alarms = ref.read(medicineAlarmsProvider);
    try {
      await ref
          .read(medicinesRepositoryProvider)
          .update(medicineId, draft, scheduleId: scheduleId);
      if (_forElderly && scheduleId != null && draft.times.isNotEmpty) {
        await alarms.schedule(
          scheduleId: scheduleId,
          name: draft.name,
          dosage: draft.dosage,
          time: draft.times.first,
        );
      }
      _refreshLists();
      _set(MedicineFormState.idle);
      return true;
    } on Failure catch (failure) {
      _set(MedicineFormState(failure: failure));
      return false;
    }
  }

  /// True when deleted; the phone's alarms for [scheduleIds] are cancelled.
  Future<bool> delete(
    int medicineId, {
    List<int> scheduleIds = const [],
  }) async {
    if (state.submitting) return false;
    _set(MedicineFormState.busy);
    final alarms = ref.read(medicineAlarmsProvider);
    try {
      await ref.read(medicinesRepositoryProvider).delete(medicineId);
      if (_forElderly) {
        for (final id in scheduleIds) {
          await alarms.cancel(id);
        }
      }
      _refreshLists();
      _set(MedicineFormState.idle);
      return true;
    } on Failure catch (failure) {
      _set(MedicineFormState(failure: failure));
      return false;
    }
  }
}
