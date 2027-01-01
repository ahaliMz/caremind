import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../domain/dashboard_snapshot.dart';

/// A titled dashboard section with an optional action (Manage, View all).
class DashboardSection extends StatelessWidget {
  const DashboardSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: theme.colorScheme.primary,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ),
                // The action may wrap instead of pushing past the edge.
                if (actionLabel case final label?)
                  Flexible(
                    child: AppTextButton(label: label, onPressed: onAction),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}

/// Today's health reminders (at most four).
class RemindersList extends StatelessWidget {
  const RemindersList({super.key, required this.reminders});

  final List<ReminderLine> reminders;

  static const _shown = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final r in reminders.take(_shown))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                Icon(
                  Iconsax.tick_circle,
                  size: AppSizes.iconSm,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(r.title, style: theme.textTheme.bodyMedium),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(r.time, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
      ],
    );
  }
}

/// The latest saved memories, or a note that there are none yet.
class LatestMemoriesList extends StatelessWidget {
  const LatestMemoriesList({super.key, required this.memories});

  final List<String> memories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (memories.isEmpty) {
      return Text(
        context.l10n.noMemoriesYet,
        style: theme.textTheme.bodyMedium,
      );
    }
    return Column(
      children: [
        for (final text in memories)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Iconsax.book,
                  size: AppSizes.iconSm,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
