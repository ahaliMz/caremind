import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/logger/app_logger.dart';
import '../../data/brain_repository_impl.dart';
import '../../domain/brain_exercise.dart';

part 'brain_controller.freezed.dart';

/// Where the questions come from; replaced in tests for fixed questions.
final brainExerciseMakerProvider = Provider<BrainExerciseMaker>(
  (ref) => BrainExerciseMaker(Random()),
);

final brainControllerProvider =
    NotifierProvider.autoDispose<BrainController, BrainState>(
      BrainController.new,
    );

@freezed
abstract class BrainState with _$BrainState {
  const factory BrainState({
    @Default(<BrainQuestion>[]) List<BrainQuestion> questions,
    @Default(0) int index,

    /// Choices already tried and not right; they can no longer be tapped.
    @Default(<Object>{}) Set<Object> tried,

    /// The current question is answered right; "next" shows.
    @Default(false) bool solved,

    /// The pictures of a "remember" question are still being looked at.
    @Default(false) bool looking,

    /// Right at the first try so far.
    @Default(0) int correct,
    @Default(false) bool finished,
  }) = _BrainState;

  const BrainState._();

  BrainQuestion? get question =>
      finished || index >= questions.length ? null : questions[index];
  bool get isLast => index == questions.length - 1;
}

/// One brain exercise: every question is answered in the end, at the person's
/// own pace. A wrong choice only invites another look.
class BrainController extends AutoDisposeNotifier<BrainState> {
  final _clock = Stopwatch();

  @override
  BrainState build() => const BrainState();

  void start() {
    _clock
      ..reset()
      ..start();
    final questions = ref.read(brainExerciseMakerProvider).make();
    state = BrainState(
      questions: questions,
      looking: questions.first is RememberQuestion,
    );
  }

  /// The person has looked at the pictures long enough.
  void hidePictures() => state = state.copyWith(looking: false);

  /// Returns true when [choice] is right.
  bool choose(Object choice) {
    final question = state.question;
    if (question == null || state.solved || state.looking) return false;
    if (!question.isRight(choice)) {
      state = state.copyWith(tried: {...state.tried, choice});
      return false;
    }
    state = state.copyWith(
      solved: true,
      correct: state.correct + (state.tried.isEmpty ? 1 : 0),
    );
    return true;
  }

  void next() {
    if (!state.solved) return;
    if (state.isLast) {
      _clock.stop();
      state = state.copyWith(finished: true);
      _log();
      return;
    }
    final index = state.index + 1;
    state = state.copyWith(
      index: index,
      tried: const {},
      solved: false,
      looking: state.questions[index] is RememberQuestion,
    );
  }

  void _log() {
    // Best effort: a lost record must never interrupt the person.
    unawaited(
      ref
          .read(brainRepositoryProvider)
          .logExercise(
            total: state.questions.length,
            correct: state.correct,
            seconds: _clock.elapsed.inSeconds,
          )
          .catchError((Object error) {
            AppLogger.warn(
              'Could not record the brain exercise',
              error is Failure ? error.runtimeType : error,
            );
          }),
    );
  }
}
