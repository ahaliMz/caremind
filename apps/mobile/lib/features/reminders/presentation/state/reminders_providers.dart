import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/cached.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/device_reminder_alarms.dart';
import '../../data/reminders_repository_impl.dart';
import '../../domain/reminder.dart';

/// Active reminders, offline-first. Shared by the caregiver's and the elderly
/// person's reminder screens (the server returns each role's own set).
final remindersProvider =
    AsyncNotifierProvider<RemindersController, Cached<List<HealthReminder>>>(
      RemindersController.new,
    );

/// One reminder by id, null when it is no longer active.
final reminderProvider = Provider.family<AsyncValue<HealthReminder?>, int>(
  (ref, id) => ref
      .watch(remindersProvider)
      .whenData((c) => c.value.where((r) => r.id == id).firstOrNull),
);

class RemindersController extends AsyncNotifier<Cached<List<HealthReminder>>> {
  @override
  Future<Cached<List<HealthReminder>>> build() async {
    ref.watch(sessionScopeProvider);
    final reminders = await ref.read(remindersRepositoryProvider).reminders();
    unawaited(_syncAlarms(reminders));
    return reminders;
  }

  /// Reloads; a failure keeps the list on screen.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(remindersRepositoryProvider).reminders(),
    );
    if (next.hasValue || !state.hasValue) state = next;
    if (next case AsyncData(:final value)) unawaited(_syncAlarms(value));
  }

  /// On an elderly person's phone every active reminder rings, including
  /// ones a caregiver added; alarms of removed reminders are cancelled when
  /// the list came from the server. A caregiver's phone never rings for them,
  /// and nothing is scheduled once this person has signed out.
  Future<void> _syncAlarms(Cached<List<HealthReminder>> reminders) async {
    final user = ref.read(currentUserProvider);
    if (user == null || user.role != UserRole.elderly) return;
    bool stillSignedIn() => ref.read(currentUserProvider)?.id == user.id;
    final alarms = ref.read(reminderAlarmsProvider);
    for (final r in reminders.value) {
      if (!stillSignedIn()) return;
      if (r case HealthReminder(id: final id?, time: final time?)) {
        await alarms.schedule(
          reminderId: id,
          title: r.title,
          time: time,
          repeat: r.repeat,
        );
      }
    }
    if (!reminders.fromCache && stillSignedIn()) {
      await alarms.keepOnly({
        for (final r in reminders.value)
          if (r.id case final id?) id,
      }, dropOffline: !reminders.value.any((r) => r.waitingToSync));
    }
  }
}

/// Why a reminder form cannot be saved yet.
enum ReminderProblem { missingTitle, missingPerson }

class ReminderFormState {
  const ReminderFormState({
    this.submitting = false,
    this.problem,
    this.failure,
  });

  final bool submitting;
  final ReminderProblem? problem;
  final Failure? failure;

  static const idle = ReminderFormState();
  static const busy = ReminderFormState(submitting: true);
}

/// Who uses the form: alarms and the offline queue are the elderly phone's.
enum ReminderOwner { caregiver, elderly }

final reminderEditorProvider = NotifierProvider.autoDispose
    .family<ReminderEditor, ReminderFormState, ReminderOwner>(
      ReminderEditor.new,
    );

class ReminderEditor
    extends AutoDisposeFamilyNotifier<ReminderFormState, ReminderOwner> {
  bool _disposed = false;

  @override
  ReminderFormState build(ReminderOwner owner) {
    ref.onDispose(() => _disposed = true);
    return ReminderFormState.idle;
  }

  void _set(ReminderFormState next) {
    if (!_disposed) state = next;
  }

  bool get _forElderly => arg == ReminderOwner.elderly;

  /// [personChosen]: false while the caregiver of several people has not
  /// said who the reminder is for (no default person).
  Future<AddReminderResult?> add(
    ReminderDraft draft, {
    bool personChosen = true,
  }) async {
    if (state.submitting) return null;
    if (!personChosen) {
      _set(const ReminderFormState(problem: ReminderProblem.missingPerson));
      return null;
    }
    if (draft.title.trim().isEmpty) {
      _set(const ReminderFormState(problem: ReminderProblem.missingTitle));
      return null;
    }
    _set(ReminderFormState.busy);
    final alarms = ref.read(reminderAlarmsProvider);
    try {
      final result = await ref
          .read(remindersRepositoryProvider)
          .add(draft, queueOffline: _forElderly);
      if (_forElderly) {
        switch (result) {
          case ReminderSaved(:final id):
            await alarms.schedule(
              reminderId: id,
              title: draft.title,
              time: draft.time,
              repeat: draft.repeat,
            );
          case ReminderQueued():
            await alarms.scheduleOffline(
              title: draft.title,
              time: draft.time,
              repeat: draft.repeat,
            );
        }
      }
      await ref.read(remindersProvider.notifier).refresh();
      _set(ReminderFormState.idle);
      return result;
    } on Failure catch (failure) {
      _set(ReminderFormState(failure: failure));
      return null;
    }
  }

  Future<bool> update(int id, ReminderDraft draft) async {
    if (state.submitting) return false;
    if (draft.title.trim().isEmpty) {
      _set(const ReminderFormState(problem: ReminderProblem.missingTitle));
      return false;
    }
    _set(ReminderFormState.busy);
    final alarms = ref.read(reminderAlarmsProvider);
    try {
      await ref.read(remindersRepositoryProvider).update(id, draft);
      if (_forElderly) {
        await alarms.schedule(
          reminderId: id,
          title: draft.title,
          time: draft.time,
          repeat: draft.repeat,
        );
      }
      await ref.read(remindersProvider.notifier).refresh();
      _set(ReminderFormState.idle);
      return true;
    } on Failure catch (failure) {
      _set(ReminderFormState(failure: failure));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    if (state.submitting) return false;
    _set(ReminderFormState.busy);
    final alarms = ref.read(reminderAlarmsProvider);
    try {
      await ref.read(remindersRepositoryProvider).delete(id);
      if (_forElderly) await alarms.cancel(id);
      await ref.read(remindersProvider.notifier).refresh();
      _set(ReminderFormState.idle);
      return true;
    } on Failure catch (failure) {
      _set(ReminderFormState(failure: failure));
      return false;
    }
  }
}
