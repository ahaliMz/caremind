import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_bar_title.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../activities/presentation/state/activity_summary_provider.dart';
import '../../../activities/presentation/widgets/activity_summary_section.dart';
import '../../domain/mood.dart';
import '../state/mood_history_provider.dart';
import '../widgets/mood_charts.dart';

/// One elderly person's mood over 7 or 30 days. The two ranges are in-page tabs
/// with their own paths (/caregiver/mood/week, /caregiver/mood/month).
class CaregiverMoodPage extends StatefulWidget {
  const CaregiverMoodPage({
    super.key,
    required this.elderlyId,
    required this.range,
  });

  final int? elderlyId;
  final MoodRange range;

  @override
  State<CaregiverMoodPage> createState() => _CaregiverMoodPageState();
}

class _CaregiverMoodPageState extends State<CaregiverMoodPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: MoodRange.values.length,
    vsync: this,
    initialIndex: widget.range.index,
  )..addListener(_onTabChanged);

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    final range = MoodRange.values[_tabs.index];
    // The location follows the tab without adding back history (9C-D.2).
    if (range != widget.range) {
      context.replace(
        AppPaths.caregiverMood(elderlyId: widget.elderlyId, range: range),
      );
    }
  }

  @override
  void didUpdateWidget(CaregiverMoodPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tabs.index != widget.range.index) _tabs.index = widget.range.index;
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.moodTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.moodWeekTab),
            Tab(text: l10n.moodMonthTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          for (final range in MoodRange.values)
            _MoodRangeView(elderlyId: widget.elderlyId, range: range),
        ],
      ),
    );
  }
}

class _MoodRangeView extends ConsumerStatefulWidget {
  const _MoodRangeView({required this.elderlyId, required this.range});

  final int? elderlyId;
  final MoodRange range;

  @override
  ConsumerState<_MoodRangeView> createState() => _MoodRangeViewState();
}

class _MoodRangeViewState extends ConsumerState<_MoodRangeView>
    with AutomaticKeepAliveClientMixin {
  // Each tab keeps its scroll position while the page is open.
  @override
  bool get wantKeepAlive => true;

  MoodQuery get _query =>
      (elderlyId: widget.elderlyId, days: widget.range.days);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final history = ref.watch(moodHistoryProvider(_query));
    return AppStateSwitcher(
      state: ViewState.of(history),
      child: switch (history) {
        AsyncValue(valueOrNull: final value?) => RevealScope(
          child: RefreshIndicator.adaptive(
            onRefresh: () {
              ref.invalidate(activitySummaryProvider(_query));
              return ref.refresh(moodHistoryProvider(_query).future);
            },
            child: _MoodReport(
              history: value,
              range: widget.range,
              activities: ActivitySummarySection(
                elderlyId: widget.elderlyId,
                days: widget.range.days,
              ),
            ),
          ),
        ),
        AsyncValue(:final error?) => AppErrorView(
          message: failureMessage(context.l10n, Failure.from(error)),
          onRetry: () => ref.invalidate(moodHistoryProvider(_query)),
        ),
        _ => _MoodReportSkeleton(range: widget.range),
      },
    );
  }
}

class _MoodReportSkeleton extends StatelessWidget {
  const _MoodReportSkeleton({required this.range});

  final MoodRange range;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sample = MoodHistory(
      elderlyId: 0,
      elderlyName: 'xxxxxx xxxxx',
      days: [
        for (var i = range.days - 1; i >= 0; i--)
          MoodDay(
            date: today.subtract(Duration(days: i)),
            mood: Mood.good,
          ),
      ],
      goodDays: 1,
      okayDays: 1,
      lowDays: 1,
      lowStreak: 0,
    );
    return AppSkeleton(
      child: _MoodReport(history: sample, range: range, scrollable: false),
    );
  }
}

/// Name, low-mood warning, totals, chart with legend, their own words, day list.
class _MoodReport extends StatelessWidget {
  const _MoodReport({
    required this.history,
    required this.range,
    this.activities,
    this.scrollable = true,
  });

  final MoodHistory history;
  final MoodRange range;

  /// Loads by itself; left out of the skeleton.
  final Widget? activities;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final latest = history.latest;
    final note = latest?.note;
    return ListView(
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: StaggeredReveal.wrapAll([
        Text(history.elderlyName, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.md),
        if (history.lowStreak >= 2) ...[
          _LowStreakBanner(days: history.lowStreak),
          const SizedBox(height: AppSpacing.md),
        ],
        if (history.isEmpty) ...[
          Text(l10n.moodNoData, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
        ],
        MoodTotals(history: history),
        const SizedBox(height: AppSpacing.lg),
        if (range == MoodRange.week)
          MoodWeekStrip(days: history.days)
        else
          MoodMonthGrid(days: history.days),
        const SizedBox(height: AppSpacing.md),
        const MoodLegend(),
        if (note != null && latest != null && latest.fromChat) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.moodLatestNote(note),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
          Text(
            l10n.moodFromChat,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (activities case final section?) ...[
          const SizedBox(height: AppSpacing.xl),
          section,
        ],
        if (!history.isEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          MoodDayList(days: history.days),
        ],
      ]),
    );
  }
}

/// "Low for N days in a row": a status message with an icon, never colour alone.
class _LowStreakBanner extends StatelessWidget {
  const _LowStreakBanner({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(days);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Iconsax.heart5, color: scheme.onErrorContainer),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  context.l10n.moodLowStreak(count),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
