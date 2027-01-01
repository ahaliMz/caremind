import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/my_profile.dart';
import '../state/profile_providers.dart';
import 'health_section.dart';
import 'password_section.dart';
import 'profile_header.dart';
import 'profile_section.dart';

/// The editable profile. Elderly people also edit their health details.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, required this.profile});

  final MyProfile profile;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late final _first = TextEditingController(text: widget.profile.firstName);
  late final _last = TextEditingController(text: widget.profile.lastName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _email = TextEditingController(text: widget.profile.email);
  late final HealthControllers? _health = switch (widget.profile.health) {
    final h? => HealthControllers(h),
    null => null,
  };
  late CareLevel _careLevel =
      widget.profile.health?.careLevel ?? CareLevel.reminders;
  late String _blood = widget.profile.health?.bloodGroup ?? '';
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();
  bool _changePassword = false;

  @override
  void dispose() {
    for (final c in [
      _first,
      _last,
      _phone,
      _email,
      _current,
      _next,
      _confirmation,
    ]) {
      c.dispose();
    }
    _health?.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = context.l10n;
    final saved = await ref
        .read(profileEditorProvider.notifier)
        .save(
          ProfileChanges(
            firstName: _first.text,
            lastName: _last.text,
            phone: _phone.text,
            health: _health?.read(careLevel: _careLevel, blood: _blood),
            password: _changePassword && _next.text.isNotEmpty
                ? PasswordChange(
                    current: _current.text,
                    next: _next.text,
                    confirmation: _confirmation.text,
                  )
                : null,
          ),
        );
    if (!saved || !mounted) return;
    _current.clear();
    _next.clear();
    _confirmation.clear();
    setState(() => _changePassword = false);
    showAppSnackBar(context, l10n.profileSaved);
  }

  static String _problemText(AppLocalizations l10n, ProfileProblem p) =>
      switch (p) {
        ProfileProblem.firstNameMissing => l10n.profileFirstNameMissing,
        ProfileProblem.currentPasswordMissing =>
          l10n.profileCurrentPasswordMissing,
        ProfileProblem.passwordShort => l10n.profilePasswordShort,
        ProfileProblem.passwordMismatch => l10n.profilePasswordMismatch,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(profileEditorProvider);
    final message = switch (state) {
      (problem: final p?, failure: _, saving: _) => _problemText(l10n, p),
      (failure: final f?, problem: _, saving: _) => failureMessage(l10n, f),
      _ => null,
    };
    final health = _health;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: StaggeredReveal.wrapAll([
        ProfileHeader(profile: widget.profile),
        const SizedBox(height: AppSpacing.lg),
        ProfileSection(
          title: l10n.profilePersonalSection,
          icon: Iconsax.personalcard,
          children: [
            AppTextField(
              controller: _first,
              label: l10n.authFirstNameLabel,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _last,
              label: l10n.authLastNameLabel,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.familyName],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _phone,
              label: l10n.profilePhoneLabel,
              hint: l10n.authPhoneHint,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _email,
              label: l10n.profileEmailReadOnly,
              enabled: false,
            ),
          ],
        ),
        if (health != null) ...[
          const SizedBox(height: AppSpacing.lg),
          HealthSection(
            controllers: health,
            careLevel: _careLevel,
            bloodGroup: _blood,
            onCareLevel: (v) => setState(() => _careLevel = v),
            onBloodGroup: (v) => setState(() => _blood = v),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        PasswordSection(
          open: _changePassword,
          onOpenChanged: (v) => setState(() => _changePassword = v),
          current: _current,
          next: _next,
          confirmation: _confirmation,
        ),
        if (message != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppInlineMessage(message: message),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppFilledButton(
          label: l10n.profileSave,
          icon: Iconsax.tick_circle,
          isLoading: state.saving,
          onPressed: _save,
        ),
      ]),
    );
  }
}
