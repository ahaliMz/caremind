import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/alert.dart';
import '../state/alerts_controller.dart';
import '../widgets/alert_card.dart';

/// One confusion or missed-dose alert, opened from the list or a
/// notification: `/caregiver/home/alerts/confusion/:id` and `.../missed/:id`.
class AlertDetailSheet extends ConsumerWidget {
  const AlertDetailSheet({super.key, required this.kind, required this.id});

  final AlertKind kind;
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final alert = ref.watch(alertProvider((kind, id)));
    return AppSheetContent(
      children: [
        AppStateSwitcher(
          state: ViewState.of(alert),
          child: switch (alert) {
            AsyncValue(valueOrNull: final value?) => AlertCard(alert: value),
            AsyncValue(hasValue: true) => AppEmptyView(
              icon: Iconsax.search_zoom_out,
              message: l10n.alertsNotFound,
            ),
            AsyncValue(:final error?) => AppErrorView(
              message: failureMessage(l10n, Failure.from(error)),
              onRetry: () => ref.invalidate(alertsControllerProvider),
            ),
            _ => const AppFormSkeleton(fields: 2),
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextButton(label: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}
