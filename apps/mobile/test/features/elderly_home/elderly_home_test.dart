import 'package:caremind/app/offline_sync.dart';
import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/core/storage/offline_store.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/features/auth/data/auth_repository_impl.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/elderly_home/presentation/elderly_home_routes.dart';
import 'package:caremind/features/medicines/data/device_medicine_alarms.dart';
import 'package:caremind/features/medicines/data/medicines_repository_impl.dart';
import 'package:caremind/features/medicines/presentation/widgets/next_dose_card.dart';
import 'package:caremind/features/mood/data/mood_repository_impl.dart';
import 'package:caremind/features/profile/data/profile_repository_impl.dart';
import 'package:caremind/features/profile/presentation/profile_routes.dart';
import 'package:caremind/features/reminders/data/device_reminder_alarms.dart';
import 'package:caremind/features/reminders/data/reminders_repository_impl.dart';
import 'package:caremind/features/sos/data/sos_repository_impl.dart';
import 'package:caremind/features/sos/domain/sos.dart';
import 'package:caremind/features/sos/presentation/sos_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/medicine_fakes.dart';
import '../../helpers/mood_fakes.dart';
import '../../helpers/profile_fakes.dart';
import '../../helpers/reminder_fakes.dart';
import '../../helpers/test_app.dart';

class FakeSosRepository implements SosRepository {
  int sends = 0;
  Failure? failure;
  List<SosContact> people = const [
    SosContact(name: 'Nusrat Jahan', phone: '01700000001'),
  ];

  @override
  Future<void> send() async {
    if (failure case final f?) throw f;
    sends++;
  }

  @override
  Future<List<SosContact>> contacts() async => people;
}

class FakeSosConfirmation implements SosConfirmation {
  final shown = <String>[];

  @override
  Future<void> show({required String title, required String body}) async =>
      shown.add(body);
}

