import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_dialer.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/alert.dart';
import '../state/alerts_controller.dart';
import 'alert_texts.dart';

/// One alert: what happened, whether it still needs attention, and the
/// call and acknowledge actions while it is active.
class AlertCard extends ConsumerWidget {
  const AlertCard({super.key, required this.alert, this.onOpen});

  final CareAlert alert;

  /// Opens the alert's detail; null when it has none.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final urgent = alert.kind == AlertKind.sos;
    final accent = !alert.active
        ? scheme.onSurfaceVariant
        : urgent
        ? scheme.error
        : scheme.tertiary;
    final detail = alertDetail(l10n, alert);
    final controller = ref.read(alertsControllerProvider.notifier);
    ref.watch(alertsControllerProvider);
    return PressableScale(
      child: Card(
        color: alert.active
            ? Color.alphaBlend(
                accent.withValues(alpha: AppOpacity.tint),
                scheme.surface,
              )
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: alert.active
                ? accent.withValues(alpha: AppOpacity.outline)
                : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      !alert.active
                          ? Icons.check_circle_outline_rounded
                          : urgent
                          ? Icons.warning_amber_rounded
                          : Icons.info_outline_rounded,
                      color: accent,
                      size: AppSizes.iconLg,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            alertTitle(l10n, alert),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            alert.active
                                ? l10n.alertsStatusActive
                                : l10n.alertsStatusResolved,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (detail != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    detail,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                if (alert.active) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    alignment: WrapAlignment.end,
                    children: [
                      if (alert.patientPhone case final phone?)
                        AppOutlinedButton(
                          label: l10n.alertsCall,
                          icon: Icons.call_outlined,
                          onPressed: () => dialPhone(phone),
                        ),
                      AppFilledButton(
                        label: l10n.alertsAcknowledge,
                        icon: Icons.check_circle_outline_rounded,
                        destructive: urgent,
                        isLoading: controller.isAcknowledging(alert),
                        onPressed: () async {
                          final failure = await controller.acknowledge(alert);
                          if (!context.mounted) return;
                          showAppSnackBar(
                            context,
                            failure == null
                                ? l10n.alertsAcknowledged
                                : failureMessage(l10n, failure),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
