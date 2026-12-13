import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/core/storage/offline_store.dart';
import 'package:caremind/core/utils/photo_picker.dart';
import 'package:caremind/core/voice/speech_input.dart';
import 'package:caremind/features/care_space/data/care_space_repository_impl.dart';
import 'package:caremind/features/memories/data/memories_repository_impl.dart';
import 'package:caremind/features/memories/data/memory_dto.dart';
import 'package:caremind/features/memories/domain/memory.dart';
import 'package:caremind/features/memories/presentation/memories_routes.dart';
import 'package:caremind/features/memories/presentation/modals/memory_sheet.dart';
import 'package:caremind/features/memories/presentation/pages/record_memory_page.dart';
import 'package:caremind/features/memories/presentation/pages/timeline_page.dart';
import 'package:caremind/features/memories/presentation/state/memories_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/caregiver_fakes.dart';
import '../../helpers/chat_test_app.dart' show StubHome;
import '../../helpers/memory_fakes.dart';
import '../../helpers/stub_dio.dart';
import '../../helpers/test_app.dart';

void main() {
  group('data', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('a DTO reads category, photo and who added it', () {
      final m = MemoryDto.fromJson(const {
        'id': 30,
        'raw_text': 'Eid',
        'category': 'Family',
        'image_data': 'abc',
        'creator_role': 'Caregiver',
        'elderly_first_name': 'Rahim',
      }).toDomain();
      expect(m.category, MemoryCategory.family);
      expect(m.photo, 'abc');
      expect(m.byCaregiver, isTrue);
      expect(
        MemoryDto.fromJson(const {'category': 'Weird'}).toDomain().category,
        isNull,
      );
    });

    test('the saved copy has no photos; offline it comes back', () async {
      var online = true;
      final store = OfflineStore();
      final repo = MemoriesRepositoryImpl(
        stubDio(
          (_) => online
              ? (
                  200,
                  [
                    {'id': 30, 'raw_text': 'Eid', 'image_data': 'abc'},
                  ],
                )
              : null,
        ),
        store,
      );
      expect((await repo.page()).items.single.photo, 'abc');
      expect(
        (await store.read(CacheKey.memories)).single.containsKey('image_data'),
        isFalse,
      );
      online = false;
      final saved = await repo.page();
      expect(saved.fromCache, isTrue);
      expect(saved.items.single.photo, isNull);
    });

    test('offline: words are queued, a photo is not', () async {
      final store = OfflineStore();
      final repo = MemoriesRepositoryImpl(stubDio((_) => null), store);
      expect(
        await repo.add(
          const MemoryDraft(text: 'চাবি দরজার পাশে'),
          queueOffline: true,
        ),
        isA<MemoryQueued>(),
      );
      await expectLater(
        repo.add(
          const MemoryDraft(text: 'x', photo: 'abc'),
          queueOffline: true,
        ),
        throwsA(isA<OfflineFailure>()),
      );
      expect(await store.queued(QueueKey.memory), hasLength(1));
    });
  });

  group('state', () {
    late FakeMemoriesRepository repo;
    late ProviderContainer container;

    setUp(() {
      repo = FakeMemoriesRepository(hasMore: true);
      container = ProviderContainer(
        overrides: [memoriesRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
    });

    test(
      'load more appends once; a failure keeps the list and offers retry',
      () async {
        await container.read(memoriesProvider.future);
        final controller = container.read(memoriesProvider.notifier);
        await Future.wait([controller.loadMore(), controller.loadMore()]);
        expect(repo.calls.where((c) => c == 'page:30'), hasLength(1));
        expect(container.read(memoriesProvider).value?.items, hasLength(3));

        await container.read(memoriesProvider.notifier).refresh();
        repo.nextFailure = const OfflineFailure();
        await controller.loadMore();
        final state = container.read(memoriesProvider).value!;
        expect(state.items, hasLength(2));
        expect(state.loadMoreFailure, isA<OfflineFailure>());
        expect(state.isLoadingMore, isFalse);
      },
    );

    MemoryEditor editor(MemoryOwner owner) {
      container.listen(memoryEditorProvider(owner), (_, _) {});
      return container.read(memoryEditorProvider(owner).notifier);
    }

    test('words or a photo are required; then a person', () async {
      final e = editor(MemoryOwner.caregiver);
      await e.add(const MemoryDraft(text: '  '));
      expect(
        container.read(memoryEditorProvider(MemoryOwner.caregiver)).problem,
        MemoryProblem.empty,
      );
      await e.add(const MemoryDraft(text: 'x'), personChosen: false);
      expect(
        container.read(memoryEditorProvider(MemoryOwner.caregiver)).problem,
        MemoryProblem.missingPerson,
      );
      expect(repo.calls.where((c) => c == 'add'), isEmpty);
    });

    test(
      'offline with a photo explains that a photo needs the internet',
      () async {
        repo.failure = const OfflineFailure();
        await editor(
          MemoryOwner.elderly,
        ).add(const MemoryDraft(text: 'x', photo: tinyPhoto));
        expect(
          container.read(memoryEditorProvider(MemoryOwner.elderly)).problem,
          MemoryProblem.offlinePhoto,
        );
      },
    );
  });

  group('screens', () {
    late FakeMemoriesRepository repo;

    setUp(() => repo = FakeMemoriesRepository());

    GoRouter router(String location) => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: location,
      routes: [
        caregiverMemoriesRoute(),
        appRoute(
          path: AppPaths.elderlyHome,
          showBottomNav: false,
          builder: (_, _) => const StubHome(label: 'elderly home'),
          routes: [elderlyTimelineRoute()],
        ),
      ],
    );

    Widget app(GoRouter r, {double scale = 1.0}) => routerTestApp(
      router: r,
      textScale: scale,
      overrides: [
        memoriesRepositoryProvider.overrideWithValue(repo),
        careSpaceRepositoryProvider.overrideWithValue(
          FakeCareSpaceRepository(),
        ),
        photoPickerProvider.overrideWithValue(FakePhotoPicker()),
        speechInputProvider.overrideWithValue(FakeDictation()),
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
        AppPaths.caregiverMemoriesRoot,
        AppPaths.caregiverMemories(category: 'family'),
        AppPaths.caregiverMemoryNew,
        AppPaths.caregiverMemoryEdit(31),
        AppPaths.caregiverMemoryPhoto(30),
        AppPaths.elderlyTimeline,
        AppPaths.elderlyRecordMemory,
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

    testWidgets('the category filter lives in the link, with no back entry', (
      tester,
    ) async {
      final r = await open(tester, AppPaths.caregiverMemoriesRoot);
      expect(find.text('চশমা টেবিলের ড্রয়ারে'), findsOneWidget);
      await tester.tap(find.text('পরিবার').first);
      await tester.pumpAndSettle();
      expect(r.state.uri.queryParameters['category'], 'family');
      expect(find.text('চশমা টেবিলের ড্রয়ারে'), findsNothing);
      expect(r.canPop(), isFalse);
    });

    testWidgets('a caregiver chooses who; a photo and dictation are added', (
      tester,
    ) async {
      final r = await open(tester, AppPaths.caregiverMemoryNew);
      final sheet = find.byType(MemorySheet);
      await tester.tap(
        find.descendant(
          of: sheet,
          matching: find.byTooltip('ভয়েস দিয়ে লিখুন'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('আমার চাবি দরজার পাশে'), findsOneWidget);
      await tester.ensureVisible(find.text('ছবি তুলুন'));
      await tester.tap(find.text('ছবি তুলুন'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('মেমরিতে সংরক্ষণ করুন'));
      await tester.tap(find.text('মেমরিতে সংরক্ষণ করুন'));
      await tester.pumpAndSettle();
      expect(find.text('স্মৃতিটি কার জন্য, আগে বেছে নিন'), findsOneWidget);

      await tester.ensureVisible(find.text('Rahim Uddin').last);
      await tester.tap(find.text('Rahim Uddin').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('মেমরিতে সংরক্ষণ করুন'));
      await tester.tap(find.text('মেমরিতে সংরক্ষণ করুন'));
      await tester.pumpAndSettle();
      expect(repo.lastDraft?.elderlyId, 5);
      expect(repo.lastDraft?.photo, tinyPhoto);
      expect(r.state.uri.path, AppPaths.caregiverMemoriesRoot);
    });

    testWidgets('recording a memory returns to the timeline beneath', (
      tester,
    ) async {
      final r = await open(tester, AppPaths.elderlyRecordMemory);
      expect(find.byType(TimelinePage, skipOffstage: false), findsOneWidget);
      await tester.tap(find.text('দরজার চাবি আলমারির উপরে আছে'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('সংরক্ষণ করুন'));
      await tester.tap(find.text('সংরক্ষণ করুন'));
      await tester.pumpAndSettle();
      expect(repo.lastDraft?.text, 'দরজার চাবি আলমারির উপরে আছে');
      expect(find.byType(RecordMemoryPage), findsNothing);
      expect(r.state.uri.path, AppPaths.elderlyTimeline);
    });

    testWidgets('load more shows its footer and appends', (tester) async {
      repo.hasMore = true;
      await open(tester, AppPaths.elderlyTimeline);
      await tester.scrollUntilVisible(find.text('আরও স্মৃতি দেখুন'), 200);
      await tester.tap(find.text('আরও স্মৃতি দেখুন'));
      await tester.pumpAndSettle();
      expect(find.text('Older memory'), findsOneWidget);
    });

    testWidgets('offline: the note shows and editing is hidden', (
      tester,
    ) async {
      repo.fromCache = true;
      await open(tester, AppPaths.elderlyTimeline);
      expect(
        find.text('অফলাইন মোড: সংরক্ষিত স্মৃতি দেখানো হচ্ছে'),
        findsOneWidget,
      );
      expect(find.byTooltip('মুছুন'), findsNothing);
    });

    testWidgets('a stale memory id cannot be deleted', (tester) async {
      await open(tester, AppPaths.elderlyMemoryDelete(999));
      expect(find.text('এই স্মৃতিটি আর পাওয়া যাচ্ছে না।'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'মুছুন'), findsNothing);
    });
  });
}
