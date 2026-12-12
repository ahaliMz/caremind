import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/domain/app_user.dart';
import 'features/auth/domain/session_state.dart';
import 'features/auth/presentation/state/session_controller.dart';

/// The session as the pre-migration screens read it (through `provider`).
///
/// Migration adapter: it holds no state of its own and mirrors
/// [sessionControllerProvider]. It is removed once the last legacy screen is
/// migrated.
class AuthState extends ChangeNotifier {
  AuthState(this._container) {
    _subscription = _container.listen<SessionState>(
      sessionControllerProvider,
      (_, _) => notifyListeners(),
    );
  }

  final ProviderContainer _container;
  late final ProviderSubscription<SessionState> _subscription;

  SessionState get _session => _container.read(sessionControllerProvider);
  SessionController get _controller =>
      _container.read(sessionControllerProvider.notifier);

  bool get isLoading => _session is SessionRestoring;
  bool get isAuthenticated => _session is SignedIn;

  String? get role {
    final role = _session.user?.role;
    return role == null || role == UserRole.unknown ? null : role.wire;
  }

  /// The signed-in user in the server's field names.
  Map<String, dynamic>? get user {
    final user = _session.user;
    if (user == null) return null;
    return {
      'id': user.id,
      'email': user.email,
      'role': user.role.wire,
      'first_name': user.firstName,
      'last_name': user.lastName,
      'phone': user.phone,
    };
  }

  void updateUser(Map<String, dynamic> updatedUser) =>
      _controller.updateUser(updatedUser);

  Future<void> logout() => _controller.signOut();

  /// Reloads the user from the server.
  Future<void> refresh() => _controller.refresh();

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}
