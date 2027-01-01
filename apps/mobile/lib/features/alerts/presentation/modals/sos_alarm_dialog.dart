import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_dialer.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/device_sos_alarm.dart';
import '../../domain/alert.dart';
import '../state/alerts_controller.dart';

/// The SOS alarm: who needs help, call them, stop the alarm and acknowledge.
/// `/caregiver/home/alerts/sos/:alertId`. Back does not close it (an alarm
/// must be answered); "silence" is the explicit close without acknowledging.
class SosAlarmDialog extends ConsumerStatefulWidget {
  const SosAlarmDialog({super.key, required this.alertId});

  final int alertId;

  @override
  ConsumerState<SosAlarmDialog> createState() => _SosAlarmDialogState();
}

class _SosAlarmDialogState extends ConsumerState<SosAlarmDialog> {
  bool _submitting = false;

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppPaths.caregiverAlerts);
    }
  }

  Future<void> _acknowledge(CareAlert alert, {bool thenCall = false}) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final failure = await ref
        .read(alertsControllerProvider.notifier)
        .acknowledge(alert);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _submitting = false);
      showAppSnackBar(context, failureMessage(context.l10n, failure));
      return;
    }
    _close();
    if (thenCall) await dialPhone(alert.patientPhone);
  }

  void _silence() {
    ref.read(sosAlarmProvider).silence(widget.alertId);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final alert = ref
        .watch(alertProvider((AlertKind.sos, widget.alertId)))
        .valueOrNull;
    final name = alert == null || alert.patientName.isEmpty
        ? l10n.alertsUnknownPerson
        : alert.patientName;
    final phone = alert?.patientPhone;
    return PopScope(
      canPop: false,
      child: AppDialogContent(
        icon: Iconsax.danger,
        title: l10n.sosBadge,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              alert == null || !alert.active
                  ? l10n.alertsStatusResolved
                  : l10n.sosBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          if (alert != null && alert.active) ...[
            if (phone != null)
              AppOutlinedButton(
                label: l10n.sosCall(phone),
                icon: Iconsax.call,
                onPressed: _submitting
                    ? null
                    : () => _acknowledge(alert, thenCall: true),
              ),
            AppFilledButton(
              label: l10n.sosStop,
              icon: Iconsax.tick_circle,
              destructive: true,
              isLoading: _submitting,
              onPressed: () => _acknowledge(alert),
            ),
            AppTextButton(label: l10n.sosLater, onPressed: _silence),
          ] else
            AppTextButton(label: l10n.close, onPressed: _silence),
        ],
      ),
    );
  }
}
