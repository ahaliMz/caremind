import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../domain/activity_summary.dart';
import '../state/activity_summary_provider.dart';

/// How active the elderly person was: brain exercises, old stories and the calm
/// space, each as "used on N days". A section of the caregiver's mood page.
class ActivitySummarySection extends ConsumerWidget {
  const ActivitySummarySection({
    super.key,
    required this.elderlyId,
    required this.days,
  });

  final int? elderlyId;
  final int days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = (elderlyId: elderlyId, days: days);
    final summary = ref.watch(activitySummaryProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.activitiesTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppStateSwitcher(
          state: ViewState.of(summary),
          child: switch (summary) {
            AsyncValue(valueOrNull: final value?) => _Rows(summary: value),
            // The mood above is still useful: only this section says it failed.
            AsyncValue(:final error?) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(failureMessage(l10n, Failure.from(error))),
                AppTextButton(
                  label: l10n.retry,
                  icon: Iconsax.refresh,
                  onPressed: () =>
                      ref.invalidate(activitySummaryProvider(query)),
                ),
              ],
            ),
            _ => const AppSkeleton(child: _Rows(summary: ActivitySummary())),
          },
        ),
      ],
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({required this.summary});

  final ActivitySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _Row(
          icon: Iconsax.game,
          label: l10n.brainTitle,
          days: summary.brainDays,
          detail: summary.brainTotal == 0
              ? null
              : l10n.activitiesBrainScore(
                  summary.brainCorrect,
                  summary.brainTotal,
                ),
        ),
        _Row(
          icon: Iconsax.gallery,
          label: l10n.activitiesStories,
          days: summary.storyDays,
        ),
        _Row(
          icon: Iconsax.wind,
          label: l10n.activitiesCalm,
          days: summary.calmDays,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.days,
    this.detail,
  });

  final IconData icon;
  final String label;
  final int days;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = this.detail;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodyLarge),
                  if (detail != null)
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: Text(
                days == 0 ? l10n.activitiesNone : l10n.activitiesDays(days),
                textAlign: TextAlign.end,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: days == 0 ? scheme.onSurfaceVariant : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
