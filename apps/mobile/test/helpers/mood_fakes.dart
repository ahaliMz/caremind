import 'dart:async';

import 'package:caremind/core/error/failure.dart';
import 'package:caremind/features/mood/domain/mood.dart';
import 'package:caremind/features/mood/domain/mood_repository.dart';

/// In-memory mood backend.
class FakeMoodRepository implements MoodRepository {
  FakeMoodRepository({this.todayMood, List<Mood?>? week})
    : week = week ?? List<Mood?>.filled(7, null);

  Mood? todayMood;

  /// Oldest first, today last; also used for 30 days (padded with empty days).
  List<Mood?> week;
  Failure? todayFailure;
  Failure? checkInFailure;
  Failure? historyFailure;
  Completer<void>? checkInGate;
  final List<Mood> checkIns = [];
  final List<({int? elderlyId, int days})> historyCalls = [];
  List<MoodContact> lowContacts = const [
    MoodContact(name: 'Nusrat Jahan', phone: '01700000001'),
  ];

  @override
  Future<TodayMood> today({required int tzOffsetMinutes}) async {
    if (todayFailure != null) throw todayFailure!;
    return TodayMood(checkedIn: todayMood != null, mood: todayMood);
  }

  @override
  Future<MoodCheckInResult> checkIn(
    Mood mood, {
    required String languageCode,
    required int tzOffsetMinutes,
  }) async {
    checkIns.add(mood);
    await checkInGate?.future;
    if (checkInFailure != null) throw checkInFailure!;
    todayMood = mood;
    return MoodCheckInResult(
      mood: mood,
      reply: 'Reply for ${mood.wire}',
      contacts: mood == Mood.low ? lowContacts : const [],
    );
  }

  @override
  Future<MoodHistory> history({
    int? elderlyId,
    required int days,
    required int tzOffsetMinutes,
  }) async {
    historyCalls.add((elderlyId: elderlyId, days: days));
    if (historyFailure != null) throw historyFailure!;
    final today = DateTime(2026, 12, 13);
    final moods = [
      ...List<Mood?>.filled((days - week.length).clamp(0, days), null),
      ...week.skip((week.length - days).clamp(0, week.length)),
    ];
    var streak = 0;
    for (final m in moods.reversed) {
      if (m != Mood.low) break;
      streak++;
    }
    return MoodHistory(
      elderlyId: elderlyId ?? 1,
      elderlyName: 'Rahim Uddin Chowdhury Ahmed',
      days: [
        for (var i = 0; i < days; i++)
          MoodDay(
            date: today.subtract(Duration(days: days - 1 - i)),
            mood: moods[i],
          ),
      ],
      goodDays: moods.where((m) => m == Mood.good).length,
      okayDays: moods.where((m) => m == Mood.okay).length,
      lowDays: moods.where((m) => m == Mood.low).length,
      lowStreak: streak,
      latest: moods.last == null
          ? null
          : MoodEntry(
              mood: moods.last!,
              fromChat: true,
              note: 'আমার খুব একা লাগছে, কেউ কথা বলে না',
            ),
    );
  }
}
