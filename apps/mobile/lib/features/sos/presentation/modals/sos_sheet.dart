import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_dialer.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../state/sos_providers.dart';

/// Asking for emergency help (`/elderly/sos`): confirm, then the family is
/// alerted. When the alert cannot be sent, the person can call instead.
class SosSheet extends ConsumerWidget {
  const SosSheet({super.key});

  static const nationalEmergency = '999';

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    // Never wait for the vibration before alerting the family.
    unawaited(HapticFeedback.heavyImpact());
    final sent = await ref
        .read(sosControllerProvider.notifier)
        .send(confirmTitle: l10n.sosSentTitle, confirmBody: l10n.sosSent);
    if (!sent || !context.mounted) return;
    showAppSnackBar(context, l10n.sosSent);
    popOrGo(context, AppPaths.elderlyHome);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(sosControllerProvider);
    final contact = ref.watch(sosContactsProvider).valueOrNull?.firstOrNull;
    final failure = state.failure;
    return AppSheetContent(
      children: [
        Icon(
          Iconsax.warning_2,
          size: AppSizes.avatarLg,
          color: scheme.error,
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text(
            l10n.sosConfirmTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.sosConfirmBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        if (failure != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppInlineMessage(
            message: failure.isConnectivity
                ? l10n.sosFailedOffline
                : l10n.sosFailed,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppFilledButton(
          label: l10n.sosSend,
          icon: Iconsax.warning_2,
          destructive: true,
          isLoading: state.sending,
          onPressed: () => _send(context, ref),
        ),
        if (contact != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppOutlinedButton(
            label: l10n.sosCallContact(contact.name),
            icon: Iconsax.call,
            onPressed: () => dialPhone(contact.phone),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppOutlinedButton(
            label: l10n.sosCallEmergency,
            icon: Iconsax.hospital,
            onPressed: () => dialPhone(nationalEmergency),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppTextButton(
          label: l10n.sosCancel,
          onPressed: state.sending
              ? null
              : () => popOrGo(context, AppPaths.elderlyHome),
        ),
      ],
    );
  }
}
