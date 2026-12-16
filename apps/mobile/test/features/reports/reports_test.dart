import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/medicines/domain/medicine.dart';
import 'package:caremind/features/reports/data/reports_repository_impl.dart';
import 'package:caremind/features/reports/domain/adherence_report.dart';
import 'package:caremind/features/reports/presentation/reports_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/caregiver_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/test_app.dart';

class FakeReportsRepository implements ReportsRepository {
  final asked = <int?>[];
  bool offline = false;
  Failure? failure;

  @override
  Future<AdherenceReport> adherence({int? elderlyId}) async {
    asked.add(elderlyId);
    if (failure case final f?) throw f;
    return ReportsRepositoryImpl.parse(const {
      'spaceName': 'Rahman Family',
      'elderly': {'first_name': 'Rahim', 'last_name': 'Uddin'},
      'totalDoses': 14,
      'takenDoses': 12,
      'lateDoses': 2,
      'missedDoses': 2,
      'adherenceRate': 86,
      'confusionCount': 1,
      'sosCount': 0,
      'aiRecommendationBn': 'বিগত ৭ দিনে ২টি ওষুধ মিস হয়েছে।',
      'aiRecommendationEn': '2 doses missed.',
      'logs': [
        {
          'id': 1,
          'medicine_name': 'Napa',
          'dosage': '500mg',
          'scheduled_for': '2026-12-12T03:00:00.000Z',
          'status': 'Taken Late',
        },
      ],
      'dailyBreakdown': [
        {'date': '2026-12-12', 'day': 'Sat', 'total': 2, 'taken': 2},
        {
          'date': '2026-12-13',
          'day': 'Sun',
          'total': 2,
          'taken': 1,
          'missed': 1,
        },
      ],
    });
  }

  @override
  Future<Uri> pdfLink({int? elderlyId}) async {
    if (offline) throw const OfflineFailure();
    return Uri.parse('https://x.invalid/a.pdf');
  }
}

void main() {
  test('the report payload is read safely', () {
    final r = ReportsRepositoryImpl.parse(const {
      'elderly': 'oops',
      'logs': [
        {'id': '3', 'status': 'Missed'},
      ],
      'dailyBreakdown': [
        {'date': 'not a date'},
      ],
    });
    expect(r.patientName, '');
    expect(r.doses.single.status, DoseStatus.missed);
    expect(r.days, isEmpty);
    expect(r.adherenceRate, 0);
  });

  late FakeReportsRepository repo;
  setUp(() => repo = FakeReportsRepository());

  GoRouter router(String location) => GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: location,
    routes: [
      appRoute(
        path: AppPaths.caregiverHome,
        builder: (_, _) => const StubHome(label: 'home'),
        routes: [reportRoute()],
      ),
    ],
  );

  Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
    router: r,
    textScale: scale,
    overrides: [
      reportsRepositoryProvider.overrideWithValue(repo),
      careSpaceRepositoryProvider.overrideWithValue(FakeCareSpaceRepository()),
    ],
  );

  testWidgets('the report fits every size and text scale', (tester) async {
    addTearDown(tester.view.reset);
    for (final size in testSizes) {
      for (final scale in testScales) {
        useTestWindow(tester, size);
        await tester.pumpWidget(
          app(router(AppPaths.caregiverReport(elderlyId: 5)), scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size x$scale');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('choosing another person updates the link, not the history', (
    tester,
  ) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    final r = router(AppPaths.caregiverReport(elderlyId: 5));
    await tester.pumpWidget(app(r));
    await tester.pumpAndSettle();
    expect(find.text('৮৬%'), findsOneWidget);
    expect(find.text('চমৎকার ও নিয়মিত'), findsOneWidget);
    await tester.tap(find.text('Karim'));
    await tester.pumpAndSettle();
    expect(r.state.uri.queryParameters['elderly'], '6');
    expect(repo.asked, containsAllInOrder([5, 6]));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(r.state.uri.path, AppPaths.caregiverHome);
  });

  testWidgets('a PDF link that cannot be made says so', (tester) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    repo.offline = true;
    await tester.pumpWidget(
      app(router(AppPaths.caregiverReport(elderlyId: 5))),
    );
    await tester.pumpAndSettle();
    final pdf = find.text('ডাক্তারের জন্য PDF ডাউনলোড করুন');
    await tester.scrollUntilVisible(pdf, 200);
    await tester.tap(pdf);
    await tester.pumpAndSettle();
    expect(
      find.text('PDF ওপেন করতে সমস্যা হয়েছে। ইন্টারনেট চেক করুন।'),
      findsOneWidget,
    );
  });

  testWidgets('a failed load shows the error instead of crashing', (
    tester,
  ) async {
    useTestWindow(tester, testSizes.last);
    addTearDown(tester.view.reset);
    repo.failure = const OfflineFailure();
    await tester.pumpWidget(
      app(router(AppPaths.caregiverReport(elderlyId: 5))),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);

    repo.failure = null;
    await tester.tap(find.text('আবার চেষ্টা করুন'));
    await tester.pumpAndSettle();
    expect(find.text('৮৬%'), findsOneWidget);
  });
}
