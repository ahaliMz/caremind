import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import 'auth_form_state.dart';
import 'session_controller.dart';

final signInControllerProvider =
    NotifierProvider.autoDispose<SignInController, AuthFormState>(
      SignInController.new,
    );

/// The sign-in form. On success the router's redirect leaves the page.
class SignInController extends AutoDisposeNotifier<AuthFormState> {
  bool _disposed = false;

  @override
  AuthFormState build() {
    ref.onDispose(() => _disposed = true);
    return AuthFormState.idle;
  }

  void _set(AuthFormState next) {
    // The page (and this form) is gone once the redirect leaves it.
    if (!_disposed) state = next;
  }

  Future<void> submit({required String email, required String password}) async {
    if (state.submitting) return;
    if (email.trim().isEmpty || password.isEmpty) {
      _set(const AuthFormState(problem: AuthProblem.missingCredentials));
      return;
    }
    _set(AuthFormState.busy);
    final session = ref.read(sessionControllerProvider.notifier);
    try {
      final user = await session.signIn(email: email, password: password);
      if (!user.role.hasAppScreens) {
        await session.signOut();
        _set(const AuthFormState(problem: AuthProblem.roleWithoutApp));
        return;
      }
      _set(AuthFormState.idle);
    } on Failure catch (failure) {
      final problem = signInProblem(failure);
      _set(
        AuthFormState(
          problem: problem,
          failure: problem == null ? failure : null,
        ),
      );
    }
  }

  /// Switching tabs or editing clears an old error.
  void clearError() {
    if (state.hasError) _set(AuthFormState.idle);
  }
}
