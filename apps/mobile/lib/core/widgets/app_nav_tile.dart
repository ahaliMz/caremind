import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../animations/pressable_scale.dart';
import '../theme/app_spacing.dart';

/// A row that opens a screen: icon, title, subtitle and a chevron or badge.
/// Used by menus (the More tab, drawers). Text wraps at large sizes.
class AppNavTile extends StatelessWidget {
  const AppNavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.badgeLabel,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  /// A short count shown instead of the chevron, with [badgeLabel] read aloud.
  final String? badge;
  final String? badgeLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = destructive ? scheme.error : scheme.primary;
    return PressableScale(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: destructive ? scheme.error : null,
                        ),
                      ),
                      if (subtitle case final text?)
                        Text(
                          text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (badge case final count?)
                  Semantics(
                    label: badgeLabel,
                    excludeSemantics: badgeLabel != null,
                    child: Badge(
                      label: Text(count),
                      backgroundColor: scheme.error,
                    ),
                  )
                else
                  Icon(
                    Iconsax.arrow_right_3,
                    size: AppSizes.iconSm,
                    color: scheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled group of [AppNavTile]s on one card.
class AppNavSection extends StatelessWidget {
  const AppNavSection({super.key, required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.labelLarge),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, tile) in tiles.indexed) ...[
                if (index > 0) const Divider(height: 1),
                tile,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
