import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/sign_in_controller.dart';
import 'auth_error_text.dart';
import 'auth_fields.dart';
import 'auth_switch_prompt.dart';

/// Email and password. A successful sign-in is followed by the router.
class SignInForm extends ConsumerWidget {
  const SignInForm({
    super.key,
    required this.fields,
    required this.onForgotPassword,
    required this.onCreateAccount,
  });

  final SignInFields fields;
  final VoidCallback onForgotPassword;
  final VoidCallback onCreateAccount;

  void _submit(WidgetRef ref) {
    FocusManager.instance.primaryFocus?.unfocus();
    ref
        .read(signInControllerProvider.notifier)
        .submit(email: fields.email.text, password: fields.password.text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final form = ref.watch(signInControllerProvider);
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.authWelcomeTitle, style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.authWelcomeSubtitle, style: textTheme.bodyMedium),
          if (form.hasError) ...[
            const SizedBox(height: AppSpacing.lg),
            AuthFormError(state: form),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: fields.email,
            label: l10n.authEmailLabel,
            hint: l10n.authEmailHint,
            icon: Iconsax.sms,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPasswordField(
            controller: fields.password,
            label: l10n.authPasswordLabel,
            icon: Iconsax.lock,
            onSubmitted: (_) => _submit(ref),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppTextButton(
              label: l10n.authForgotPassword,
              onPressed: form.submitting ? null : onForgotPassword,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppFilledButton(
            label: l10n.authSignInButton,
            icon: Iconsax.login,
            isLoading: form.submitting,
            onPressed: () => _submit(ref),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthSwitchPrompt(
            question: l10n.authNoAccount,
            action: l10n.authCreateAccountLink,
            onPressed: onCreateAccount,
          ),
        ],
      ),
    );
  }
}
