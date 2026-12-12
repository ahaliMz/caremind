import 'package:flutter/widgets.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../state/auth_form_state.dart';

/// The sentence for an auth problem.
String authProblemMessage(AppLocalizations l10n, AuthProblem problem) =>
    switch (problem) {
      AuthProblem.missingCredentials => l10n.authErrorMissingCredentials,
      AuthProblem.wrongCredentials => l10n.authErrorWrongCredentials,
      AuthProblem.roleWithoutApp => l10n.authErrorRoleWithoutApp,
      AuthProblem.locked => l10n.authErrorLocked,
      AuthProblem.deactivated => l10n.authErrorDeactivated,
      AuthProblem.missingFirstName => l10n.authErrorFirstName,
      AuthProblem.missingSignUpCredentials => l10n.authErrorSignUpCredentials,
      AuthProblem.invalidEmail => l10n.authErrorInvalidEmail,
      AuthProblem.shortPassword => l10n.authErrorShortPassword,
      AuthProblem.missingCaregiverPhone => l10n.authErrorCaregiverPhone,
      AuthProblem.missingAge => l10n.authErrorAge,
      AuthProblem.missingEmergencyContact => l10n.authErrorEmergencyContact,
      AuthProblem.missingFamilyCode => l10n.authErrorFamilyCode,
      AuthProblem.resetInvalidEmail => l10n.authResetInvalidEmail,
      AuthProblem.resetPasswordMismatch => l10n.authResetPasswordMismatch,
      AuthProblem.resetMissingCode => l10n.authResetMissingCode,
      AuthProblem.resetMissingPhone => l10n.authResetMissingPhone,
    };

/// The error of a form, or nothing while all is well.
class AuthFormError extends StatelessWidget {
  const AuthFormError({super.key, required this.state});

  final AuthFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problem = state.problem;
    final failure = state.failure;
    final message = problem != null
        ? authProblemMessage(l10n, problem)
        : failure != null
        ? failureMessage(l10n, failure)
        : null;
    if (message == null) return const SizedBox.shrink();
    return AppInlineMessage(message: message);
  }
}
