import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/profile_repository_impl.dart';
import '../../domain/my_profile.dart';

/// The signed-in person's profile (online only).
final myProfileProvider = FutureProvider.autoDispose<MyProfile>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(profileRepositoryProvider).load();
});

/// Saving the profile: in progress, the server's failure, or what to fix.
typedef ProfileSaveState = ({
  bool saving,
  Failure? failure,
  ProfileProblem? problem,
});

final profileEditorProvider =
    NotifierProvider.autoDispose<ProfileEditor, ProfileSaveState>(
      ProfileEditor.new,
    );

class ProfileEditor extends AutoDisposeNotifier<ProfileSaveState> {
  bool _disposed = false;

  @override
  ProfileSaveState build() {
    ref.onDispose(() => _disposed = true);
    return (saving: false, failure: null, problem: null);
  }

  void _set(ProfileSaveState next) {
    if (!_disposed) state = next;
  }

  /// True when saved; the signed-in user is read again so every screen shows
  /// the new name.
  Future<bool> save(ProfileChanges changes) async {
    if (state.saving) return false;
    if (changes.problem case final problem?) {
      _set((saving: false, failure: null, problem: problem));
      return false;
    }
    _set((saving: true, failure: null, problem: null));
    try {
      await ref.read(profileRepositoryProvider).save(changes);
      await ref.read(sessionControllerProvider.notifier).refresh();
      _set((saving: false, failure: null, problem: null));
      return true;
    } on Failure catch (failure) {
      _set((saving: false, failure: failure, problem: null));
      return false;
    }
  }
}

/// Moving to another care space: in progress, the failure, or an empty code.
typedef SpaceSwitchState = ({bool saving, Failure? failure, bool emptyCode});

final careSpaceSwitcherProvider =
    NotifierProvider.autoDispose<CareSpaceSwitcher, SpaceSwitchState>(
      CareSpaceSwitcher.new,
    );

class CareSpaceSwitcher extends AutoDisposeNotifier<SpaceSwitchState> {
  bool _disposed = false;

  @override
  SpaceSwitchState build() {
    ref.onDispose(() => _disposed = true);
    return (saving: false, failure: null, emptyCode: false);
  }

  void _set(SpaceSwitchState next) {
    if (!_disposed) state = next;
  }

  /// True when moved; the old space's alarms and cached data are gone and
  /// shared state reloads.
  Future<bool> join(String familyCode) async {
    if (state.saving) return false;
    if (familyCode.trim().isEmpty) {
      _set((saving: false, failure: null, emptyCode: true));
      return false;
    }
    _set((saving: true, failure: null, emptyCode: false));
    try {
      await ref.read(profileRepositoryProvider).joinCareSpace(familyCode);
      await ref.read(sessionControllerProvider.notifier).careSpaceChanged();
      _set((saving: false, failure: null, emptyCode: false));
      return true;
    } on Failure catch (failure) {
      _set((saving: false, failure: failure, emptyCode: false));
      return false;
    }
  }
}
