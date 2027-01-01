import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/animations/count_up_text.dart';
import '../../../../core/animations/fade_through_switcher.dart';
import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/local_digits.dart';
import '../../../../core/utils/phone_dialer.dart';
import '../../../../core/widgets/app_bar_title.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_select_chip.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../care_space/presentation/state/care_space_providers.dart';
import '../../data/reports_repository_impl.dart';
import '../../domain/adherence_report.dart';
import '../state/report_providers.dart';
import '../widgets/report_sections.dart';

/// The 7-day adherence report (`/caregiver/home/report?elderly=`): the person
/// is chosen with chips and kept in the link.
class AdherenceReportPage extends ConsumerWidget {
  const AdherenceReportPage({super.key, this.elderlyId});

  final int? elderlyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final people =
        ref.watch(elderlyListProvider).valueOrNull?.value ?? const [];
    final id = elderlyId ?? (people.isEmpty ? null : people.first.id);
    final report = ref.watch(adherenceReportProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.reportTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Iconsax.refresh),
            onPressed: () => ref.invalidate(adherenceReportProvider(id)),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (people.length > 1) ...[
                Text(
                  l10n.reportChoosePerson,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final p in people)
                      AppSelectChip(
                        key: ValueKey(p.id),
                        label: p.fullName.isEmpty
                            ? l10n.alertsUnknownPerson
                            : p.fullName,
                        selected: p.id == id,
                        onSelected: () => context.replace(
                          AppPaths.caregiverReport(elderlyId: p.id),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              // Another person swaps the whole report pane (9D-B.2).
              FadeThroughSwitcher(
                index: people.indexWhere((p) => p.id == id),
                child: AppStateSwitcher(
                  state: ViewState.of(report),
                  child: switch (report) {
                    AsyncValue(valueOrNull: final value?) => RevealScope(
                      child: _Report(report: value, elderlyId: id),
                    ),
                    AsyncValue(:final error?) => AppErrorView(
                      message: failureMessage(l10n, Failure.from(error)),
                      onRetry: () =>
                          ref.invalidate(adherenceReportProvider(id)),
                    ),
                    _ => const AppSkeleton(
                      child: IgnorePointer(
                        child: _Report(
                          report: AdherenceReport(
                            patientName: 'Xxxxx Xxxxxxx',
                            spaceName: 'Xxxxx Xxxxxx',
                            totalDoses: 14,
                            takenDoses: 12,
                            adherenceRate: 86,
                          ),
                          elderlyId: null,
                        ),
                      ),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report, required this.elderlyId});

  final AdherenceReport report;
  final int? elderlyId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final r = report;
    final recommendation = l10n.localeName.startsWith('en')
        ? r.recommendationEn
        : withLocalDigits(r.recommendationBn);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: StaggeredReveal.wrapAll([
        Text(
          r.patientName.isEmpty ? l10n.alertsUnknownPerson : r.patientName,
          style: theme.textTheme.headlineSmall,
        ),
        Text(
          [
            r.spaceName,
            l10n.reportLastWeek,
          ].where((s) => s.isNotEmpty).join(' • '),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        _PdfButton(elderlyId: elderlyId),
        const SizedBox(height: AppSpacing.lg),
        ScoreSection(report: r),
        if (recommendation.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          ReportCard(
            title: l10n.reportAiTitle,
            child: Text(recommendation, style: theme.textTheme.bodyMedium),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        ReportCard(
          title: l10n.reportSafetyTitle,
          child: Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (label, value) in [
                (l10n.reportConfusion, r.confusionCount),
                (l10n.reportSos, r.sosCount),
              ])
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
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
        ),
        if (r.days.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          DailySection(days: r.days),
        ],
        const SizedBox(height: AppSpacing.lg),
        LogSection(doses: r.doses),
      ]),
    );
  }
}

/// Opens the doctor's PDF in the browser through a short-lived link.
class _PdfButton extends ConsumerStatefulWidget {
  const _PdfButton({required this.elderlyId});

  final int? elderlyId;

  @override
  ConsumerState<_PdfButton> createState() => _PdfButtonState();
}

class _PdfButtonState extends ConsumerState<_PdfButton> {
  bool _busy = false;

  Future<void> _open() async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    var opened = false;
    try {
      final uri = await ref
          .read(reportsRepositoryProvider)
          .pdfLink(elderlyId: widget.elderlyId);
      opened = await openInBrowser(uri);
    } on Failure {
      opened = false;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(
      context,
      opened ? l10n.reportPdfOpened : l10n.reportPdfFailed,
    );
  }

  @override
  Widget build(BuildContext context) => AppFilledButton(
    label: context.l10n.reportPdf,
    icon: Iconsax.document_download,
    isLoading: _busy,
    onPressed: _open,
  );
}
