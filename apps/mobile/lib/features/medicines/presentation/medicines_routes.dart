import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import 'modals/caregiver_medicine_sheet.dart';
import 'modals/delete_medicine_dialog.dart';
import 'modals/dose_sheet.dart';
import 'modals/elderly_medicine_sheet.dart';
import 'pages/caregiver_medicines_page.dart';
import 'pages/today_medicines_page.dart';
import 'state/medicine_editor.dart';
import 'state/medicines_providers.dart';

int _id(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '') ?? 0;

/// The caregiver's Medicine tab root and its forms (literal `new` before the
/// `:medicineId` routes).
GoRoute caregiverMedicinesRoute() => appRoute(
  path: AppPaths.caregiverMedicinesRoot,
  builder: (_, _) => const CaregiverMedicinesPage(),
  routes: [
    appSheetRoute(
      path: 'new',
      builder: (_, _) => const CaregiverMedicineSheet(),
      routes: [timePickerRoute()],
    ),
    appSheetRoute(
      path: ':medicineId/edit',
      builder: (_, s) =>
          CaregiverMedicineSheet(medicineId: _id(s, 'medicineId')),
      routes: [timePickerRoute()],
    ),
    appDialogRoute(
      path: ':medicineId/delete',
      builder: (_, s) => Consumer(
        builder: (context, ref, _) {
          final id = _id(s, 'medicineId');
          final medicine = ref.watch(caregiverMedicineProvider(id)).valueOrNull;
          return DeleteMedicineDialog(
            owner: MedicineOwner.caregiver,
            medicineId: medicine?.id,
            name: medicine?.name ?? '',
            parentPath: AppPaths.caregiverMedicinesRoot,
          );
        },
      ),
    ),
  ],
);

/// `medicines` under the elderly home, with the dose sheet a medicine
/// reminder opens, and the add, edit and delete forms.
GoRoute elderlyMedicinesRoute() => appRoute(
  path: 'medicines',
  showBottomNav: false,
  builder: (_, _) => const TodayMedicinesPage(),
  routes: [
    appSheetRoute(
      path: 'new',
      builder: (_, _) => const ElderlyMedicineSheet(),
      routes: [timePickerRoute()],
    ),
    appSheetRoute(
      path: 'dose/:logId',
      builder: (_, s) => DoseSheet(logId: _id(s, 'logId')),
    ),
    appSheetRoute(
      path: 'schedule/:scheduleId',
      builder: (_, s) =>
          DoseSheet.forSchedule(scheduleId: _id(s, 'scheduleId')),
    ),
    appSheetRoute(
      path: 'edit/:logId',
      builder: (_, s) => ElderlyMedicineSheet(logId: _id(s, 'logId')),
      routes: [timePickerRoute()],
    ),
    appDialogRoute(
      path: 'delete/:logId',
      builder: (_, s) => Consumer(
        builder: (context, ref, _) {
          final dose = ref
              .watch(todayDoseProvider(_id(s, 'logId')))
              .valueOrNull;
          return DeleteMedicineDialog(
            owner: MedicineOwner.elderly,
            medicineId: dose?.medicineId,
            name: dose?.name ?? '',
            parentPath: AppPaths.elderlyMedicines,
            scheduleIds: [?dose?.scheduleId],
          );
        },
      ),
    ),
  ],
);
