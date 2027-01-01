import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/medicine.dart';
import '../state/medicines_providers.dart';
import '../widgets/dose_card.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The elderly person's medicines for today (`/elderly/medicines`), offline
/// first: the saved list shows with a note when the server cannot be reached.
class TodayMedicinesPage extends ConsumerWidget {
  const TodayMedicinesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final doses = ref.watch(todayDosesProvider);
    final controller = ref.read(todayDosesProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.todayMedicinesTitle),
        actions: [
          const AppLanguageToggle(),
          IconButton(
            tooltip: l10n.medicineAddTitle,
            icon: const Icon(Iconsax.add_circle),
            onPressed: () => context.push(AppPaths.elderlyMedicineNew),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
            child: AppStateSwitcher(
              state: ViewState.of(doses),
              child: switch (doses) {
                AsyncValue(valueOrNull: final value?) => RevealScope(
                  child: RefreshIndicator.adaptive(
                    onRefresh: controller.refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: StaggeredReveal.wrapAll([
                        if (value.fromCache) ...[
                          AppInlineMessage(
                            tone: AppMessageTone.info,
                            icon: Iconsax.cloud_cross,
                            message: l10n.offlineCachedBanner,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (value.value.isEmpty)
                          AppEmptyView(
                            icon: Iconsax.tick_circle,
                            message: l10n.todayMedicinesEmpty,
                          ),
                        for (final (i, dose) in value.value.indexed) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.md),
                          DoseCard(
                            key: ValueKey(dose.logId ?? 'waiting-$i'),
                            dose: dose,
                            offline: value.fromCache,
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
                AsyncValue(:final error?) => AppErrorView(
                  message: failureMessage(l10n, Failure.from(error)),
                  onRetry: () => ref.invalidate(todayDosesProvider),
                ),
                _ => AppSkeleton(
                  child: ListView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: const [
                      DoseCard(
                        dose: TodayDose(
                          name: 'Xxxxx Xxxxx',
                          dosage: 'x xxxxxx',
                          time: ClockTime(hour: 9, minute: 0),
                          status: DoseStatus.taken,
                        ),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
