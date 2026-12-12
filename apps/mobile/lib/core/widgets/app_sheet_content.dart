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
    final bottomInset =
        MediaQuery.paddingOf(context).bottom +
        MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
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
                borderRadius: BorderRadius.circular(AppSizes.dragHandleHeight),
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
    );
  }
}
