import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/mood.dart';

part 'mood_dtos.freezed.dart';
part 'mood_dtos.g.dart';

/// `GET /moods/today`
@freezed
abstract class TodayMoodDto with _$TodayMoodDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TodayMoodDto({@Default(false) bool checkedIn, String? mood}) =
      _TodayMoodDto;

  factory TodayMoodDto.fromJson(Map<String, dynamic> json) =>
      _$TodayMoodDtoFromJson(json);

  const TodayMoodDto._();

  TodayMood toDomain() =>
      TodayMood(checkedIn: checkedIn, mood: Mood.fromServer(mood));
}

@freezed
abstract class MoodContactDto with _$MoodContactDto {
  const factory MoodContactDto({
    @Default('') String name,
    @Default('') String phone,
  }) = _MoodContactDto;

  factory MoodContactDto.fromJson(Map<String, dynamic> json) =>
      _$MoodContactDtoFromJson(json);
}

/// `POST /moods`
@freezed
abstract class CheckInResponseDto with _$CheckInResponseDto {
  const factory CheckInResponseDto({
    required String mood,
    @Default('') String reply,
    @Default(<MoodContactDto>[]) List<MoodContactDto> contacts,
  }) = _CheckInResponseDto;

  factory CheckInResponseDto.fromJson(Map<String, dynamic> json) =>
      _$CheckInResponseDtoFromJson(json);

  const CheckInResponseDto._();

  MoodCheckInResult? toDomain() {
    final parsed = Mood.fromServer(mood);
    if (parsed == null) return null;
    return MoodCheckInResult(
      mood: parsed,
      reply: reply.trim(),
      contacts: [
        for (final c in contacts)
          if (c.phone.trim().isNotEmpty)
            MoodContact(
              name: c.name.trim().isEmpty ? c.phone : c.name.trim(),
              phone: c.phone,
            ),
      ],
    );
  }
}

@freezed
abstract class MoodDayDto with _$MoodDayDto {
  const factory MoodDayDto({required String date, String? mood}) = _MoodDayDto;

  factory MoodDayDto.fromJson(Map<String, dynamic> json) =>
      _$MoodDayDtoFromJson(json);
}

@freezed
abstract class MoodTotalsDto with _$MoodTotalsDto {
  const factory MoodTotalsDto({
    @Default(0) int good,
    @Default(0) int okay,
    @Default(0) int low,
  }) = _MoodTotalsDto;

  factory MoodTotalsDto.fromJson(Map<String, dynamic> json) =>
      _$MoodTotalsDtoFromJson(json);
}

@freezed
abstract class MoodElderlyDto with _$MoodElderlyDto {
  const factory MoodElderlyDto({required int id, @Default('') String name}) =
      _MoodElderlyDto;

  factory MoodElderlyDto.fromJson(Map<String, dynamic> json) =>
      _$MoodElderlyDtoFromJson(json);
}

@freezed
abstract class MoodLatestDto with _$MoodLatestDto {
  const factory MoodLatestDto({
    required String mood,
    String? note,
    @Default('checkin') String source,
  }) = _MoodLatestDto;

  factory MoodLatestDto.fromJson(Map<String, dynamic> json) =>
      _$MoodLatestDtoFromJson(json);
}

/// `GET /moods`
@freezed
abstract class MoodHistoryDto with _$MoodHistoryDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MoodHistoryDto({
    required MoodElderlyDto elderly,
    @Default(<MoodDayDto>[]) List<MoodDayDto> days,
    @Default(MoodTotalsDto()) MoodTotalsDto totals,
    @Default(0) int lowStreak,
    MoodLatestDto? latest,
  }) = _MoodHistoryDto;

  factory MoodHistoryDto.fromJson(Map<String, dynamic> json) =>
      _$MoodHistoryDtoFromJson(json);

  const MoodHistoryDto._();

  MoodHistory toDomain() {
    final latestMood = Mood.fromServer(latest?.mood);
    final note = latest?.note?.trim();
    return MoodHistory(
      elderlyId: elderly.id,
      elderlyName: elderly.name,
      days: [
        for (final d in days)
          if (DateTime.tryParse(d.date) case final date?)
            MoodDay(date: date, mood: Mood.fromServer(d.mood)),
      ],
      goodDays: totals.good,
      okayDays: totals.okay,
      lowDays: totals.low,
      lowStreak: lowStreak,
      latest: latestMood == null
          ? null
          : MoodEntry(
              mood: latestMood,
              fromChat: latest?.source == 'chat',
              note: note == null || note.isEmpty ? null : note,
            ),
    );
  }
}
