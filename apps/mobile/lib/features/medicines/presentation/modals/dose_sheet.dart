import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../state/medicines_providers.dart';
import '../widgets/dose_card.dart';

/// "Take this dose": one dose of today with its buttons. Where a medicine
/// reminder opens (`/elderly/medicines/dose/:logId`).
class DoseSheet extends ConsumerWidget {
  const DoseSheet({super.key, required this.logId});

  final int logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dose = ref.watch(todayDoseProvider(logId));
    final offline =
        ref.watch(todayDosesProvider).valueOrNull?.fromCache ?? false;
    return AppSheetContent(
      children: [
        AppStateSwitcher(
          state: ViewState.of(dose),
          child: switch (dose) {
            AsyncValue(valueOrNull: final value?) => DoseCard(
              dose: value,
              offline: offline,
            ),
            AsyncValue(hasValue: true) ||
            AsyncValue(hasError: true) => AppEmptyView(
              icon: Icons.search_off_rounded,
              message: l10n.doseNotFound,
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
