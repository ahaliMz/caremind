import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import 'profile_section.dart';

/// An optional password change: hidden until the person asks for it.
class PasswordSection extends StatefulWidget {
  const PasswordSection({
    super.key,
    required this.open,
    required this.onOpenChanged,
    required this.current,
    required this.next,
    required this.confirmation,
  });

  final bool open;
  final ValueChanged<bool> onOpenChanged;
  final TextEditingController current;
  final TextEditingController next;
  final TextEditingController confirmation;

  @override
  State<PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends State<PasswordSection> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ProfileSection(
      title: l10n.authPasswordLabel,
      icon: Iconsax.lock,
      children: [
        if (widget.open) ...[
          AppPasswordField(
            controller: widget.current,
            label: l10n.profileCurrentPassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.password],
          ),
          const SizedBox(height: AppSpacing.md),
          AppPasswordField(
            controller: widget.next,
            label: l10n.profileNewPassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            obscured: _obscured,
            onObscuredChanged: (v) => setState(() => _obscured = v),
          ),
          const SizedBox(height: AppSpacing.md),
          AppPasswordField(
            controller: widget.confirmation,
            label: l10n.profileConfirmPassword,
            autofillHints: const [AutofillHints.newPassword],
            obscured: _obscured,
            onObscuredChanged: (v) => setState(() => _obscured = v),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppTextButton(
            label: widget.open
                ? l10n.profilePasswordHide
                : l10n.profilePasswordSection,
            icon: widget.open
                ? Iconsax.arrow_up_2
                : Iconsax.arrow_down_2,
            onPressed: () => widget.onOpenChanged(!widget.open),
          ),
        ),
      ],
    );
  }
}
