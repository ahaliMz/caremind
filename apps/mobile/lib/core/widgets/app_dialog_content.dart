import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Content of a route-based dialog (CLAUDE.md 9C-E). The body scrolls, so the
/// dialog stays usable at large text sizes.
class AppDialogContent extends StatelessWidget {
  const AppDialogContent({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
    this.icon,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return AlertDialog.adaptive(
      icon: icon == null ? null : Icon(icon, size: AppSizes.iconLg),
      title: Text(title),
      scrollable: true,
      content: body,
      actionsOverflowButtonSpacing: AppSpacing.xs,
      actions: actions,
    );
  }
}
