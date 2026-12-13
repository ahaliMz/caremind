import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/logger/app_logger.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/app_user.dart';
import '../../domain/auth_repository.dart';
import '../../domain/session_effects.dart';
import '../../domain/session_state.dart';

/// Device-side work around a session. Set in `bootstrap`; tests use a fake.
final sessionEffectsProvider = Provider<SessionEffects>(
  (ref) =>
      throw UnimplementedError('sessionEffectsProvider is set in bootstrap'),
);

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// The one owner of the session. Signing in, out and expiry all go through it,
/// and the router's redirect follows its state.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionRestoring();

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  SessionEffects get _effects => ref.read(sessionEffectsProvider);

  /// At startup: the saved session at once (no network wait), then refreshed
  /// from the server. Offline, the saved session simply stays.
  Future<void> restore() async {
    if (!await _repository.hasSavedSession()) {
      state = const SignedOut();
      return;
    }
    final saved = await _repository.savedUser();
    if (saved != null) state = SignedIn(saved);
    await refresh();
  }

  /// Reloads the user from the server, for example after joining another care
  /// space. Offline, the current session stays.
  Future<void> refresh() async {
    try {
      final fresh = await _repository.currentUser();
      if (fresh == null) {
        // No token, or the server ended the session.
        await _end();
        return;
      }
      state = SignedIn(fresh);
      unawaited(_effects.onSignedIn());
    } on Failure catch (failure) {
      AppLogger.info('Session kept from this device: ${failure.runtimeType}');
      if (state is SessionRestoring) state = const SignedOut();
    }
  }

  /// Throws a `Failure` when the server refuses or cannot be reached.
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _repository.signIn(email: email, password: password);
    _started(user);
    return user;
  }

  /// Throws a `Failure` when the server refuses or cannot be reached.
  Future<void> register(Registration registration) async {
    final user = await _repository.register(registration);
    _started(user);
  }

  void _started(AppUser user) {
    state = SignedIn(user);
    unawaited(_effects.onSignedIn());
  }

  /// Profile changes saved by the profile screen.
  Future<void> updateUser(Map<String, dynamic> user) async {
    final updated = await _repository.saveUser(user);
    if (updated != null && state is SignedIn) state = SignedIn(updated);
  }

  /// The person joined another care space: the old space's alarms and cached
  /// data go, shared state reloads (see [sessionScopeProvider]) and the user
  /// is read again.
  Future<void> careSpaceChanged() async {
    await _effects.onCareSpaceChanged();
    ref.read(careSpaceVersionProvider.notifier).bump();
    await refresh();
  }

  Future<void> signOut() async {
    final pushToken = await _effects.pushToken();
    await _repository.signOut(pushToken: pushToken);
    await _end();
  }

  /// The server refused to refresh the session (called by the network layer).
  Future<void> sessionExpired() => _end();

  Future<void> _end() async {
    // Expiry can be reported twice (network layer and restore); clean up once,
    // and only when someone was signed in on this phone.
    final wasSignedIn = state is SignedIn;
    state = const SignedOut();
    if (wasSignedIn) await _effects.onSignedOut();
    await _repository.clearSession();
  }
}

/// The signed-in user's id. Shared per-user state watches it, so it is rebuilt
/// (and the previous person's data dropped) when someone else signs in.
final currentUserIdProvider = Provider<int?>(
  (ref) => ref.watch(sessionControllerProvider.select((s) => s.user?.id)),
);

/// Counts care space changes in this session, so state of the old space is
/// rebuilt even though the user stays the same.
final careSpaceVersionProvider = NotifierProvider<CareSpaceVersion, int>(
  CareSpaceVersion.new,
);

class CareSpaceVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// What shared per-user state depends on: the person and their care space.
/// Watching it drops the previous data when either changes.
final sessionScopeProvider = Provider<({int? userId, int careSpace})>(
  (ref) => (
    userId: ref.watch(currentUserIdProvider),
    careSpace: ref.watch(careSpaceVersionProvider),
  ),
);

/// The signed-in user, or null.
final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(sessionControllerProvider.select((s) => s.user)),
);
