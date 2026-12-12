import '../../../../core/error/failure.dart';

/// Why a sign-in, registration or password reset could not go ahead.
enum AuthProblem {
  missingCredentials,
  wrongCredentials,
  roleWithoutApp,
  locked,
  deactivated,
  missingFirstName,
  missingSignUpCredentials,
  invalidEmail,
  shortPassword,
  missingCaregiverPhone,
  missingAge,
  missingEmergencyContact,
  missingFamilyCode,
  resetInvalidEmail,
  resetPasswordMismatch,
  resetMissingCode,
  resetMissingPhone,
}

/// A form's submit state. Exactly one of [problem] and [failure] explains an
/// error; both are null while all is well.
class AuthFormState {
  const AuthFormState({this.submitting = false, this.problem, this.failure});

  final bool submitting;
  final AuthProblem? problem;

  /// A server or network error without a more specific [problem].
  final Failure? failure;

  bool get hasError => problem != null || failure != null;

  static const idle = AuthFormState();
  static const busy = AuthFormState(submitting: true);
}

/// The problem a failed sign-in stands for; null for other failures, which are
/// shown with the shared failure message.
AuthProblem? signInProblem(Failure failure) => switch (failure) {
  UnauthorizedFailure() => AuthProblem.wrongCredentials,
  RateLimitedFailure() => AuthProblem.locked,
  ForbiddenFailure() => AuthProblem.deactivated,
  _ => null,
};

/// Email check used by registration (the same rule as before the migration).
final emailPattern = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$');

const minPasswordLength = 6;
