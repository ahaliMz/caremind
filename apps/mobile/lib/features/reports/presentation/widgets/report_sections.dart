import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/animations/count_up_text.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../medicines/domain/medicine.dart';
import '../../domain/adherence_report.dart';

/// A titled card of the report.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ),
                if (trailing case final text?) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      text,
                      style: theme.textTheme.labelMedium,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}

/// The adherence score with its verdict and the dose counts.
class ScoreSection extends StatelessWidget {
  const ScoreSection({super.key, required this.report});

  final AdherenceReport report;

  static const _good = 85;
  static const _fair = 70;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status =
        theme.extension<AppStatusColors>() ?? AppStatusColors.fallback;
    final r = report;
    final (verdict, color) = r.adherenceRate >= _good
        ? (l10n.reportExcellent, status.good)
        : r.adherenceRate >= _fair
        ? (l10n.reportModerate, status.middling)
        : (l10n.reportPoor, status.bad);
    final counts = [
      (l10n.reportScheduled, r.totalDoses),
      (l10n.reportOnTime, r.takenDoses - r.lateDoses),
      (l10n.reportLate, r.lateDoses),
      (l10n.reportMissed, r.missedDoses),
    ];
    return ReportCard(
      title: l10n.reportScoreTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CountUpText(
            l10n.reportRate(r.adherenceRate),
            style: theme.textTheme.displayMedium?.copyWith(color: color),
          ),
          Text(
            verdict,
            style: theme.textTheme.titleSmall?.copyWith(color: color),
          ),
          Text(
            l10n.reportDoneOf(r.takenDoses, r.totalDoses),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (label, value) in counts)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CountUpText(
                      NumberFormat.decimalPattern(
                        context.l10n.localeName,
                      ).format(value),
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(label, style: theme.textTheme.bodySmall),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One row per day: weekday and doses taken out of scheduled.
class DailySection extends StatelessWidget {
  const DailySection({super.key, required this.days});

  final List<ReportDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    return ReportCard(
      title: l10n.reportDailyTitle,
      child: Column(
        children: [
          for (final day in days)
            Semantics(
              label: l10n.reportDaySemantics(
                DateFormat.EEEE(locale).format(day.date),
                day.taken,
                day.total,
              ),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat.MMMEd(locale).format(day.date),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            l10n.reportDayLine(day.taken, day.total),
                            style: theme.textTheme.labelMedium,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: LinearProgressIndicator(
                        value: day.total == 0 ? 0 : day.taken / day.total,
                        minHeight: AppSpacing.sm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Every dose of the week, newest first.
class LogSection extends StatelessWidget {
  const LogSection({super.key, required this.doses});

  final List<ReportDose> doses;

  static String statusLabel(AppLocalizations l10n, DoseStatus status) =>
      switch (status) {
        DoseStatus.taken => l10n.doseStatusTaken,
        DoseStatus.takenLate => l10n.doseStatusTakenLate,
        DoseStatus.missed => l10n.doseStatusMissed,
        DoseStatus.skipped => l10n.doseStatusSkipped,
        _ => l10n.doseStatusPending,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    return ReportCard(
      title: l10n.reportLogsTitle,
      trailing: l10n.reportLogsCount(doses.length),
      child: doses.isEmpty
          ? Text(l10n.reportLogsEmpty, style: theme.textTheme.bodyMedium)
          : Column(
              children: [
                for (final d in doses)
                  Padding(
                    key: ValueKey(d.id),
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                [
                                  d.medicine,
                                  d.dosage,
                                ].where((s) => s.isNotEmpty).join(' • '),
                                style: theme.textTheme.titleSmall,
                              ),
                              if (d.scheduledFor case final at?)
                                Text(
                                  DateFormat.MMMEd(locale).add_jm().format(at),
                                  style: theme.textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            statusLabel(l10n, d.status),
                            style: theme.textTheme.labelMedium,
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
