import 'package:freezed_annotation/freezed_annotation.dart';

part 'mood.freezed.dart';

/// How the elderly person feels, in their own words: three simple answers.
enum Mood {
  good('good'),
  okay('okay'),
  low('low');

  const Mood(this.wire);

  /// The server's value.
  final String wire;

  static Mood? fromServer(String? value) => switch (value) {
    'good' => Mood.good,
    'okay' => Mood.okay,
    'low' => Mood.low,
    _ => null,
  };
}

/// Today's check-in on the elderly person's own phone.
@freezed
abstract class TodayMood with _$TodayMood {
  const factory TodayMood({required bool checkedIn, Mood? mood}) = _TodayMood;
}

/// Someone the person can call after saying they feel low.
@freezed
abstract class MoodContact with _$MoodContact {
  const factory MoodContact({required String name, required String phone}) =
      _MoodContact;
}

/// The answer to a check-in: a kind reply, and people to call when low.
@freezed
abstract class MoodCheckInResult with _$MoodCheckInResult {
  const factory MoodCheckInResult({
    required Mood mood,
    required String reply,
    @Default(<MoodContact>[]) List<MoodContact> contacts,
  }) = _MoodCheckInResult;
}

/// One day: the day's latest mood, or null when nobody checked in.
@freezed
abstract class MoodDay with _$MoodDay {
  const factory MoodDay({required DateTime date, Mood? mood}) = _MoodDay;
}

/// The latest check-in, with the person's own words when they said it in chat.
@freezed
abstract class MoodEntry with _$MoodEntry {
  const factory MoodEntry({
    required Mood mood,
    required bool fromChat,
    String? note,
  }) = _MoodEntry;
}

/// A caregiver's view of one elderly person's mood over a number of days.
@freezed
abstract class MoodHistory with _$MoodHistory {
  const factory MoodHistory({
    required int elderlyId,
    required String elderlyName,
    required List<MoodDay> days,
    required int goodDays,
    required int okayDays,
    required int lowDays,
    required int lowStreak,
    MoodEntry? latest,
  }) = _MoodHistory;

  const MoodHistory._();

  bool get isEmpty => goodDays + okayDays + lowDays == 0;
}
