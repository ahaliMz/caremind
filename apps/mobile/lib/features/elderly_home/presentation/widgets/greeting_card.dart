import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock.dart';
import '../../../auth/presentation/state/session_controller.dart';

/// "Good morning, Rahim": greets by the time of day on this phone.
class GreetingCard extends ConsumerWidget {
  const GreetingCard({super.key});

  static String greeting(AppLocalizations l10n, int hour, String name) =>
      switch (hour) {
        >= 5 && < 12 => l10n.homeGreetingMorning(name),
        >= 12 && < 17 => l10n.homeGreetingAfternoon(name),
        >= 17 && < 20 => l10n.homeGreetingEvening(name),
        _ => l10n.homeGreetingNight(name),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(currentUserProvider);
    final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
    final first = user?.firstName ?? '';
    final name = first.isEmpty ? l10n.homeNameFallback : first;
    return Card(
      color: scheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppSizes.avatarLg / 2,
              backgroundColor: scheme.onPrimary,
              child: Icon(Iconsax.user5, color: scheme.primary),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      greeting(l10n, now.hour, name),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.homeHelpPrompt,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
