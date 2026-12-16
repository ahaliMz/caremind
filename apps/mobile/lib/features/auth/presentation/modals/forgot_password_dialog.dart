import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/auth_repository.dart';
import '../state/password_reset_controller.dart';
import '../widgets/auth_error_text.dart';
import '../../../../core/widgets/app_select_chip.dart';

/// "Forgot password?": the email first, then the code (or phone and family
/// code) with a new password. The step lives in `?step=`; a link to the
/// second step before a code was requested shows the first.
class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({super.key, required this.step});

  final ResetStep step;

  @override
  ConsumerState<ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  late final _email = TextEditingController(
    text: ref.read(passwordResetControllerProvider).email,
  );
  final _code = TextEditingController();
  final _phone = TextEditingController();
  final _familyCode = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscured = true;

  @override
  void dispose() {
    for (final c in [
      _email,
      _code,
      _phone,
      _familyCode,
      _password,
      _confirmation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  PasswordResetController get _controller =>
      ref.read(passwordResetControllerProvider.notifier);

  Future<void> _continue() async {
    final requested = await _controller.requestCode(_email.text);
    if (!requested || !mounted) return;
    context.replace(AppPaths.forgotPassword(step: ResetStep.reset));
  }

  Future<void> _reset() async {
    final done = await _controller.reset(
      newPassword: _password.text,
      confirmation: _confirmation.text,
      code: _code.text,
      phone: _phone.text,
      familyCode: _familyCode.text,
    );
    if (!done || !mounted) return;
    showAppSnackBar(context, context.l10n.authResetDone);
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppPaths.loginTab(AuthTab.signIn));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reset = ref.watch(passwordResetControllerProvider);
    final onResetStep = widget.step == ResetStep.reset && reset.codeRequested;
    return AppDialogContent(
      icon: Icons.lock_reset_rounded,
      title: l10n.authResetTitle,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onResetStep)
            _ResetFields(
              state: reset,
              code: _code,
              phone: _phone,
              familyCode: _familyCode,
              password: _password,
              confirmation: _confirmation,
              obscured: _obscured,
              onObscuredChanged: (value) => setState(() => _obscured = value),
              onUseCode: (useCode) => _controller.chooseCode(useCode: useCode),
            )
          else ...[
            Text(
              l10n.authResetIntro,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _email,
              label: l10n.authEmailLabel,
              hint: l10n.authEmailHint,
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _continue(),
            ),
          ],
          if (reset.form.hasError) ...[
            const SizedBox(height: AppSpacing.md),
            AuthFormError(state: reset.form),
          ],
        ],
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: reset.form.submitting
              ? null
              : () => popOrGo(context, AppPaths.loginTab(AuthTab.signIn)),
        ),
        AppFilledButton(
          label: onResetStep ? l10n.authResetSubmit : l10n.authResetContinue,
          isLoading: reset.form.submitting,
          onPressed: onResetStep ? _reset : _continue,
        ),
      ],
    );
  }
}

class _ResetFields extends StatelessWidget {
  const _ResetFields({
    required this.state,
    required this.code,
    required this.phone,
    required this.familyCode,
    required this.password,
    required this.confirmation,
    required this.obscured,
    required this.onObscuredChanged,
    required this.onUseCode,
  });

  final PasswordResetState state;
  final TextEditingController code;
  final TextEditingController phone;
  final TextEditingController familyCode;
  final TextEditingController password;
  final TextEditingController confirmation;
  final bool obscured;
  final ValueChanged<bool> onObscuredChanged;
  final ValueChanged<bool> onUseCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final channel = state.channel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInlineMessage(
          tone: AppMessageTone.info,
          message: switch (channel) {
            ResetChannel.email => l10n.authResetCodeToEmail,
            ResetChannel.caregiver => l10n.authResetCodeToCaregiver,
            _ => l10n.authResetPhoneOnly,
          },
        ),
        if (channel?.sendsCode ?? false) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSelectChip(
                label: l10n.authResetUseCode,
                selected: state.useCode,
                onSelected: () => onUseCode(true),
              ),
              AppSelectChip(
                label: l10n.authResetUsePhone,
                selected: !state.useCode,
                onSelected: () => onUseCode(false),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (state.usesCode)
          AppTextField(
            controller: code,
            label: l10n.authResetCodeLabel,
            hint: l10n.authResetCodeHint,
            icon: Icons.password_rounded,
            keyboardType: TextInputType.number,
            maxLength: _codeLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofillHints: const [AutofillHints.oneTimeCode],
          )
        else ...[
          AppTextField(
            controller: phone,
            label: l10n.authResetPhoneLabel,
            hint: l10n.authPhoneHint,
            icon: Icons.call_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: familyCode,
            label: l10n.authResetFamilyCodeLabel,
            hint: l10n.authResetFamilyCodeHint,
            icon: Icons.key_outlined,
            textCapitalization: TextCapitalization.characters,
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppPasswordField(
          controller: password,
          label: l10n.authResetNewPasswordLabel,
          icon: Icons.lock_outline_rounded,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          obscured: obscured,
          onObscuredChanged: onObscuredChanged,
        ),
        const SizedBox(height: AppSpacing.md),
        AppPasswordField(
          controller: confirmation,
          label: l10n.authResetConfirmPasswordLabel,
          icon: Icons.lock_outline_rounded,
          autofillHints: const [AutofillHints.newPassword],
          obscured: obscured,
          onObscuredChanged: onObscuredChanged,
        ),
      ],
    );
  }

  static const _codeLength = 6;
}
