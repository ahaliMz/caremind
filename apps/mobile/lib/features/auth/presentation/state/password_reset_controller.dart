import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_repository.dart';
import 'auth_form_state.dart';

final passwordResetControllerProvider =
    NotifierProvider<PasswordResetController, PasswordResetState>(
      PasswordResetController.new,
    );

/// The password-reset draft, kept across the dialog's two steps.
class PasswordResetState {
  const PasswordResetState({
    this.email = '',
    this.channel,
    this.useCode = true,
    this.form = AuthFormState.idle,
  });

  final String email;

  /// How a code was sent; null until the first step succeeded.
  final ResetChannel? channel;

  /// The person's choice between the code and phone + family code.
  final bool useCode;
  final AuthFormState form;

  /// True when the second step can be shown.
  bool get codeRequested => channel != null;

  /// The code field is used: a code was sent and the person chose it.
  bool get usesCode => (channel?.sendsCode ?? false) && useCode;

  PasswordResetState copyWith({bool? useCode, AuthFormState? form}) =>
      PasswordResetState(
        email: email,
        channel: channel,
        useCode: useCode ?? this.useCode,
        form: form ?? this.form,
      );
}

class PasswordResetController extends Notifier<PasswordResetState> {
  @override
  PasswordResetState build() => const PasswordResetState();

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  /// A fresh draft, starting from the email typed on the sign-in form.
  void begin(String email) => state = PasswordResetState(email: email.trim());

  /// Step 1. True when a code was requested and step 2 can be shown.
  Future<bool> requestCode(String email) async {
    if (state.form.submitting) return false;
    final trimmed = email.trim();
    if (trimmed.isEmpty || !trimmed.contains('@')) {
      state = state.copyWith(
        form: const AuthFormState(problem: AuthProblem.resetInvalidEmail),
      );
      return false;
    }
    state = state.copyWith(form: AuthFormState.busy);
    try {
      final channel = await _repository.requestPasswordReset(trimmed);
      state = PasswordResetState(
        email: trimmed,
        channel: channel,
        useCode: channel.sendsCode,
      );
      return true;
    } on Failure catch (failure) {
      state = state.copyWith(form: AuthFormState(failure: failure));
      return false;
    }
  }

  void chooseCode({required bool useCode}) =>
      state = state.copyWith(useCode: useCode, form: AuthFormState.idle);

  /// Step 2. True when the password was changed.
  Future<bool> reset({
    required String newPassword,
    required String confirmation,
    String code = '',
    String phone = '',
    String familyCode = '',
  }) async {
    if (state.form.submitting || !state.codeRequested) return false;
    final problem = _check(newPassword, confirmation, code, phone, familyCode);
    if (problem != null) {
      state = state.copyWith(form: AuthFormState(problem: problem));
      return false;
    }
    state = state.copyWith(form: AuthFormState.busy);
    try {
      await _repository.resetPassword(
        email: state.email,
        newPassword: newPassword,
        proof: state.usesCode
            ? CodeProof(code)
            : PhoneProof(phone: phone, familyCode: familyCode),
      );
      state = state.copyWith(form: AuthFormState.idle);
      return true;
    } on Failure catch (failure) {
      state = state.copyWith(form: AuthFormState(failure: failure));
      return false;
    }
  }

  AuthProblem? _check(
    String password,
    String confirmation,
    String code,
    String phone,
    String familyCode,
  ) {
    if (password.length < minPasswordLength) return AuthProblem.shortPassword;
    if (password != confirmation) return AuthProblem.resetPasswordMismatch;
    if (state.usesCode) {
      return code.trim().length < _minCodeLength
          ? AuthProblem.resetMissingCode
          : null;
    }
    return phone.trim().isEmpty || familyCode.trim().isEmpty
        ? AuthProblem.resetMissingPhone
        : null;
  }

  static const _minCodeLength = 4;
}
