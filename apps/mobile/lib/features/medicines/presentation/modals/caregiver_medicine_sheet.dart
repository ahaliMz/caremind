import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../care_space/presentation/state/care_space_providers.dart';
import '../../domain/medicine.dart';
import '../state/medicine_editor.dart';
import '../state/medicines_providers.dart';
import '../widgets/medicine_form.dart';

/// The caregiver's add or edit form: `/caregiver/medicines/new` and
/// `/caregiver/medicines/:medicineId/edit`.
class CaregiverMedicineSheet extends ConsumerWidget {
  const CaregiverMedicineSheet({super.key, this.medicineId});

  /// Null to add a new medicine.
  final int? medicineId;

  void _done(BuildContext context, String message) {
    showAppSnackBar(context, message);
    popOrGo(context, AppPaths.caregiverMedicinesRoot);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(medicineEditorProvider(MedicineOwner.caregiver));
    final editor = ref.read(
      medicineEditorProvider(MedicineOwner.caregiver).notifier,
    );
    final id = medicineId;
    if (id == null) {
      final people = ref.watch(elderlyListProvider).valueOrNull?.value ?? [];
      return AppSheetContent(
        title: l10n.medicineAddTitle,
        children: [
          if (people.isEmpty)
            AppEmptyView(
              icon: Iconsax.user_add,
              message: l10n.medicineNoElderly,
            )
          else
            MedicineForm(
              state: state,
              people: people,
              submitLabel: l10n.medicineSave,
              onSubmit: (draft) async {
                final result = await editor.add(
                  draft,
                  needsPerson: people.length > 1,
                );
                if (result != null && context.mounted) {
                  _done(context, l10n.medicineSaved);
                }
              },
            ),
        ],
      );
    }
    final medicine = ref.watch(caregiverMedicineProvider(id));
    return AppSheetContent(
      title: l10n.medicineEditTitle,
      children: [
        AppStateSwitcher(
          state: ViewState.of(medicine),
          child: switch (medicine) {
            AsyncValue(valueOrNull: final value?) => MedicineForm(
              state: state,
              multipleTimes: false,
              submitLabel: l10n.medicineSaveChanges,
              initial: MedicineDraft(
                elderlyId: value.elderlyId,
                name: value.name,
                dosage: value.dosage,
                instructions: value.instructions,
                times: [for (final s in value.schedules.take(1)) s.time],
              ),
              onSubmit: (draft) async {
                final saved = await editor.update(
                  id,
                  draft,
                  scheduleId: value.schedules.firstOrNull?.id,
                );
                if (saved && context.mounted) {
                  _done(context, l10n.medicineUpdated);
                }
              },
            ),
            AsyncValue(hasValue: true) => AppEmptyView(
              icon: Iconsax.search_zoom_out,
              message: l10n.medicineNotFound,
            ),
            _ => const AppFormSkeleton(),
          },
        ),
      ],
    );
  }
}
