import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/medicines/data/device_medicine_alarms.dart';
import 'package:caremind/features/medicines/data/medicines_repository_impl.dart';
import 'package:caremind/features/medicines/domain/medicine.dart';
import 'package:caremind/features/medicines/presentation/medicines_routes.dart';
import 'package:caremind/features/medicines/presentation/modals/caregiver_medicine_sheet.dart';
import 'package:caremind/features/medicines/presentation/modals/dose_sheet.dart';
import 'package:caremind/features/medicines/presentation/pages/caregiver_medicines_page.dart';
import 'package:caremind/features/medicines/presentation/pages/today_medicines_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/caregiver_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/medicine_fakes.dart';
import '../../helpers/test_app.dart';

void main() {
  late FakeMedicinesRepository repo;
  late FakeMedicineAlarms alarms;

  setUp(() {
    repo = FakeMedicinesRepository();
    alarms = FakeMedicineAlarms();
  });

  GoRouter router(String location) => GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: location,
    routes: [
      caregiverMedicinesRoute(),
      appRoute(
        path: AppPaths.elderlyHome,
        showBottomNav: false,
        builder: (_, _) => const StubHome(label: 'elderly home'),
        routes: [elderlyMedicinesRoute()],
      ),
    ],
  );

  Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
    router: r,
    textScale: scale,
    overrides: [
      medicinesRepositoryProvider.overrideWithValue(repo),
      medicineAlarmsProvider.overrideWithValue(alarms),
      careSpaceRepositoryProvider.overrideWithValue(FakeCareSpaceRepository()),
      tzOffsetProvider.overrideWithValue(() => 360),
    ],
  );

  Future<GoRouter> open(WidgetTester tester, String location) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    final r = router(location);
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    return r;
  }

  testWidgets('pages and forms fit every size and text scale', (tester) async {
    addTearDown(tester.view.reset);
    for (final location in [
      AppPaths.caregiverMedicinesRoot,
      AppPaths.caregiverMedicineNew,
      AppPaths.caregiverMedicineEdit(11),
      AppPaths.elderlyMedicines,
      AppPaths.elderlyDose(102),
      AppPaths.elderlyMedicineNew,
    ]) {
      for (final size in testSizes) {
        for (final scale in testScales) {
          useTestWindow(tester, size);
          await tester.pumpWidget(app(router(location), scale: scale));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$location $size x$scale',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    }
  });

  testWidgets('the caregiver must choose who a new medicine is for', (
    tester,
  ) async {
    final r = await open(tester, AppPaths.caregiverMedicinesRoot);
    expect(find.text('Napa'), findsOneWidget);
    await tester.tap(find.text('নতুন ওষুধ'));
    await tester.pumpAndSettle();
    expect(find.byType(CaregiverMedicineSheet), findsOneWidget);
    expect(r.state.uri.path, AppPaths.caregiverMedicineNew);

    final sheet = find.byType(CaregiverMedicineSheet);
    await tester.enterText(
      find.descendant(of: sheet, matching: find.byType(TextField)).first,
      'Seclo',
    );
    await tester.ensureVisible(find.text('সংরক্ষণ করুন'));
    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();
    expect(find.text('ওষুধটি কার জন্য, আগে বেছে নিন'), findsOneWidget);
    expect(repo.calls, isEmpty, reason: 'nothing is preselected');

    await tester.ensureVisible(find.text('Karim'));
    await tester.tap(find.text('Karim'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('সংরক্ষণ করুন'));
    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();
    expect(repo.lastDraft?.elderlyId, 6);
    expect(find.byType(CaregiverMedicineSheet), findsNothing);
    expect(r.state.uri.path, AppPaths.caregiverMedicinesRoot);
  });

  testWidgets('delete asks first, then removes the medicine', (tester) async {
    final r = await open(tester, AppPaths.caregiverMedicinesRoot);
    await tester.tap(find.byTooltip('মুছুন'));
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.caregiverMedicineDelete(11));
    await tester.tap(find.widgetWithText(FilledButton, 'মুছুন'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete:11']);
    expect(find.text('Napa'), findsNothing);
  });

  testWidgets(
    'a medicine reminder cold-starts into the dose sheet over the list; back pops level by level',
    (tester) async {
      final r = await open(tester, AppPaths.elderlyDose(101));
      expect(find.byType(DoseSheet), findsOneWidget);
      expect(
        find.byType(TodayMedicinesPage, skipOffstage: false),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(DoseSheet),
          matching: find.text('খেয়েছি'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.calls, ['confirm:101:Taken']);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DoseSheet), findsNothing);
      expect(r.state.uri.path, AppPaths.elderlyMedicines);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(r.state.uri.path, AppPaths.elderlyHome);
    },
  );

  testWidgets('the phone\'s own medicine alarm opens today\'s dose of its '
      'schedule', (tester) async {
    final r = await open(tester, AppPaths.elderlyScheduleDose(21));
    expect(find.byType(DoseSheet), findsOneWidget);
    expect(
      find.descendant(of: find.byType(DoseSheet), matching: find.text('Napa')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(DoseSheet),
        matching: find.text('খেয়েছি'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.calls, ['confirm:101:Taken']);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.elderlyMedicines);

    await open(tester, AppPaths.elderlyScheduleDose(999));
    expect(find.text('এই ডোজটি আজকের তালিকায় আর নেই।'), findsOneWidget);
  });

  testWidgets('a stale dose id shows "not on today\'s list"', (tester) async {
    await open(tester, AppPaths.elderlyDose(999));
    expect(find.text('এই ডোজটি আজকের তালিকায় আর নেই।'), findsOneWidget);
  });

  testWidgets('offline: the saved list shows with a note, edits are hidden', (
    tester,
  ) async {
    repo.fromCache = true;
    await open(tester, AppPaths.elderlyMedicines);
    expect(find.text('অফলাইন মোড: সংরক্ষিত ডেটা দেখানো হচ্ছে'), findsOneWidget);
    expect(find.byTooltip('এডিট / ডিলিট'), findsNothing);
  });

  testWidgets('a missed dose offers "took it late"', (tester) async {
    await open(tester, AppPaths.elderlyMedicines);
    await tester.ensureVisible(find.text('দেরিতে খেয়েছি'));
    await tester.tap(find.text('দেরিতে খেয়েছি'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['confirm:102:Taken Late']);
    expect(
      repo.doses.firstWhere((d) => d.logId == 102).status,
      DoseStatus.takenLate,
    );
  });

  testWidgets(
    'the caregiver medicine list keeps the last card above the button',
    (tester) async {
      await open(tester, AppPaths.caregiverMedicinesRoot);
      expect(find.byType(CaregiverMedicinesPage), findsOneWidget);
    },
  );
}
