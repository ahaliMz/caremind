import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/animations/count_up_text.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/mood.dart';
import 'mood_visuals.dart';

String _localeName(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// Screen-reader and tooltip text for one day: "শুক্র, ১২ ডিসে: ভালো".
String _dayLabel(BuildContext context, MoodDay day) {
  final l10n = context.l10n;
  final date = DateFormat.MMMEd(_localeName(context)).format(day.date);
  return l10n.moodCellLabel(date, day.mood?.label(l10n) ?? l10n.moodNoEntry);
}

/// Seven days side by side: weekday, face, date. Today's label is bold.
class MoodWeekStrip extends StatelessWidget {
  const MoodWeekStrip({super.key, required this.days});

  final List<MoodDay> days;

  static const double _maxFace = 40;

  @override
  Widget build(BuildContext context) {
    final locale = _localeName(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, day) in days.indexed)
          Expanded(
            child: Tooltip(
              message: _dayLabel(context, day),
              child: Semantics(
                label: _dayLabel(context, day),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs,
                  ),
                  child: Column(
                    children: [
                      // Short fixed labels shrink instead of overflowing (9A-B.5).
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          DateFormat.E(locale).format(day.date),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: i == days.length - 1
                                ? FontWeight.w800
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      LayoutBuilder(
                        builder: (context, c) => MoodFace(
                          mood: day.mood,
                          size: c.maxWidth < _maxFace ? c.maxWidth : _maxFace,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          DateFormat.d(locale).format(day.date),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A month as a calendar: one column per weekday, a face per day.
class MoodMonthGrid extends StatelessWidget {
  const MoodMonthGrid({super.key, required this.days});

  final List<MoodDay> days;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final locale = _localeName(context);
    final theme = Theme.of(context);
    // Leading blanks so every column is one weekday (Saturday first, as in Bangladesh).
    final firstColumn = (days.first.date.weekday - DateTime.saturday) % 7;
    final weekdayHeaders = [
      for (var i = 0; i < 7; i++)
        days.first.date.subtract(Duration(days: firstColumn - i)),
    ];
    final cells = <MoodDay?>[
      ...List<MoodDay?>.filled(firstColumn, null),
      ...days,
    ];
    final rows = <List<MoodDay?>>[
      for (var i = 0; i < cells.length; i += 7)
        [
          ...cells.sublist(i, (i + 7).clamp(0, cells.length)),
          ...List<MoodDay?>.filled((i + 7 - cells.length).clamp(0, 7), null),
        ],
    ];
    return Column(
      children: [
        Row(
          children: [
            for (final d in weekdayHeaders)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat.E(locale).format(d),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                for (final day in row)
                  Expanded(
                    child: day == null
                        ? const SizedBox.shrink()
                        : Tooltip(
                            message: _dayLabel(context, day),
                            child: Semantics(
                              label: _dayLabel(context, day),
                              excludeSemantics: true,
                              child: Column(
                                children: [
                                  LayoutBuilder(
                                    builder: (context, c) => MoodFace(
                                      mood: day.mood,
                                      size: (c.maxWidth - AppSpacing.xs)
                                          .clamp(0.0, AppSizes.iconLg)
                                          .toDouble(),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      DateFormat.d(locale).format(day.date),
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// How many days were good, okay and low: three tiles, each with face, word and count.
class MoodTotals extends StatelessWidget {
  const MoodTotals({super.key, required this.history});

  final MoodHistory history;

  @override
  Widget build(BuildContext context) {
    final counts = {
      Mood.good: history.goodDays,
      Mood.okay: history.okayDays,
      Mood.low: history.lowDays,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, entry) in counts.entries.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _TotalTile(mood: entry.key, days: entry.value),
          ),
        ],
      ],
    );
  }
}

class _TotalTile extends StatelessWidget {
  const _TotalTile({required this.mood, required this.days});

  final Mood mood;
  final int days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final count = NumberFormat.decimalPattern(
      _localeName(context),
    ).format(days);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            MoodFace(mood: mood, size: AppSizes.iconLg),
            const SizedBox(height: AppSpacing.xs),
            Text(
              mood.label(l10n),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: CountUpText(
                l10n.moodDays(count),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What each face means (identity never by colour alone).
class MoodLegend extends StatelessWidget {
  const MoodLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        for (final mood in [...Mood.values, null])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoodFace(mood: mood, size: AppSizes.iconSm),
              const SizedBox(width: AppSpacing.xs),
              Text(
                mood?.label(l10n) ?? l10n.moodNoEntry,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
      ],
    );
  }
}

/// The same data as a list, newest first: the table view of the chart.
class MoodDayList extends StatelessWidget {
  const MoodDayList({super.key, required this.days});

  final List<MoodDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final answered = days.where((d) => d.mood != null).toList().reversed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.moodDayByDay, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final day in answered)
          if (day.mood case final mood?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat.MMMEd(_localeName(context)).format(day.date),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  MoodFace(mood: mood, size: AppSizes.iconMd),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      mood.label(l10n),
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
