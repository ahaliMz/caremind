import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/l10n/app_localizations.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/features/activities/data/activities_repository_impl.dart';
import 'package:caremind/features/mood/data/mood_repository_impl.dart';
import 'package:caremind/features/mood/domain/mood.dart';
import 'package:caremind/features/mood/presentation/pages/caregiver_mood_page.dart';
import 'package:caremind/features/mood/presentation/widgets/mood_charts.dart';
import 'package:caremind/features/mood/presentation/widgets/mood_check_in_card.dart';
import 'package:caremind/features/mood/presentation/widgets/mood_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/activity_fakes.dart';
import '../../helpers/chat_fakes.dart';
import '../../helpers/chat_test_app.dart';
import '../../helpers/mood_fakes.dart';

/// A card on its own, the way a home screen shows it (scrolling column).
Widget _cardApp(Widget card, FakeMoodRepository repo, double scale) =>
    ProviderScope(
      overrides: [
        moodRepositoryProvider.overrideWithValue(repo),
        activitiesRepositoryProvider.overrideWithValue(
          FakeActivitiesRepository(),
        ),
        tzOffsetProvider.overrideWithValue(() => 360),
      ],
      child: MaterialApp(
        theme: testTheme,
        locale: const Locale('bn'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: card,
          ),
        ),
      ),
    );

void main() {
  const sizes = [Size(320, 568), Size(360, 640), Size(412, 915)];
  const scales = [0.85, 1.0, 1.3, 2.0];

  Future<void> matrix(
    WidgetTester tester,
    Future<void> Function(double scale) pump,
  ) async {
    addTearDown(tester.view.reset);
    for (final size in sizes) {
      for (final scale in scales) {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        await pump(scale);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow at $size × $scale',
        );
      }
    }
  }

  testWidgets('the check-in question fits every size and text scale', (
    tester,
  ) async {
    await matrix(
      tester,
      (scale) => tester.pumpWidget(
        _cardApp(const MoodCheckInCard(), FakeMoodRepository(), scale),
      ),
    );
    expect(find.text('আজ মনটা কেমন?'), findsOneWidget);
  });

  testWidgets(
    'answering "low" shows the kind reply and call buttons, at every size',
    (tester) async {
      await matrix(tester, (scale) async {
        final repo = FakeMoodRepository();
        await tester.pumpWidget(_cardApp(const MoodCheckInCard(), repo, scale));
        await tester.pumpAndSettle();
        await tester.tap(find.text('মন খারাপ'));
      });
      expect(find.text('Reply for low'), findsOneWidget);
      expect(find.textContaining('Nusrat Jahan'), findsOneWidget);
      expect(find.text('বদলান'), findsOneWidget);
    },
  );

  testWidgets('the summary card fits every size and text scale', (
    tester,
  ) async {
    final repo = FakeMoodRepository(
      week: [Mood.good, null, Mood.okay, Mood.good, null, Mood.low, Mood.low],
    );
    await matrix(
      tester,
      (scale) => tester.pumpWidget(
        _cardApp(const MoodSummaryCard(elderlyId: 5), repo, scale),
      ),
    );
    expect(find.byType(MoodWeekStrip), findsOneWidget);
    expect(
      find.textContaining('টানা'),
      findsOneWidget,
      reason: 'two low days in a row are called out',
    );
  });

  group('caregiver mood page', () {
    late FakeMoodRepository mood;

    setUp(
      () => mood = FakeMoodRepository(
        week: [
          Mood.good,
          null,
          Mood.okay,
          Mood.good,
          Mood.low,
          Mood.low,
          Mood.low,
        ],
      ),
    );

    Future<GoRouter> open(
      WidgetTester tester,
      String location, {
      double scale = 1.0,
    }) async {
      final router = buildChatTestRouter(initialLocation: location);
      await tester.pumpWidget(
        chatTestApp(
          router: router,
          repository: FakeChatRepository(),
          moodRepository: mood,
          textScale: scale,
        ),
      );
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('both tabs fit every size and text scale', (tester) async {
      for (final range in MoodRange.values) {
        await matrix(
          tester,
          (scale) => open(
            tester,
            AppPaths.caregiverMood(elderlyId: 5, range: range),
            scale: scale,
          ),
        );
      }
      // The month grid is checked at normal size in the tab test (a lazy list does
      // not build what is far below the screen at text scale 2.0).
    });

    testWidgets('the bare path opens the 7-day tab and keeps the person', (
      tester,
    ) async {
      final router = await open(tester, '/caregiver/home/mood?elderly=5');
      expect(
        router.state.uri.toString(),
        '/caregiver/home/mood/week?elderly=5',
      );
      expect(find.byType(MoodWeekStrip), findsOneWidget);
      expect(mood.historyCalls.last, (elderlyId: 5, days: 7));
    });

    testWidgets(
      'switching tabs follows the location without adding back history',
      (tester) async {
        final router = await open(tester, AppPaths.caregiverMood(elderlyId: 5));
        await tester.tap(find.text('৩০ দিন'));
        await tester.pumpAndSettle();
        expect(
          router.state.uri.toString(),
          AppPaths.caregiverMood(elderlyId: 5, range: MoodRange.month),
        );
        expect(find.byType(MoodMonthGrid), findsOneWidget);

        router.pop();
        await tester.pumpAndSettle();
        expect(
          find.text('caregiver home'),
          findsOneWidget,
          reason: 'one back leaves the page from any tab',
        );
      },
    );

    testWidgets(
      'a notification link opens the month tab with the home beneath',
      (tester) async {
        final router = await open(
          tester,
          AppPaths.caregiverMood(elderlyId: 5, range: MoodRange.month),
        );
        expect(find.byType(CaregiverMoodPage), findsOneWidget);
        expect(
          find.text('caregiver home', skipOffstage: false),
          findsOneWidget,
        );
        expect(find.textContaining('টানা'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('caregiver home'), findsOneWidget);
      },
    );

    testWidgets('a failed load shows the error with a working retry', (
      tester,
    ) async {
      mood.historyFailure = const OfflineFailure();
      await open(tester, AppPaths.caregiverMood(elderlyId: 5));
      expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
      mood.historyFailure = null;
      await tester.tap(find.text('আবার চেষ্টা করুন'));
      await tester.pumpAndSettle();
      expect(find.byType(MoodWeekStrip), findsOneWidget);
    });
  });
}
