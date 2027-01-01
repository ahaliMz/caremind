import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/core/utils/local_digits.dart';
import 'package:caremind/features/activities/data/activities_repository_impl.dart';
import 'package:caremind/features/activities/data/activity_dtos.dart';
import 'package:caremind/features/activities/domain/activity_summary.dart';
import 'package:caremind/features/activities/presentation/widgets/activity_summary_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../helpers/activity_fakes.dart';
import '../../helpers/test_app.dart';

void main() {
  Widget app(FakeActivitiesRepository repo, {double scale = 1}) =>
      routerTestApp(
        textScale: scale,
        overrides: [
          activitiesRepositoryProvider.overrideWithValue(repo),
          tzOffsetProvider.overrideWithValue(() => 360),
        ],
        router: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => Scaffold(
                body: ListView(
                  children: const [
                    ActivitySummarySection(elderlyId: 5, days: 7),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  test('the server answer maps to days; missing parts count as zero', () {
    expect(
      ActivitySummaryDto.fromJson({
        'days': 7,
        'calm': {'days': 2, 'sessions': 4},
        'brain': {'days': 1, 'sessions': 2, 'correct': 7, 'total': 10},
      }).toDomain(),
      const ActivitySummary(
        calmDays: 2,
        brainDays: 1,
        brainCorrect: 7,
        brainTotal: 10,
      ),
    );
  });

  testWidgets('shows days used in Bangla digits, and "not yet"', (
    tester,
  ) async {
    final repo = FakeActivitiesRepository();
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.text('৩ দিন'), findsOneWidget);
    expect(find.text('২ দিন'), findsOneWidget);
    expect(find.text('এখনো নয়'), findsOneWidget, reason: 'no stories');
    expect(find.text('প্রথমবারেই ঠিক: ১৫টির মধ্যে ১২টি'), findsOneWidget);
    expect(repo.calls.single, (elderlyId: 5, days: 7));
  });

  testWidgets('a failure stays inside the section and can be retried', (
    tester,
  ) async {
    final repo = FakeActivitiesRepository()..failure = const OfflineFailure();
    await tester.pumpWidget(app(repo));
    await tester.pumpAndSettle();
    expect(find.text('৩ দিন'), findsNothing);
    repo.failure = null;
    await tester.tap(find.byIcon(Iconsax.refresh));
    await tester.pumpAndSettle();
    expect(find.text('৩ দিন'), findsOneWidget);
  });

  testWidgets('fits every size and text scale', (tester) async {
    addTearDown(tester.view.reset);
    for (final size in testSizes) {
      for (final scale in testScales) {
        useTestWindow(tester, size);
        await tester.pumpWidget(app(FakeActivitiesRepository(), scale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size x$scale');
      }
    }
  });

  test('Bangla sentences get Bangla digits, English parts keep theirs', () {
    expect(
      withLocalDigits('আজ সোমবার, তারিখ 14/12/2026 এবং এখন রাত 1:29।'),
      'আজ সোমবার, তারিখ ১৪/১২/২০২৬ এবং এখন রাত ১:২৯।',
    );
    expect(
      withLocalDigits('বাকি: Napa Extra (500mg - 08:00), Test 2 আর 3টি'),
      'বাকি: Napa Extra (500mg - ০৮:০০), Test 2 আর ৩টি',
    );
    expect(withLocalDigits('ফোন 01711111111'), 'ফোন 01711111111');
    expect(withLocalDigits('Due at 08:00'), 'Due at 08:00');
  });
}
