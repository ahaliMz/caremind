import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Content of a route-based bottom sheet: drag handle, optional title, and a
/// body that scrolls when it is taller than the screen allows.
class AppSheetContent extends StatelessWidget {
  const AppSheetContent({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The keyboard inset goes outside the scroll view: the visible area then
    // ends at the keyboard, so a focused field scrolls into view above it. As
    // padding inside, the field would count as visible behind the keyboard.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: AppSizes.dragHandleWidth,
                height: AppSizes.dragHandleHeight,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(
                    AppSizes.dragHandleHeight,
                  ),
                ),
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(title!, style: theme.textTheme.titleMedium),
            ],
            const SizedBox(height: AppSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}
