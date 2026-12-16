import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/animations/count_up_text.dart';
import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';

/// A headline number on the dashboard (doses, memories, alerts). Tapping it
/// opens the matching screen.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final int value;
  final String caption;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = NumberFormat.decimalPattern(
      context.l10n.localeName,
    ).format(value);
    return Semantics(
      button: true,
      label: '$title: $count, $caption',
      excludeSemantics: true,
      child: PressableScale(
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(title, style: theme.textTheme.labelLarge),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Icon(icon, color: color, size: AppSizes.iconMd),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CountUpText(
                    count,
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: color,
                    ),
                  ),
                  Text(caption, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A shortcut button in the dashboard's tool row.
class ToolTile extends StatelessWidget {
  const ToolTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressableScale(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.md,
              ),
              child: Column(
                children: [
                  Icon(icon, color: theme.colorScheme.primary),
                  const SizedBox(height: AppSpacing.xs),
                  // A short label: it shrinks a little instead of breaking
                  // inside a word ("Reminder-s") in a narrow tile.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: theme.textTheme.labelMedium),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays tiles out [perRow] to a row when they fit, otherwise fewer per row,
/// so labels never clip at large text sizes.
class AdaptiveTileGrid extends StatelessWidget {
  const AdaptiveTileGrid({
    super.key,
    required this.children,
    required this.minTileWidth,
    this.perRow = 2,
  });

  final List<Widget> children;
  final double minTileWidth;
  final int perRow;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = minTileWidth * textScale;
        var columns = perRow;
        while (columns > 1 &&
            (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns <
                needed) {
          columns--;
        }
        final width =
            (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
