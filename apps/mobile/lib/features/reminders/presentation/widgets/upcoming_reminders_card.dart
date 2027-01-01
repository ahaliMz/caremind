import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_time_format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../state/reminders_providers.dart';

/// The elderly home's reminder card: the first few active reminders with a
/// way to manage them. Hidden while there are none.
class UpcomingRemindersCard extends ConsumerWidget {
  const UpcomingRemindersCard({super.key});

  static const _shown = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reminders = ref.watch(remindersProvider).valueOrNull?.value ?? [];
    // Grows open when the first reminders arrive instead of pushing the page.
    return AppSizeReveal(
      child: reminders.isEmpty
          ? const SizedBox(width: double.infinity)
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Iconsax.notification,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.upcomingRemindersTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                    for (final r in reminders.take(_shown))
                      Padding(
                        key: ValueKey(r.id ?? r.title),
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                r.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyLarge,
                              ),
                            ),
                            if (r.time case final time?) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: Text(
                                  formatClockTime(context, time),
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppTextButton(
                        label: l10n.upcomingRemindersManage,
                        icon: Iconsax.arrow_right_3,
                        onPressed: () =>
                            context.push(AppPaths.elderlyReminders),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
