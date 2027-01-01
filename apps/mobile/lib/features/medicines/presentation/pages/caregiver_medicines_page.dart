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
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/medicine.dart';
import '../state/medicines_providers.dart';
import '../widgets/caregiver_medicine_card.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The caregiver's Medicine tab (`/caregiver/medicines`): every medicine of
/// the care space, with add, edit and delete.
class CaregiverMedicinesPage extends ConsumerWidget {
  const CaregiverMedicinesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final medicines = ref.watch(caregiverMedicinesProvider);
    Future<void> refresh() => ref.refresh(caregiverMedicinesProvider.future);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.medicineManagerTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Iconsax.refresh),
            onPressed: () => ref.invalidate(caregiverMedicinesProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppPaths.caregiverMedicineNew),
        icon: const Icon(Iconsax.add),
        label: Text(l10n.medicineNew),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: AppStateSwitcher(
            state: ViewState.of(medicines),
            child: switch (medicines) {
              AsyncValue(valueOrNull: final value?) => RevealScope(
                child: RefreshIndicator.adaptive(
                  onRefresh: refresh,
                  child: value.isEmpty
                      ? _ScrollableEmpty(
                          child: AppEmptyView(
                            icon: Iconsax.health,
                            message:
                                '${l10n.medicinesEmptyTitle}\n${l10n.medicinesEmptyBody}',
                          ),
                        )
                      : _MedicineList(medicines: value),
                ),
              ),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(caregiverMedicinesProvider),
              ),
              _ => const AppSkeleton(
                child: _MedicineList(
                  scrollable: false,
                  medicines: [
                    Medicine(id: 1, name: 'Xxxxx Xxxxx', dosage: 'xxx xxxxxxx'),
                    Medicine(id: 2, name: 'Xxxxxxx', dosage: 'xxx xxxxxxx'),
                  ],
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _MedicineList extends StatelessWidget {
  const _MedicineList({required this.medicines, this.scrollable = true});

  final List<Medicine> medicines;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      // The last card stays clear of the "New medicine" button.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSizes.fabClearance,
      ),
      itemCount: medicines.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) => StaggeredReveal(
        key: ValueKey(medicines[i].id),
        child: CaregiverMedicineCard(medicine: medicines[i]),
      ),
    );
  }
}

/// An empty state that still allows pull-to-refresh.
class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    ),
  );
}
