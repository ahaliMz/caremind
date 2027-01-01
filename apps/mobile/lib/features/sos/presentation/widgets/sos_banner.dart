import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';

/// The elderly home's emergency button: opens the SOS confirmation.
class SosBanner extends StatelessWidget {
  const SosBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PressableScale(
      child: Card(
        color: scheme.errorContainer,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppPaths.elderlySos),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: AppSizes.avatarLg / 2,
                  backgroundColor: scheme.error,
                  child: Icon(Iconsax.warning_2, color: scheme.onError),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.sosBannerTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                      Text(
                        l10n.sosBannerSub,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Iconsax.arrow_right_3,
                  color: scheme.onErrorContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
