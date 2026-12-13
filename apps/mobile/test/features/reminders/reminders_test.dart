import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/deep_link_resolver.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/core/storage/offline_store.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/core/utils/clock_time.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/reminders/data/device_reminder_alarms.dart';
import 'package:caremind/features/reminders/data/reminder_dto.dart';
import 'package:caremind/features/reminders/data/reminders_repository_impl.dart';
import 'package:caremind/features/reminders/domain/reminder.dart';
import 'package:caremind/features/reminders/presentation/modals/reminder_dialogs.dart';
import 'package:caremind/features/reminders/presentation/modals/reminder_sheet.dart';
import 'package:caremind/features/reminders/presentation/pages/reminders_page.dart';
import 'package:caremind/features/reminders/presentation/reminders_routes.dart';
import 'package:caremind/features/reminders/presentation/state/reminders_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/caregiver_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/reminder_fakes.dart';
import '../../helpers/stub_dio.dart';
import '../../helpers/test_app.dart';

void main() {
  group('data', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('a reminder DTO reads repeat and who it is for', () {
      final r = ReminderDto.fromJson(const {
        'id': 7,
        'title': 'Walk',
        'time_of_day': '17:00:00',
        'repeat_type': 'weekly',
        'elderly_first_name': 'Rahim',
      }).toDomain();
      expect(r.repeat, RepeatType.weekly);
      expect(r.time?.wire, '17:00');
      expect(r.elderlyName, 'Rahim');
      expect(RepeatType.fromWire('hourly'), RepeatType.daily);
    });

    test('offline: a new reminder is queued and listed as waiting', () async {
      final store = OfflineStore();
      final repo = RemindersRepositoryImpl(
        stubDio((_) => null),
        store,
        () => 360,
      );
      final result = await repo.add(
        const ReminderDraft(
          title: 'Walk',
          time: ClockTime(hour: 17, minute: 0),
        ),
        queueOffline: true,
      );
      expect(result, isA<ReminderQueued>());
      final list = await repo.reminders();
      expect(list.fromCache, isTrue);
      expect(list.value.single.waitingToSync, isTrue);
    });

    test('a server refusal is never queued', () async {
      final repo = RemindersRepositoryImpl(
        stubDio((_) => (400, {'error': 'bad time'})),
        OfflineStore(),
        () => 360,
      );
      await expectLater(
        repo.add(
          const ReminderDraft(title: 'x', time: ClockTime(hour: 9, minute: 0)),
          queueOffline: true,
        ),
        throwsA(isA<RequestFailure>()),
      );
    });
  });

  group('editor', () {
    late FakeRemindersRepository repo;
    late FakeReminderAlarms alarms;
    late ProviderContainer container;

    setUp(() {
      repo = FakeRemindersRepository();
      alarms = FakeReminderAlarms();
      container = ProviderContainer(
        overrides: [
          remindersRepositoryProvider.overrideWithValue(repo),
          reminderAlarmsProvider.overrideWithValue(alarms),
        ],
      );
      addTearDown(container.dispose);
    });

    ReminderEditor editor(ReminderOwner owner) {
      container.listen(reminderEditorProvider(owner), (_, _) {});
      return container.read(reminderEditorProvider(owner).notifier);
    }

    const draft = ReminderDraft(
      title: 'Walk',
      time: ClockTime(hour: 17, minute: 0),
    );

    test('a person must be chosen first, then a title', () async {
      final e = editor(ReminderOwner.caregiver);
      await e.add(draft, personChosen: false);
      expect(
        container.read(reminderEditorProvider(ReminderOwner.caregiver)).problem,
        ReminderProblem.missingPerson,
      );
      await e.add(draft.copyWith(title: ' '));
      expect(
        container.read(reminderEditorProvider(ReminderOwner.caregiver)).problem,
        ReminderProblem.missingTitle,
      );
      expect(repo.calls, isEmpty);
    });

    test('the elderly phone sets, moves and cancels its alarms', () async {
      final e = editor(ReminderOwner.elderly);
      await e.add(draft);
      await e.update(
        7,
        draft.copyWith(time: const ClockTime(hour: 18, minute: 0)),
      );
      await e.delete(7);
      expect(alarms.calls, [
        'schedule:9:17:00:daily',
        'schedule:7:18:00:daily',
        'cancel:7',
      ]);
    });

    test('queued offline: an offline alarm is set at once', () async {
      repo.addResult = const ReminderQueued();
      await editor(ReminderOwner.elderly).add(draft);
      expect(alarms.calls, ['offline:17:00']);
    });

    test('the caregiver phone sets no alarm', () async {
      await editor(ReminderOwner.caregiver).add(draft);
      expect(alarms.calls, isEmpty);
    });

    test('a failure is reported and keeps the form', () async {
      repo.failure = const ServerFailure(500);
      expect(await editor(ReminderOwner.caregiver).update(7, draft), isFalse);
    });
  });

  test('a health reminder opens its dialog, or the list', () {
    expect(
      resolveNotificationLocation({
        'type': 'HEALTH_REMINDER_DUE',
        'reminder_id': 7,
      }),
      '/elderly/reminders/7',
    );
    expect(
      resolveNotificationLocation({
        'type': 'HEALTH_REMINDER_DUE',
        'reminder_id': 'x',
      }),
      '/elderly/reminders',
    );
  });

  group('screens', () {
    late FakeRemindersRepository repo;

    setUp(() => repo = FakeRemindersRepository());

    GoRouter router(String location) => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: location,
      routes: [
        appRoute(
          path: AppPaths.caregiverHome,
          builder: (_, _) => const StubHome(label: 'caregiver home'),
          routes: [remindersRoute(ReminderOwner.caregiver)],
        ),
        appRoute(
          path: AppPaths.elderlyHome,
          showBottomNav: false,
          builder: (_, _) => const StubHome(label: 'elderly home'),
          routes: [remindersRoute(ReminderOwner.elderly)],
        ),
      ],
    );

    Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
      router: r,
      textScale: scale,
      overrides: [
        remindersRepositoryProvider.overrideWithValue(repo),
        reminderAlarmsProvider.overrideWithValue(FakeReminderAlarms()),
        careSpaceRepositoryProvider.overrideWithValue(
          FakeCareSpaceRepository(),
        ),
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

    testWidgets('pages and forms fit every size and text scale', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final location in [
        AppPaths.caregiverRemindersRoot,
        AppPaths.caregiverReminderNew,
        AppPaths.caregiverReminderEdit(7),
        AppPaths.elderlyReminders,
        AppPaths.elderlyReminder(7),
        AppPaths.elderlyReminderNew,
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

    testWidgets('the caregiver chooses who, or everyone, before saving', (
      tester,
    ) async {
      final r = await open(tester, AppPaths.caregiverReminderNew);
      final sheet = find.byType(ReminderSheet);
      await tester.tap(
        find.descendant(
          of: sheet,
          matching: find.text('পর্যাপ্ত পানি পান করা'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('রিমাইন্ডার সংরক্ষণ করুন'));
      await tester.tap(find.text('রিমাইন্ডার সংরক্ষণ করুন'));
      await tester.pumpAndSettle();
      expect(find.text('রিমাইন্ডারটি কার জন্য, আগে বেছে নিন'), findsOneWidget);
      expect(repo.calls, isEmpty);

      await tester.ensureVisible(find.text('সব বয়োজ্যেষ্ঠ (সবার জন্য)'));
      await tester.tap(find.text('সব বয়োজ্যেষ্ঠ (সবার জন্য)'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('রিমাইন্ডার সংরক্ষণ করুন'));
      await tester.tap(find.text('রিমাইন্ডার সংরক্ষণ করুন'));
      await tester.pumpAndSettle();
      expect(repo.lastDraft?.title, 'পর্যাপ্ত পানি পান করা');
      expect(repo.lastDraft?.elderlyId, isNull, reason: 'everyone');
      expect(r.state.uri.path, AppPaths.caregiverRemindersRoot);
    });

    testWidgets(
      'a health reminder cold-starts into its dialog over the list; back pops level by level',
      (tester) async {
        final r = await open(tester, AppPaths.elderlyReminder(7));
        expect(find.byType(ReminderDueDialog), findsOneWidget);
        expect(find.byType(RemindersPage, skipOffstage: false), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(r.state.uri.path, AppPaths.elderlyReminders);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(r.state.uri.path, AppPaths.elderlyHome);
      },
    );

    testWidgets('delete asks first', (tester) async {
      await open(tester, AppPaths.elderlyReminders);
      await tester.tap(find.byTooltip('মুছুন').first);
      await tester.pumpAndSettle();
      expect(find.byType(DeleteReminderDialog), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'মুছুন'));
      await tester.pumpAndSettle();
      expect(repo.calls, ['delete:7']);
    });

    testWidgets('offline: a note shows and editing is hidden', (tester) async {
      repo.fromCache = true;
      await open(tester, AppPaths.elderlyReminders);
      expect(
        find.text('অফলাইন মোড: সংরক্ষিত রিমাইন্ডার দেখানো হচ্ছে'),
        findsOneWidget,
      );
      expect(find.byTooltip('মুছুন'), findsNothing);
    });

    testWidgets('a stale reminder id says it is no longer active', (
      tester,
    ) async {
      await open(tester, AppPaths.elderlyReminder(999));
      expect(find.text('এই রিমাইন্ডারটি আর সক্রিয় নেই।'), findsOneWidget);
    });
  });
}
