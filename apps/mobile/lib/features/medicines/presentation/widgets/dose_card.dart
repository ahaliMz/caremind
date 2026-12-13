import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/medicine.dart';
import '../state/medicines_providers.dart';
import '../../../../core/utils/clock_time_format.dart';

/// One dose of today: what, when, its status, and the buttons to record it.
/// Edit and delete are offered only online, for a dose already on the server.
class DoseCard extends ConsumerWidget {
  const DoseCard({super.key, required this.dose, this.offline = false});

  final TodayDose dose;
  final bool offline;

  static String statusLabel(AppLocalizations l10n, DoseStatus status) =>
      switch (status) {
        DoseStatus.pending => l10n.doseStatusPending,
        DoseStatus.waitingToSync => l10n.doseStatusWaiting,
        DoseStatus.taken => l10n.doseStatusTaken,
        DoseStatus.takenLate => l10n.doseStatusTakenLate,
        DoseStatus.skipped => l10n.doseStatusSkipped,
        DoseStatus.missed => l10n.doseStatusMissed,
      };

  Future<void> _record(
    BuildContext context,
    WidgetRef ref,
    DoseStatus status,
  ) async {
    final l10n = context.l10n;
    final failure = await ref
        .read(todayDosesProvider.notifier)
        .record(dose, status);
    if (!context.mounted) return;
    showAppSnackBar(context, switch (failure) {
      null => l10n.doseRecorded,
      Failure(isConnectivity: true) => l10n.doseNotRecordedOffline,
      _ => l10n.doseNotRecorded,
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    ref.watch(todayDosesProvider);
    final logId = dose.logId;
    final recording =
        logId != null &&
        ref.read(todayDosesProvider.notifier).isRecording(logId);
    final status = dose.status;
    final accent = switch (status) {
      DoseStatus.taken || DoseStatus.takenLate => scheme.primary,
      DoseStatus.missed => scheme.error,
      DoseStatus.pending => scheme.tertiary,
      DoseStatus.skipped || DoseStatus.waitingToSync => scheme.onSurfaceVariant,
    };
    final canChange = !offline && logId != null && dose.medicineId != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.medication_rounded,
                  color: accent,
                  size: AppSizes.iconLg,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dose.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (dose.dosage.isNotEmpty)
                        Text(
                          l10n.doseDosage(dose.dosage),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      if (dose.time case final time?)
                        Text(
                          l10n.doseTime(formatClockTime(context, time)),
                          style: theme.textTheme.titleSmall,
                        ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        statusLabel(l10n, status),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canChange)
                  PopupMenuButton<bool>(
                    tooltip: l10n.medicineActions,
                    onSelected: (edit) => context.push(
                      edit
                          ? AppPaths.elderlyDoseEdit(logId)
                          : AppPaths.elderlyDoseDelete(logId),
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: true,
                        child: Text(l10n.medicineEdit),
                      ),
                      PopupMenuItem(
                        value: false,
                        child: Text(l10n.medicineDelete),
                      ),
                    ],
                  ),
              ],
            ),
            if (logId != null && status == DoseStatus.pending) ...[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  AppFilledButton(
                    label: l10n.doseTake,
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: recording,
                    onPressed: () => _record(context, ref, DoseStatus.taken),
                  ),
                  AppOutlinedButton(
                    label: l10n.doseSkip,
                    icon: Icons.cancel_outlined,
                    onPressed: recording
                        ? null
                        : () => _record(context, ref, DoseStatus.skipped),
                  ),
                ],
              ),
            ],
            if (logId != null && status == DoseStatus.missed) ...[
              const SizedBox(height: AppSpacing.md),
              AppFilledButton(
                label: l10n.doseTookLate,
                icon: Icons.check_circle_outline_rounded,
                isLoading: recording,
                onPressed: () => _record(context, ref, DoseStatus.takenLate),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
