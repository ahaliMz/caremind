import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/text_scale.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/app_user.dart';
import '../state/sign_up_controller.dart';
import 'auth_error_text.dart';
import 'auth_fields.dart';
import 'auth_switch_prompt.dart';
import 'role_picker.dart';

/// Registration: shared fields, then the caregiver's or the elderly person's.
class SignUpForm extends ConsumerWidget {
  const SignUpForm({super.key, required this.fields, required this.onSignIn});

  final SignUpFields fields;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final form = ref.watch(signUpControllerProvider);
    return ValueListenableBuilder<UserRole>(
      valueListenable: fields.role,
      builder: (context, role, _) {
        final isCaregiver = role != UserRole.elderly;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.authSignUpTitle, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.authSignUpSubtitle, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.authRoleQuestion, style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            RolePicker(
              selected: role,
              onSelected: (next) {
                fields.role.value = next;
                ref.read(signUpControllerProvider.notifier).clearError();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppInlineMessage(
              tone: AppMessageTone.info,
              message: isCaregiver
                  ? l10n.authRoleCaregiverInfo
                  : l10n.authRoleElderlyInfo,
            ),
            const SizedBox(height: AppSpacing.lg),
            _NameFields(fields: fields),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: fields.email,
              label: l10n.authSignUpEmailLabel,
              hint: l10n.authSignUpEmailHint,
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: AppSpacing.md),
            AppPasswordField(
              controller: fields.password,
              label: l10n.authSignUpPasswordLabel,
              icon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: AppSpacing.md),
            if (isCaregiver)
              _CaregiverFields(fields: fields)
            else
              _ElderlyFields(fields: fields),
            // Next to the button that was tapped: at the top of this long form
            // the message would be out of sight.
            if (form.hasError) ...[
              const SizedBox(height: AppSpacing.md),
              AuthFormError(state: form),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppFilledButton(
              label: l10n.authSignUpButton,
              icon: Icons.person_add_alt_1_outlined,
              isLoading: form.submitting,
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                final firstName = fields.firstName.text.trim();
                ref
                    .read(signUpControllerProvider.notifier)
                    .submit(
                      fields.draft(
                        defaultCareSpaceName: l10n.authDefaultCareSpaceName(
                          firstName,
                        ),
                      ),
                    );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AuthSwitchPrompt(
              question: l10n.authHaveAccount,
              action: l10n.authSignInLink,
              onPressed: onSignIn,
            ),
          ],
        );
      },
    );
  }
}

/// First and last name: side by side when there is room, stacked otherwise.
class _NameFields extends StatelessWidget {
  const _NameFields({required this.fields});

  final SignUpFields fields;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = AppTextField(
      controller: fields.firstName,
      label: l10n.authFirstNameLabel,
      hint: l10n.authFirstNameHint,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.givenName],
    );
    final last = AppTextField(
      controller: fields.lastName,
      label: l10n.authLastNameLabel,
      hint: l10n.authLastNameHint,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.familyName],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final sideBySide =
            constraints.maxWidth >= AppLayout.pairedFieldsMinWidth &&
            textScale <= AppTextScale.fixedUiMax;
        if (!sideBySide) {
          return Column(
            children: [
              first,
              const SizedBox(height: AppSpacing.md),
              last,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: last),
          ],
        );
      },
    );
  }
}

class _CaregiverFields extends StatelessWidget {
  const _CaregiverFields({required this.fields});

  final SignUpFields fields;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        AppTextField(
          controller: fields.phone,
          label: l10n.authCaregiverPhoneLabel,
          hint: l10n.authPhoneHint,
          icon: Icons.call_outlined,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: fields.relationship,
          label: l10n.authRelationshipLabel,
          hint: l10n.authRelationshipHint,
          icon: Icons.people_outline_rounded,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: fields.careSpace,
          label: l10n.authCareSpaceLabel,
          hint: l10n.authCareSpaceHint,
          icon: Icons.home_outlined,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}

class _ElderlyFields extends StatelessWidget {
  const _ElderlyFields({required this.fields});

  final SignUpFields fields;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        AppTextField(
          controller: fields.age,
          label: l10n.authAgeLabel,
          hint: l10n.authAgeHint,
          icon: Icons.calendar_today_outlined,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: fields.emergencyContact,
          label: l10n.authEmergencyContactLabel,
          hint: l10n.authPhoneHint,
          icon: Icons.phone_in_talk_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: fields.medicalCondition,
          label: l10n.authMedicalConditionLabel,
          hint: l10n.authMedicalConditionHint,
          icon: Icons.favorite_outline_rounded,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: fields.familyCode,
          label: l10n.authFamilyCodeLabel,
          hint: l10n.authFamilyCodeHint,
          icon: Icons.key_outlined,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
