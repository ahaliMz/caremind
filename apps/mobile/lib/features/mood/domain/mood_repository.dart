import 'mood.dart';

/// Mood check-ins. Every method throws a `Failure` on error.
abstract interface class MoodRepository {
  Future<TodayMood> today({required int tzOffsetMinutes});

  Future<MoodCheckInResult> checkIn(
    Mood mood, {
    required String languageCode,
    required int tzOffsetMinutes,
  });

  /// [elderlyId] null: the first elderly member of the caregiver's care space.
  Future<MoodHistory> history({
    int? elderlyId,
    required int days,
    required int tzOffsetMinutes,
  });
}
