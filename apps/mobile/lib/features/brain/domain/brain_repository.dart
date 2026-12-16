/// Records finished brain exercises for the family's view. Throws a `Failure`.
abstract interface class BrainRepository {
  /// [correct]: answered right at the first try, out of [total].
  Future<void> logExercise({
    required int total,
    required int correct,
    required int seconds,
  });
}
