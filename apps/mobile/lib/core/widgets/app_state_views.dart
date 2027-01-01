import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import 'app_buttons.dart';

/// Full-area error state with an optional retry (used only when there is no
/// usable content to keep showing).
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Iconsax.cloud_cross,
  });

  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _StateView(
      icon: icon,
      message: message,
      action: onRetry == null
          ? null
          : AppFilledButton(
              label: context.l10n.retry,
              icon: Iconsax.refresh,
              onPressed: onRetry,
            ),
    );
  }
}

/// Full-area empty or informational state.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    super.key,
    required this.message,
    required this.icon,
    this.action,
  });

  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) =>
      _StateView(icon: icon, message: message, action: action);
}

class _StateView extends StatelessWidget {
  const _StateView({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: AppSizes.avatarLg,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
