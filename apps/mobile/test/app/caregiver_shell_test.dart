import 'package:caremind/app/router.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/core/voice/speech_input.dart';
import 'package:caremind/core/voice/speech_output.dart';
import 'package:caremind/features/ai_chat/data/chat_repository_impl.dart';
import 'package:caremind/features/ai_chat/presentation/pages/chat_page.dart';
import 'package:caremind/features/alerts/data/alerts_repository_impl.dart';
import 'package:caremind/features/alerts/data/device_sos_alarm.dart';
import 'package:caremind/features/alerts/presentation/modals/alert_detail_sheet.dart';
import 'package:caremind/features/alerts/presentation/modals/reset_code_dialog.dart';
import 'package:caremind/features/alerts/presentation/modals/sos_alarm_dialog.dart';
import 'package:caremind/features/alerts/presentation/pages/alerts_page.dart';
import 'package:caremind/features/auth/domain/session_state.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/care_space/presentation/modals/medical_card_dialog.dart';
import 'package:caremind/features/caregiver_dashboard/data/dashboard_repository_impl.dart';
import 'package:caremind/features/caregiver_dashboard/presentation/pages/dashboard_page.dart';
import 'package:caremind/features/caregiver_more/presentation/pages/more_page.dart';
import 'package:caremind/features/mood/data/mood_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/caregiver_fakes.dart';
import '../helpers/chat_fakes.dart';
import '../helpers/mood_fakes.dart';
import '../helpers/test_app.dart';

