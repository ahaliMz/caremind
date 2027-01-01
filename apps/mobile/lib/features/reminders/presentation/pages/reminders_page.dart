import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_time.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/reminder.dart';
import '../reminder_paths.dart';
import '../state/reminders_providers.dart';
import '../widgets/reminder_card.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// Health reminders. The caregiver's (`/caregiver/home/reminders`, nav bar
/// visible) and the elderly person's own (`/elderly/reminders`), offline-first.
class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key, required this.owner});

  final ReminderOwner owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reminders = ref.watch(remindersProvider);
    final controller = ref.read(remindersProvider.notifier);
    final caregiver = owner == ReminderOwner.caregiver;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.remindersTitle),
        actions: [
          if (!caregiver) ...[
            const AppLanguageToggle(),
            IconButton(
              tooltip: l10n.reminderAddTitle,
              icon: const Icon(Iconsax.timer_start),
              onPressed: () => context.push(owner.add),
            ),
          ],
        ],
      ),
      floatingActionButton: caregiver
          ? FloatingActionButton.extended(
              onPressed: () => context.push(owner.add),
              icon: const Icon(Iconsax.add),
              label: Text(l10n.reminderNew),
            )
          : null,
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.contentMaxWidth,
            ),
            child: AppStateSwitcher(
              state: ViewState.of(reminders),
              child: switch (reminders) {
                AsyncValue(valueOrNull: final value?) => RevealScope(
                  child: RefreshIndicator.adaptive(
                    onRefresh: controller.refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        caregiver ? AppSizes.fabClearance : AppSpacing.lg,
                      ),
                      children: StaggeredReveal.wrapAll([
                        if (value.fromCache) ...[
                          AppInlineMessage(
                            tone: AppMessageTone.info,
                            icon: Iconsax.cloud_cross,
                            message: l10n.reminderOfflineBanner,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (value.value.isEmpty)
                          AppEmptyView(
                            icon: Iconsax.timer_pause,
                            message: caregiver
                                ? l10n.remindersEmptyCaregiver
                                : l10n.remindersEmpty,
                          )
                        else
                          Text(
                            l10n.remindersActive(value.value.length),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        for (final (i, r) in value.value.indexed) ...[
                          const SizedBox(height: AppSpacing.md),
                          ReminderCard(
                            key: ValueKey(r.id ?? 'waiting-$i'),
                            reminder: r,
                            editPath: r.id == null || value.fromCache
                                ? null
                                : owner.edit(r.id!), // Null-checked just above.
                            deletePath: r.id == null || value.fromCache
                                ? null
                                : owner.delete(
                                    r.id!,
                                  ), // Null-checked just above.
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
                AsyncValue(:final error?) => AppErrorView(
                  message: failureMessage(l10n, Failure.from(error)),
                  onRetry: () => ref.invalidate(remindersProvider),
                ),
                _ => AppSkeleton(
                  child: ListView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: const [
                      ReminderCard(
                        reminder: HealthReminder(
                          id: 1,
                          title: 'Xxxxx xxxxxxx',
                          time: ClockTime(hour: 9, minute: 0),
                        ),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
