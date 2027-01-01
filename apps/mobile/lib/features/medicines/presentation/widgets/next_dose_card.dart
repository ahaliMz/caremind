import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../core/utils/clock_time_format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/medicine.dart';
import '../state/medicines_providers.dart';

/// The elderly home's medicine card: the next dose with a one-tap "I took it",
/// otherwise today's missed doses or "all done". Works offline from the saved
/// list.
class NextDoseCard extends ConsumerWidget {
  const NextDoseCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doses = ref.watch(todayDosesProvider);
    return AppStateSwitcher(
      state: ViewState.of(doses),
      child: switch (doses) {
        AsyncValue(valueOrNull: final value?) => _Loaded(
          doses: value.value,
          fromCache: value.fromCache,
        ),
        AsyncValue(:final error?) => AppInlineMessage(
          message: failureMessage(context.l10n, Failure.from(error)),
        ),
        _ => const AppSkeleton(
          child: _DoseCard(
            dose: TodayDose(
              name: 'Napa Extra 500 mg',
              status: DoseStatus.pending,
            ),
          ),
        ),
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.doses, required this.fromCache});

  final List<TodayDose> doses;
  final bool fromCache;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = doses
        .where((d) => d.status == DoseStatus.pending && d.logId != null)
        .firstOrNull;
    final missed = doses.where((d) => d.status == DoseStatus.missed).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fromCache) ...[
          AppInlineMessage(
            tone: AppMessageTone.info,
            icon: Iconsax.wifi_square,
            message: l10n.nextDoseOffline,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (next != null)
          _DoseCard(dose: next)
        else if (missed > 0)
          // Late doses must never be reported as "all done".
          _StatusLine(
            icon: Iconsax.warning_2,
            good: false,
            text: l10n.nextDoseMissed(missed),
          )
        else
          _StatusLine(
            icon: Iconsax.tick_circle,
            good: true,
            text: l10n.nextDoseAllDone,
          ),
      ],
    );
  }
}

class _DoseCard extends ConsumerWidget {
  const _DoseCard({required this.dose});

  final TodayDose dose;

  Future<void> _taken(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final recording = await ref
        .read(todayDosesProvider.notifier)
        .record(dose, DoseStatus.taken);
    if (!context.mounted) return;
    showAppSnackBar(context, switch (recording) {
      DoseRecording.saved => l10n.nextDoseRecorded,
      DoseRecording.waitingToSync => l10n.doseRecordedOffline,
      null => l10n.doseNotRecorded,
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final logId = dose.logId;
    // The controller rebuilds its state while recording, so watching it
    // updates the loader.
    ref.watch(todayDosesProvider);
    final recording =
        logId != null &&
        ref.read(todayDosesProvider.notifier).isRecording(logId);
    final label = [
      dose.name,
      if (dose.dosage.isNotEmpty) dose.dosage,
    ].join(' • ');
    return Card(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Iconsax.alarm, color: scheme.onTertiaryContainer),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.nextDoseTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                      Text(
                        switch (dose.time) {
                          final time? => l10n.nextDoseLine(
                            label,
                            formatClockTime(context, time),
                          ),
                          null => label,
                        },
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppFilledButton(
              label: l10n.nextDoseTaken,
              icon: Iconsax.tick_circle,
              isLoading: recording,
              onPressed: () => _taken(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.good,
    required this.text,
  });

  final IconData icon;
  final bool good;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppStatusColors.of(context);
    final color = good ? colors.good : colors.middling;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: AppOpacity.tint),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: AppOpacity.outline)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
