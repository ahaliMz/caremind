import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'brain_exercise.freezed.dart';

/// What belongs together, so "which one is different?" has one clear answer.
enum PictureGroup { fruit, animal, vehicle }

/// Everyday things with a picture everyone knows.
enum BrainPicture {
  apple('🍎', PictureGroup.fruit),
  banana('🍌', PictureGroup.fruit),
  mango('🥭', PictureGroup.fruit),
  grapes('🍇', PictureGroup.fruit),
  cow('🐄', PictureGroup.animal),
  cat('🐈', PictureGroup.animal),
  hen('🐔', PictureGroup.animal),
  fish('🐟', PictureGroup.animal),
  bus('🚌', PictureGroup.vehicle),
  bicycle('🚲', PictureGroup.vehicle),
  train('🚆', PictureGroup.vehicle),
  boat('⛵', PictureGroup.vehicle);

  const BrainPicture(this.emoji, this.group);
  final String emoji;
  final PictureGroup group;
}

/// One question: what to ask and [options] to tap, of which [answer] is right.
/// Options are pictures, numbers or weekdays (1 = Monday), by kind.
@freezed
sealed class BrainQuestion with _$BrainQuestion {
  /// Three of one group and one of another: which one is different?
  const factory BrainQuestion.oddOneOut({
    required List<BrainPicture> options,
    required BrainPicture answer,
  }) = OddOneOutQuestion;

  /// [shown] is looked at first, then hidden: which one was there?
  const factory BrainQuestion.remember({
    required List<BrainPicture> shown,
    required List<BrainPicture> options,
    required BrainPicture answer,
  }) = RememberQuestion;

  /// A small sum.
  const factory BrainQuestion.sum({
    required int a,
    required int b,
    required List<int> options,
    required int answer,
  }) = SumQuestion;

  /// Which day comes after [day]?
  const factory BrainQuestion.nextDay({
    required int day,
    required List<int> options,
    required int answer,
  }) = NextDayQuestion;

  const BrainQuestion._();

  /// The answers to tap, whatever the kind of question.
  List<Object> get choices => switch (this) {
    OddOneOutQuestion(:final options) => options,
    RememberQuestion(:final options) => options,
    SumQuestion(:final options) => options,
    NextDayQuestion(:final options) => options,
  };

  bool isRight(Object choice) => switch (this) {
    OddOneOutQuestion(:final answer) => choice == answer,
    RememberQuestion(:final answer) => choice == answer,
    SumQuestion(:final answer) => choice == answer,
    NextDayQuestion(:final answer) => choice == answer,
  };
}

/// Makes a short exercise on the phone itself, so it works without internet.
class BrainExerciseMaker {
  BrainExerciseMaker(this._random);

  final Random _random;

  /// A mixed set of five easy questions.
  List<BrainQuestion> make() => [
    oddOneOut(),
    sum(),
    remember(),
    nextDay(),
    oddOneOut(),
  ];

  List<T> _pick<T>(Iterable<T> from, int count) =>
      (from.toList()..shuffle(_random)).take(count).toList();

  BrainQuestion oddOneOut() {
    final groups = _pick(PictureGroup.values, 2);
    final same = _pick(
      BrainPicture.values.where((p) => p.group == groups.first),
      3,
    );
    final odd = _pick(
      BrainPicture.values.where((p) => p.group == groups.last),
      1,
    ).single;
    return BrainQuestion.oddOneOut(
      options: [...same, odd]..shuffle(_random),
      answer: odd,
    );
  }

  BrainQuestion remember() {
    final pictures = _pick(BrainPicture.values, 5);
    final shown = pictures.take(3).toList();
    final answer = shown[_random.nextInt(shown.length)];
    return BrainQuestion.remember(
      shown: shown,
      options: [answer, ...pictures.skip(3)]..shuffle(_random),
      answer: answer,
    );
  }

  BrainQuestion sum() {
    final a = 1 + _random.nextInt(9);
    final b = 1 + _random.nextInt(5);
    final answer = a + b;
    return BrainQuestion.sum(
      a: a,
      b: b,
      options: [answer, answer + 1, answer > 2 ? answer - 1 : answer + 2]
        ..shuffle(_random),
      answer: answer,
    );
  }

  BrainQuestion nextDay() {
    final day = 1 + _random.nextInt(DateTime.daysPerWeek);
    int after(int steps) => (day - 1 + steps) % DateTime.daysPerWeek + 1;
    return BrainQuestion.nextDay(
      day: day,
      options: [after(1), after(3), after(5)]..shuffle(_random),
      answer: after(1),
    );
  }
}
