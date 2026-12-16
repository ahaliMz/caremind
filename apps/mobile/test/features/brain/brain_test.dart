import 'dart:math';

import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/features/brain/data/brain_repository_impl.dart';
import 'package:caremind/features/brain/domain/brain_exercise.dart';
import 'package:caremind/features/brain/domain/brain_repository.dart';
import 'package:caremind/features/brain/presentation/brain_routes.dart';
import 'package:caremind/features/brain/presentation/state/brain_controller.dart';
import 'package:caremind/features/brain/presentation/widgets/brain_entry_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/test_app.dart';

class _Repo implements BrainRepository {
  final sessions = <({int total, int correct})>[];
  Failure? failure;

  @override
  Future<void> logExercise({
    required int total,
    required int correct,
    required int seconds,
  }) async {
    if (failure != null) throw failure!;
    sessions.add((total: total, correct: correct));
  }
}

/// One question of each kind, always the same.
class _FixedMaker extends BrainExerciseMaker {
  _FixedMaker() : super(Random(1));

  @override
  List<BrainQuestion> make() => const [
    BrainQuestion.oddOneOut(
      options: [
        BrainPicture.apple,
        BrainPicture.cow,
        BrainPicture.mango,
        BrainPicture.grapes,
      ],
      answer: BrainPicture.cow,
    ),
    BrainQuestion.remember(
      shown: [BrainPicture.bus, BrainPicture.cat, BrainPicture.boat],
      options: [BrainPicture.hen, BrainPicture.cat, BrainPicture.fish],
      answer: BrainPicture.cat,
    ),
    BrainQuestion.sum(a: 7, b: 5, options: [11, 12, 13], answer: 12),
    BrainQuestion.nextDay(day: 1, options: [4, 2, 6], answer: 2),
  ];
}

void main() {
  test('every question has one right answer among different choices', () {
    for (var seed = 0; seed < 300; seed++) {
      final questions = BrainExerciseMaker(Random(seed)).make();
      expect(questions, hasLength(5));
      for (final q in questions) {
        expect(q.choices.toSet(), hasLength(q.choices.length), reason: '$q');
        expect(q.choices.where(q.isRight), hasLength(1), reason: '$q');
        switch (q) {
          case OddOneOutQuestion(:final options, :final answer):
            final same = options.where((p) => p != answer);
            expect(same.map((p) => p.group).toSet(), hasLength(1));
            expect(same.first.group, isNot(answer.group));
          case RememberQuestion(:final shown, :final options):
            expect(options.where(shown.contains), hasLength(1));
          case SumQuestion(:final a, :final b, :final answer):
            expect(a + b, answer);
          case NextDayQuestion(:final day, :final answer):
            expect(answer, day == 7 ? 1 : day + 1);
        }
      }
    }
  });

  group('page', () {
    late _Repo repo;
    setUp(() => repo = _Repo());

    Widget app(String location, {double scale = 1}) => routerTestApp(
      textScale: scale,
      overrides: <Override>[
        brainRepositoryProvider.overrideWithValue(repo),
        brainExerciseMakerProvider.overrideWithValue(_FixedMaker()),
      ],
      router: GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: location,
        routes: [
          appRoute(
            path: AppPaths.elderlyHome,
            showBottomNav: false,
            builder: (_, _) =>
                Scaffold(body: ListView(children: const [BrainEntryCard()])),
            routes: [brainRoute()],
          ),
        ],
      ),
    );

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    testWidgets('a whole exercise: wrong first, then right, then recorded', (
      tester,
    ) async {
      useTestWindow(tester, testSizes.last);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(AppPaths.elderlyHome));
      await tester.pumpAndSettle();
      await tap(tester, 'মস্তিষ্কের ব্যায়াম');
      await tap(tester, 'শুরু করুন');

      await tap(tester, 'আপেল');
      expect(find.text('এটা নয়। আরেকবার দেখুন।'), findsOneWidget);
      await tap(tester, 'পরেরটা');
      expect(find.text('গরু'), findsOneWidget, reason: 'not solved yet');
      await tap(tester, 'গরু');
      expect(find.text('বাহ! একদম ঠিক।'), findsOneWidget);
      await tap(tester, 'পরেরটা');

      expect(find.text('এগুলো দেখে মনে রাখুন'), findsOneWidget);
      await tap(tester, 'দেখেছি');
      expect(find.text('বাস'), findsNothing, reason: 'pictures are hidden');
      await tap(tester, 'বিড়াল');
      await tap(tester, 'পরেরটা');

      expect(find.text('৭ + ৫ কত হয়?'), findsOneWidget);
      await tap(tester, '১২');
      await tap(tester, 'পরেরটা');

      expect(find.text('সোমবার-এর পরের দিন কী বার?'), findsOneWidget);
      await tap(tester, 'মঙ্গলবার');
      expect(repo.sessions, isEmpty);
      await tap(tester, 'শেষ করুন');
      expect(
        find.text('খুব ভালো! আপনি ৪টি প্রশ্ন শেষ করেছেন।'),
        findsOneWidget,
      );
      expect(repo.sessions.single, (total: 4, correct: 3));

      await tap(tester, 'হোমে ফিরুন');
      expect(find.byType(BrainEntryCard), findsOneWidget);
    });

    testWidgets('without internet the exercise still ends normally', (
      tester,
    ) async {
      repo.failure = const OfflineFailure();
      await tester.pumpWidget(app(AppPaths.elderlyBrain));
      await tester.pumpAndSettle();
      await tap(tester, 'শুরু করুন');
      for (final answers in [
        ['গরু'],
        ['দেখেছি', 'বিড়াল'],
        ['১২'],
        ['মঙ্গলবার'],
      ]) {
        for (final a in answers) {
          await tap(tester, a);
        }
        await tap(tester, a4(answers));
      }
      expect(tester.takeException(), isNull);
      expect(find.text('আবার করুন'), findsOneWidget);
    });

    testWidgets('start, looking and question fit every size and text scale', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final size in testSizes) {
        for (final scale in testScales) {
          useTestWindow(tester, size);
          await tester.pumpWidget(app(AppPaths.elderlyBrain, scale: scale));
          await tester.pumpAndSettle();
          final reason = '$size x$scale';
          expect(tester.takeException(), isNull, reason: 'start $reason');
          await tap(tester, 'শুরু করুন');
          await tap(tester, 'গরু');
          expect(tester.takeException(), isNull, reason: 'question $reason');
          await tap(tester, 'পরেরটা');
          expect(tester.takeException(), isNull, reason: 'looking $reason');
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    });
  });
}

/// The button after answering: the last question ends the exercise.
String a4(List<String> answers) =>
    answers.contains('মঙ্গলবার') ? 'শেষ করুন' : 'পরেরটা';
