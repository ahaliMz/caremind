import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../domain/mood.dart';
import '../state/mood_history_provider.dart';
import 'mood_charts.dart';
import 'mood_visuals.dart';

/// The selected elderly person's last 7 days of mood, on the caregiver's home.
class MoodSummaryCard extends ConsumerWidget {
  const MoodSummaryCard({super.key, required this.elderlyId});

  final int elderlyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final query = (elderlyId: elderlyId, days: MoodRange.week.days);
    final history = ref.watch(moodHistoryProvider(query));
    final data = history.valueOrNull;
    return PressableScale(
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () =>
              context.push(AppPaths.caregiverMood(elderlyId: elderlyId)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Iconsax.emoji_happy, color: scheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        l10n.moodSummaryTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Icon(
                      Iconsax.arrow_right_3,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (data != null) ...[
                  MoodWeekStrip(days: data.days),
                  if (data.lowStreak >= 2) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MoodFace(
                          mood: data.days.last.mood,
                          size: AppSizes.iconSm,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.moodLowStreak(
                              NumberFormat.decimalPattern(
                                Localizations.localeOf(context).toLanguageTag(),
                              ).format(data.lowStreak),
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ] else if (history.hasError)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.errorGeneric,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(moodHistoryProvider(query)),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            AppSizes.minTouchTarget,
                            AppSizes.minTouchTarget,
                          ),
                        ),
                        child: Text(l10n.retry),
                      ),
                    ],
                  )
                else
                  AppSkeleton(
                    child: MoodWeekStrip(
                      days: [
                        for (var i = 0; i < MoodRange.week.days; i++)
                          MoodDay(
                            date: DateTime(2026).add(Duration(days: i)),
                            mood: Mood.okay,
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.moodSeeDetails,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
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
