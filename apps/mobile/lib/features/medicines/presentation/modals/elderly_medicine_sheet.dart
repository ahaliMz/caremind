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
import '../../domain/medicine.dart';
import '../state/medicine_editor.dart';
import '../state/medicines_providers.dart';
import '../widgets/medicine_form.dart';

/// The elderly person's own add or edit form: `/elderly/medicines/new` and
/// `/elderly/medicines/edit/:logId`. Adding works offline (queued, with an
/// alarm set at once).
class ElderlyMedicineSheet extends ConsumerWidget {
  const ElderlyMedicineSheet({super.key, this.logId});

  /// The dose whose medicine is edited; null to add a new medicine.
  final int? logId;

  void _done(BuildContext context, String message) {
    showAppSnackBar(context, message);
    popOrGo(context, AppPaths.elderlyMedicines);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(medicineEditorProvider(MedicineOwner.elderly));
    final editor = ref.read(
      medicineEditorProvider(MedicineOwner.elderly).notifier,
    );
    final id = logId;
    if (id == null) {
      return AppSheetContent(
        title: l10n.medicineAddTitle,
        children: [
          MedicineForm(
            state: state,
            multipleTimes: false,
            submitLabel: l10n.medicineSave,
            onSubmit: (draft) async {
              final result = await editor.add(draft);
              if (!context.mounted) return;
              switch (result) {
                case MedicineSaved():
                  _done(context, l10n.medicineSavedWithAlarm);
                case MedicineQueued():
                  _done(context, l10n.medicineQueued);
                case null:
                  break;
              }
            },
          ),
        ],
      );
    }
    final dose = ref.watch(todayDoseProvider(id));
    return AppSheetContent(
      title: l10n.medicineEditTitle,
      children: [
        AppStateSwitcher(
          state: ViewState.of(dose),
          child: switch (dose) {
            AsyncValue(valueOrNull: final value?)
                when value.medicineId != null =>
              MedicineForm(
                state: state,
                multipleTimes: false,
                submitLabel: l10n.medicineSaveChanges,
                initial: MedicineDraft(
                  name: value.name,
                  dosage: value.dosage,
                  instructions: value.instructions,
                  times: [?value.time],
                ),
                onSubmit: (draft) async {
                  final saved = await editor.update(
                    value.medicineId!, // Checked by the `when` above.
                    draft,
                    scheduleId: value.scheduleId,
                  );
                  if (saved && context.mounted) {
                    _done(context, l10n.medicineUpdated);
                  }
                },
              ),
            AsyncValue(hasValue: true) => AppEmptyView(
              icon: Iconsax.search_zoom_out,
              message: l10n.doseNotFound,
            ),
            _ => const AppFormSkeleton(),
          },
        ),
      ],
    );
  }
}
