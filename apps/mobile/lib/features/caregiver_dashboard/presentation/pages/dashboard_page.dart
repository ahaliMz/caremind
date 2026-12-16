import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/cached.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../alerts/presentation/state/alerts_controller.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../../care_space/domain/care_space.dart';
import '../../../care_space/presentation/state/care_space_providers.dart';
import '../../../mood/presentation/state/mood_history_provider.dart';
import '../../../mood/presentation/widgets/mood_summary_card.dart';
import '../../domain/dashboard_snapshot.dart';
import '../state/dashboard_providers.dart';
import '../widgets/dashboard_cards.dart';
import '../widgets/dashboard_tiles.dart';
import '../widgets/elderly_header_card.dart';
import '../../../../core/widgets/app_bar_title.dart';
import '../../../../core/utils/local_digits.dart';

/// The caregiver's home tab (`/caregiver/home`): urgent alerts first, then the
/// chosen elderly person's day at a glance.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  static Future<void> refresh(WidgetRef ref, int? elderlyId) async {
    ref
      ..invalidate(elderlyListProvider)
      ..invalidate(careSpaceProvider)
      ..invalidate(careMembersProvider)
      ..invalidate(moodHistoryProvider);
    await Future.wait([
      ref.refresh(dashboardProvider(elderlyId).future),
      ref.read(alertsControllerProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final name = (user?.firstName.isEmpty ?? true)
        ? l10n.dashboardCaregiverFallback
        : user!.firstName;
    final people = ref.watch(elderlyListProvider);
    final selected = ref.watch(selectedElderlyProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.dashboardTitle,
          subtitle: l10n.dashboardWelcome(name),
        ),
        actions: [
          const AppLanguageToggle(),
          IconButton(
            tooltip: l10n.assistantTooltip,
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => context.push(
              AppPaths.chat(ChatOwner.caregiver, elderlyId: selected?.id),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: AppStateSwitcher(
            state: ViewState.of(people),
            child: switch (people) {
              AsyncValue(valueOrNull: final value?) => RevealScope(
                child: _DashboardBody(people: value, selected: selected),
              ),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(elderlyListProvider),
              ),
              _ => const _DashboardSkeleton(),
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.people, required this.selected});

  final Cached<List<ElderlyMember>> people;
  final ElderlyMember? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final elderlyId = selected?.id;
    final snapshot = ref.watch(dashboardProvider(elderlyId));
    final alerts = ref.watch(activeAlertCountProvider);
    return RefreshIndicator.adaptive(
      onRefresh: () => DashboardPage.refresh(ref, elderlyId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Banners grow open when they appear instead of pushing the page.
          AppSizeReveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (alerts > 0) ...[
                  _AlertsBanner(count: alerts),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (people.fromCache) ...[
                  AppInlineMessage(
                    tone: AppMessageTone.info,
                    message: l10n.dashboardOffline,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (snapshot.valueOrNull?.aiOffline ?? false) ...[
                  AppInlineMessage(
                    tone: AppMessageTone.info,
                    icon: Icons.cloud_off_rounded,
                    message: l10n.dashboardAiFallback,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),
          StaggeredReveal(
            child: ElderlyHeaderCard(people: people.value, selected: selected),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppStateSwitcher(
            state: ViewState.of(snapshot),
            child: switch (snapshot) {
              AsyncValue(valueOrNull: final value?) => RevealScope(
                child: _Today(
                  snapshot: value,
                  elderlyId: elderlyId,
                  alerts: alerts,
                ),
              ),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(dashboardProvider(elderlyId)),
              ),
              _ => AppSkeleton(
                child: _Today(
                  snapshot: const DashboardSnapshot(
                    latestMemories: ['xxxxxxxxx xxxxxxx xxxxx'],
                  ),
                  elderlyId: elderlyId,
                  alerts: 0,
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _AlertsBanner extends StatelessWidget {
  const _AlertsBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;
    return Card(
      color: Color.alphaBlend(
        color.withValues(alpha: AppOpacity.tint),
        theme.colorScheme.surface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: color.withValues(alpha: AppOpacity.outline)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppPaths.caregiverAlerts),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: color,
                size: AppSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashboardAlertsBanner(count),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: color,
                      ),
                    ),
                    Text(
                      l10n.dashboardAlertsBannerHint,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.adaptive.arrow_forward, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// Metrics, tools, mood, the AI summary, reminders and the latest memories.
class _Today extends ConsumerWidget {
  const _Today({
    required this.snapshot,
    required this.elderlyId,
    required this.alerts,
  });

  final DashboardSnapshot snapshot;
  final int? elderlyId;
  final int alerts;

  static const double _minMetricWidth = 140;
  static const double _minToolWidth = 72;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final members = ref.watch(careMembersProvider).valueOrNull?.length ?? 0;
    final summary = l10n.localeName == 'en'
        ? snapshot.dailySummaryEn ?? snapshot.dailySummary
        : snapshot.dailySummary;
    void medicines() =>
        context.go(AppPaths.caregiverMedicines(elderlyId: elderlyId));
    void memories() =>
        context.go(AppPaths.caregiverMemories(elderlyId: elderlyId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: StaggeredReveal.wrapAll([
        AdaptiveTileGrid(
          minTileWidth: _minMetricWidth,
          children: [
            MetricTile(
              title: l10n.metricMedsTaken,
              value: snapshot.dosesTaken,
              caption: l10n.metricTodayDoses,
              icon: Icons.check_circle_outline_rounded,
              color: scheme.primary,
              onTap: medicines,
            ),
            MetricTile(
              title: l10n.metricMedsPending,
              value: snapshot.dosesPending,
              caption: l10n.metricTodayDoses,
              icon: Icons.schedule_rounded,
              color: scheme.tertiary,
              onTap: medicines,
            ),
            MetricTile(
              title: l10n.metricMemories,
              value: snapshot.totalMemories,
              caption: l10n.metricSavedMemories,
              icon: Icons.photo_library_outlined,
              color: scheme.secondary,
              onTap: memories,
            ),
            MetricTile(
              title: l10n.metricAlerts,
              value: alerts,
              caption: l10n.metricNeedsAttention,
              icon: Icons.warning_amber_rounded,
              color: alerts > 0 ? scheme.error : scheme.primary,
              onTap: () => context.push(AppPaths.caregiverAlerts),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AdaptiveTileGrid(
          perRow: 4,
          minTileWidth: _minToolWidth,
          children: [
            ToolTile(
              label: l10n.toolReminders,
              icon: Icons.alarm_rounded,
              onTap: () => context.push(
                AppPaths.caregiverReminders(elderlyId: elderlyId),
              ),
            ),
            ToolTile(
              label: l10n.toolReport,
              icon: Icons.description_outlined,
              onTap: () =>
                  context.push(AppPaths.caregiverReport(elderlyId: elderlyId)),
            ),
            ToolTile(
              label: l10n.toolAssistant,
              icon: Icons.auto_awesome_outlined,
              onTap: () => context.push(
                AppPaths.chat(ChatOwner.caregiver, elderlyId: elderlyId),
              ),
            ),
            ToolTile(
              label: l10n.toolTeam(members),
              icon: Icons.people_alt_outlined,
              onTap: () => context.go(AppPaths.caregiverMembers),
            ),
          ],
        ),
        if (elderlyId case final id?) ...[
          const SizedBox(height: AppSpacing.lg),
          MoodSummaryCard(elderlyId: id),
        ],
        if (summary != null) ...[
          const SizedBox(height: AppSpacing.lg),
          DashboardSection(
            title: l10n.dailySummaryTitle,
            icon: Icons.auto_awesome_outlined,
            child: Text(
              withLocalDigits(summary),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
        if (snapshot.reminders.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          DashboardSection(
            title: l10n.healthRemindersTitle,
            icon: Icons.notifications_active_outlined,
            actionLabel: l10n.manage,
            onAction: () =>
                context.push(AppPaths.caregiverReminders(elderlyId: elderlyId)),
            child: RemindersList(reminders: snapshot.reminders),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        DashboardSection(
          title: l10n.latestMemoriesTitle,
          icon: Icons.menu_book_outlined,
          actionLabel: l10n.viewAll,
          onAction: memories,
          child: LatestMemoriesList(memories: snapshot.latestMemories),
        ),
      ]),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const [
          ElderlyHeaderCard(
            people: [
              ElderlyMember(id: 1, firstName: 'Xxxxxx', lastName: 'Xxxx'),
            ],
            selected: null,
          ),
          SizedBox(height: AppSpacing.lg),
          _Today(snapshot: DashboardSnapshot(), elderlyId: null, alerts: 0),
        ],
      ),
    );
  }
}