void main() {
  group('pure parts', () {
    test('a queued change is dropped only when refused for good', () {
      expect(
        OfflineSync.outcomeOf(const RequestFailure(400, null)),
        SendOutcome.rejected,
      );
      expect(
        OfflineSync.outcomeOf(const NotFoundFailure()),
        SendOutcome.rejected,
      );
      expect(
        OfflineSync.outcomeOf(const OfflineFailure()),
        SendOutcome.retryLater,
      );
      expect(
        OfflineSync.outcomeOf(const ServerFailure(503)),
        SendOutcome.retryLater,
      );
      expect(
        OfflineSync.outcomeOf(const UnauthorizedFailure()),
        SendOutcome.retryLater,
      );
    });

    test('saved care contacts: with a phone, family first', () {
      final people = SosRepositoryImpl.parseCached([
        {'name': 'Dr. Karim', 'role': 'Doctor', 'phone': '0171'},
        {'name': 'No phone', 'role': 'Caregiver', 'phone': ''},
        {'name': '', 'role': 'Caregiver', 'phone': '0199'},
        {'name': 'Brother', 'role': 'Emergency', 'phone': '0188'},
      ]);
      expect(people.map((p) => p.name), ['0199', 'Brother', 'Dr. Karim']);
    });

    test('chat starts survive the link', () {
      for (final start in ChatStart.values) {
        expect(ChatStart.fromQuery(start.wire), start);
      }
      expect(ChatStart.fromQuery('nope'), isNull);
    });
  });

  group('elderly home', () {
    late FakeMedicinesRepository medicines;
    late FakeSosRepository sos;
    late FakeSosConfirmation confirmation;

    setUp(() {
      medicines = FakeMedicinesRepository();
      sos = FakeSosRepository();
      confirmation = FakeSosConfirmation();
    });

    GoRouter router(String location) => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: location,
      routes: [
        elderlyHomeRoute(
          routes: [
            for (final path in [
              'chat',
              'medicines',
              'reminders',
              'timeline',
              'calm',
            ])
              appRoute(
                path: path,
                showBottomNav: false,
                builder: (_, _) => StubHome(label: path),
              ),
            profileRoute(showBottomNav: false, canSwitchSpace: true),
            myMedicalCardRoute(),
            sosRoute(),
          ],
        ),
      ],
    );

    Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
      router: r,
      textScale: scale,
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(saved: rahim, server: rahim),
        ),
        sessionEffectsProvider.overrideWithValue(FakeSessionEffects()),
        medicinesRepositoryProvider.overrideWithValue(medicines),
        medicineAlarmsProvider.overrideWithValue(FakeMedicineAlarms()),
        remindersRepositoryProvider.overrideWithValue(
          FakeRemindersRepository(),
        ),
        reminderAlarmsProvider.overrideWithValue(FakeReminderAlarms()),
        moodRepositoryProvider.overrideWithValue(FakeMoodRepository()),
        tzOffsetProvider.overrideWithValue(() => 360),
        nowProvider.overrideWith(
          (ref) => Stream.value(DateTime(2026, 12, 13, 9)),
        ),
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(elderlyProfile),
        ),
        sosRepositoryProvider.overrideWithValue(sos),
        sosConfirmationProvider.overrideWithValue(confirmation),
      ],
    );

    testWidgets('home, drawer, SOS and medical card fit every size', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final location in [
        AppPaths.elderlyHome,
        AppPaths.elderlyMenu,
        AppPaths.elderlySos,
        AppPaths.elderlyMedicalCard,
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

    testWidgets('the next dose is taken with one tap', (tester) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(router(AppPaths.elderlyHome)));
      await tester.pumpAndSettle();
      final taken = find.text('ওষুধ খেয়েছি');
      // The card loads when it is scrolled into view; let it settle first.
      await tester.scrollUntilVisible(
        find.byType(NextDoseCard),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(taken);
      await tester.pumpAndSettle();
      await tester.tap(taken);
      await tester.pumpAndSettle();
      expect(medicines.calls, contains(startsWith('confirm:101')));
      expect(
        find.text('ওষুধ খাওয়া সম্পন্ন হয়েছে! ভালো থাকুন।'),
        findsOneWidget,
      );
    });

    testWidgets('only missed doses are never called "all done"', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      medicines.doses = [missedDose];
      await tester.pumpWidget(app(router(AppPaths.elderlyHome)));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('সেবাকারী বা ডাক্তারের'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('সময়মতো খাওয়া হয়নি'), findsOneWidget);
      expect(find.textContaining('কোনো ওষুধ বাকি নেই'), findsNothing);
    });

    testWidgets('the menu opens as a route and its items replace it', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      final r = router(AppPaths.elderlyHome);
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      expect(r.state.uri.path, AppPaths.elderlyMenu);

      await tester.tap(find.text('দৈনিক রিমাইন্ডার'));
      await tester.pumpAndSettle();
      expect(r.state.uri.path, AppPaths.elderlyReminders);
      expect(find.byType(Drawer), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(r.state.uri.path, AppPaths.elderlyHome);
    });

    testWidgets('the microphone opens the chat listening', (tester) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      final r = router(AppPaths.elderlyHome);
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      await tester.tap(find.text('মাইক চেপে কথা বলুন'));
      await tester.pumpAndSettle();
      expect(r.state.uri.path, '/elderly/chat');
      expect(r.state.uri.queryParameters['start'], ChatStart.listen.wire);
    });

    testWidgets('SOS: sent once, confirmed and closed', (tester) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      final r = router(AppPaths.elderlyHome);
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('মেনু'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('জরুরি সাহায্য'));
      await tester.pumpAndSettle();
      expect(r.state.uri.path, AppPaths.elderlySos);
      expect(find.text('সরাসরি কল করুন: Nusrat Jahan'), findsOneWidget);

      final send = find.text('হ্যাঁ, সাহায্য পাঠান');
      await tester.tap(send);
      await tester.tap(send, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(sos.sends, 1);
      expect(confirmation.shown, hasLength(1));
      expect(r.state.uri.path, AppPaths.elderlyHome);
    });

    testWidgets('SOS offline: says so and offers calls', (tester) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      sos.failure = const OfflineFailure();
      final r = router(AppPaths.elderlySos);
      await tester.pumpWidget(app(r));
      await tester.pumpAndSettle();
      await tester.tap(find.text('হ্যাঁ, সাহায্য পাঠান'));
      await tester.pumpAndSettle();
      expect(find.textContaining('ইন্টারনেট না থাকায়'), findsOneWidget);
      expect(find.text('৯৯৯ এ কল করুন'), findsOneWidget);
      expect(confirmation.shown, isEmpty);
      expect(r.state.uri.path, AppPaths.elderlySos);
    });

    testWidgets('the medical card shows the person\'s own details', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(router(AppPaths.elderlyMedicalCard)));
      await tester.pumpAndSettle();
      expect(find.text('Rahim Uddin'), findsOneWidget);
      expect(find.text('Mild memory loss'), findsOneWidget);
    });
  });
}
