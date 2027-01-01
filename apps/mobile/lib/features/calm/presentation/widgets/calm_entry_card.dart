import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock.dart';

/// The way into the calm space from the elderly home. In the evening, when
/// restlessness is common (sundowning), it speaks to that gently.
class CalmEntryCard extends ConsumerWidget {
  const CalmEntryCard({super.key});

  static const int _eveningFrom = 17;
  static const int _eveningUntil = 22;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hour = (ref.watch(nowProvider).valueOrNull ?? DateTime.now()).hour;
    final evening = hour >= _eveningFrom && hour < _eveningUntil;
    return PressableScale(
      child: Material(
        color: evening ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(
            color: evening ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: () => context.push(AppPaths.elderlyCalm),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  evening ? Iconsax.moon : Iconsax.wind,
                  color: scheme.primary,
                  size: AppSizes.iconLg,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        evening
                            ? l10n.calmEntryEveningTitle
                            : l10n.calmEntryTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        evening
                            ? l10n.calmEntryEveningBody
                            : l10n.calmEntryBody,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.calmEntryButton,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
