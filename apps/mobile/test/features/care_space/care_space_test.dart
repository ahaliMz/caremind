import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/care_space/presentation/care_space_routes.dart';
import 'package:caremind/features/care_space/presentation/modals/medical_details_sheet.dart';
import 'package:caremind/features/care_space/presentation/pages/elderly_profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/caregiver_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/test_app.dart';

void main() {
  late FakeCareSpaceRepository repo;

  setUp(() => repo = FakeCareSpaceRepository());

  GoRouter router(String location) => GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: location,
    routes: [
      appRoute(
        path: AppPaths.caregiverMore,
        builder: (_, _) => const StubHome(label: 'more'),
        routes: careSpaceRoutes(),
      ),
    ],
  );

  Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
    router: r,
    textScale: scale,
    overrides: [careSpaceRepositoryProvider.overrideWithValue(repo)],
  );

  testWidgets('pages fit every size and text scale', (tester) async {
    addTearDown(tester.view.reset);
    for (final location in [
      AppPaths.caregiverMembers,
      AppPaths.caregiverElderlyProfile(5),
      AppPaths.caregiverElderlyMedicalEdit(5),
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

  testWidgets('members show the family code and roles', (tester) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(router(AppPaths.caregiverMembers)));
    await tester.pumpAndSettle();
    expect(find.text('CARE-7KQ2PM'), findsOneWidget);
    expect(find.text('সেবাকারী'), findsOneWidget);
    expect(find.text('বয়োজ্যেষ্ঠ'), findsOneWidget);
  });

  testWidgets('the profile lists people to call, and edits save', (
    tester,
  ) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    final r = router(AppPaths.caregiverElderlyProfile(5));
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    expect(find.text('Penicillin'), findsOneWidget);
    expect(find.text('Nira - সেবাকারী'), findsOneWidget);
    expect(find.text('জাতীয় জরুরি সেবা'), findsOneWidget);

    await tester.tap(find.byTooltip('মেডিকেল তথ্য এডিট'));
    await tester.pumpAndSettle();
    expect(find.byType(MedicalDetailsSheet), findsOneWidget);
    await tester.enterText(
      find
          .descendant(
            of: find.byType(MedicalDetailsSheet),
            matching: find.byType(TextField),
          )
          .first,
      'O+',
    );
    await tester.ensureVisible(find.text('আপডেট সংরক্ষণ করুন'));
    await tester.tap(find.text('আপডেট সংরক্ষণ করুন'));
    await tester.pumpAndSettle();
    expect(repo.medicalSaves, [5]);
    expect(find.byType(MedicalDetailsSheet), findsNothing);
    expect(find.byType(ElderlyProfilePage), findsOneWidget);
    expect(find.text('O+'), findsOneWidget);
  });

  testWidgets('a stale elderly id shows a not-found state', (tester) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(router(AppPaths.caregiverElderlyProfile(999))));
    await tester.pumpAndSettle();
    expect(find.text('কোনো বয়োজ্যেষ্ঠ সদস্য যুক্ত হননি'), findsOneWidget);
    expect(find.byTooltip('মেডিকেল তথ্য এডিট'), findsNothing);
  });
}