void main() {
  late FakeDashboardRepository dashboard;
  late FakeAlertsRepository alerts;

  setUp(() {
    dashboard = FakeDashboardRepository();
    alerts = FakeAlertsRepository([missedAlert, confusionAlert]);
  });

  GoRouter router(String location) => createAppRouter(
    session: ValueNotifier<SessionState>(const SignedIn(nira)),
    initialLocation: location,
  );

  Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
    router: r,
    textScale: scale,
    overrides: [
      careSpaceRepositoryProvider.overrideWithValue(FakeCareSpaceRepository()),
      dashboardRepositoryProvider.overrideWithValue(dashboard),
      alertsRepositoryProvider.overrideWithValue(alerts),
      sosAlarmProvider.overrideWithValue(FakeSosAlarm()),
      moodRepositoryProvider.overrideWithValue(FakeMoodRepository()),
      chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
      speechInputProvider.overrideWithValue(FakeSpeechInput()),
      speechOutputProvider.overrideWithValue(FakeSpeechOutput()),
      nowProvider.overrideWith(
        (ref) => Stream.value(DateTime(2026, 12, 13, 10)),
      ),
      tzOffsetProvider.overrideWithValue(() => 360),
      sessionEffectsProvider.overrideWithValue(FakeSessionEffects()),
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

  /// Unmounts the app so the SOS watcher's poll timer stops.
  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('the bare /caregiver opens the home tab with the nav bar', (
    tester,
  ) async {
    final r = await open(tester, AppPaths.caregiverArea);
    expect(r.state.uri.path, AppPaths.caregiverHome);
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(selectedTab(tester), 0);
    expect(find.text('Rahim Uddin'), findsOneWidget);
    await close(tester);
  });

  testWidgets('home and more fit every size and text scale', (tester) async {
    addTearDown(tester.view.reset);
    for (final location in [AppPaths.caregiverHome, AppPaths.caregiverMore]) {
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
          await close(tester);
        }
      }
    }
  });

  testWidgets(
    'switching tabs keeps the home tab without refetching, back returns home',
    (tester) async {
      final r = await open(tester, AppPaths.caregiverHome);
      final fetches = dashboard.calls.length;

      await tester.tap(find.text('আরও'));
      await tester.pumpAndSettle();
      expect(find.byType(MorePage), findsOneWidget);
      expect(selectedTab(tester), 3);

      // Android back at another tab's root goes to the first tab.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(selectedTab(tester), 0);
      expect(r.state.uri.path, AppPaths.caregiverHome);
      expect(dashboard.calls.length, fetches, reason: 'no refetch on return');
      await close(tester);
    },
  );

  testWidgets('a nested screen keeps the nav bar; a re-tap pops to the root', (
    tester,
  ) async {
    final r = await open(tester, AppPaths.caregiverHome);
    r.push(AppPaths.caregiverAlerts);
    await tester.pumpAndSettle();
    expect(find.byType(AlertsPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(selectedTab(tester), 0);

    await tester.tap(find.text('হোম'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsPage), findsNothing);
    expect(r.state.uri.path, AppPaths.caregiverHome);
    await close(tester);
  });

  testWidgets('the chat hides the nav bar; back returns to the dashboard', (
    tester,
  ) async {
    final r = await open(tester, AppPaths.caregiverHome);
    r.push(AppPaths.chat(ChatOwner.caregiver));
    await tester.pumpAndSettle();
    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    await close(tester);
  });

  group('notification deep links', () {
    testWidgets(
      'cold start into a missed-dose sheet, back pops level by level',
      (tester) async {
        final r = await open(tester, AppPaths.caregiverMissedDose(77));
        expect(find.byType(AlertDetailSheet), findsOneWidget);
        expect(find.text('মিসড ওষুধ: Napa'), findsWidgets);
        expect(find.byType(AlertsPage, skipOffstage: false), findsOneWidget);
        expect(find.byType(DashboardPage, skipOffstage: false), findsOneWidget);
        expect(selectedTab(tester), 0);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(AlertDetailSheet), findsNothing);
        expect(r.state.uri.path, AppPaths.caregiverAlerts);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(r.state.uri.path, AppPaths.caregiverHome);
        await close(tester);
      },
    );

    testWidgets('warm start from another tab lands on the confusion sheet', (
      tester,
    ) async {
      final r = await open(tester, AppPaths.caregiverMore);
      r.go(AppPaths.caregiverConfusion(9));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDetailSheet), findsOneWidget);
      expect(selectedTab(tester), 0);
      expect(find.byType(AlertsPage, skipOffstage: false), findsOneWidget);
      await close(tester);
    });

    testWidgets('an SOS opens the alarm dialog; back does not dismiss it', (
      tester,
    ) async {
      alerts.items = [sosAlert];
      final r = await open(tester, AppPaths.caregiverSos(41));
      expect(find.byType(SosAlarmDialog), findsOneWidget);
      expect(find.text('Rahim Uddin'), findsWidgets);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SosAlarmDialog), findsOneWidget);

      await tester.tap(find.text('অ্যালার্ম বন্ধ করুন ও সাহায্য নিশ্চিত করুন'));
      await tester.pumpAndSettle();
      expect(find.byType(SosAlarmDialog), findsNothing);
      expect(alerts.acknowledged, isNotEmpty);
      expect(r.state.uri.path, AppPaths.caregiverAlerts);
      await close(tester);
    });

    testWidgets('a stale id shows "not available" instead of crashing', (
      tester,
    ) async {
      await open(tester, AppPaths.caregiverMissedDose(999));
      expect(find.text('এই অ্যালার্টটি আর পাওয়া যাচ্ছে না।'), findsOneWidget);
      await close(tester);
    });

    testWidgets('the reset code shows only a six-digit code', (tester) async {
      await open(
        tester,
        AppPaths.caregiverResetCode(code: '123456', name: 'Rahim'),
      );
      expect(find.byType(ResetCodeDialog), findsOneWidget);
      expect(find.text('123456'), findsOneWidget);
      await close(tester);

      await open(tester, AppPaths.caregiverResetCode(code: '12<b>6'));
      expect(find.text('12<b>6'), findsNothing);
      await close(tester);
    });
  });

  testWidgets('the medical card opens from the dashboard', (tester) async {
    await open(tester, AppPaths.caregiverHome);
    await tester.tap(find.text('মেডিকেল কার্ড'));
    await tester.pumpAndSettle();
    expect(find.byType(MedicalCardDialog), findsOneWidget);
    expect(find.text('Penicillin'), findsOneWidget);
    await close(tester);
  });
}
