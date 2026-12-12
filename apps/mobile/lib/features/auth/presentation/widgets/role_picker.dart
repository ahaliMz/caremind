import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/app_user.dart';

/// Caregiver or elderly: the two roles that can register in the app.
class RolePicker extends StatelessWidget {
  const RolePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final UserRole selected;
  final ValueChanged<UserRole> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _RoleOption(
          label: l10n.authRoleCaregiver,
          icon: Icons.people_alt_outlined,
          selected: selected != UserRole.elderly,
          onTap: () => onSelected(UserRole.caregiver),
        ),
        _RoleOption(
          label: l10n.authRoleElderly,
          icon: Icons.person_outline_rounded,
          selected: selected == UserRole.elderly,
          onTap: () => onSelected(UserRole.elderly),
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      showCheckmark: true,
      avatar: selected ? null : Icon(icon, size: AppSizes.iconSm),
      label: Text(label),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onSelected: selected
          ? null
          : (_) {
              HapticFeedback.selectionClick();
              onTap();
            },
    );
  }
}
