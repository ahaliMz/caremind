import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_select_chip.dart';
import '../../domain/app_user.dart';

/// "Who are you?": caregiver or elderly person.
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
    final elderly = selected == UserRole.elderly;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppSelectChip(
          label: l10n.authRoleCaregiver,
          selected: !elderly,
          onSelected: () => onSelected(UserRole.caregiver),
        ),
        AppSelectChip(
          label: l10n.authRoleElderly,
          selected: elderly,
          onSelected: () => onSelected(UserRole.elderly),
        ),
      ],
    );
  }
}
