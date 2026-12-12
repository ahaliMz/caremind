// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TodayMoodDto _$TodayMoodDtoFromJson(Map<String, dynamic> json) =>
    _TodayMoodDto(
      checkedIn: json['checked_in'] as bool? ?? false,
      mood: json['mood'] as String?,
    );

Map<String, dynamic> _$TodayMoodDtoToJson(_TodayMoodDto instance) =>
    <String, dynamic>{'checked_in': instance.checkedIn, 'mood': instance.mood};

_MoodContactDto _$MoodContactDtoFromJson(Map<String, dynamic> json) =>
    _MoodContactDto(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );

Map<String, dynamic> _$MoodContactDtoToJson(_MoodContactDto instance) =>
    <String, dynamic>{'name': instance.name, 'phone': instance.phone};

_CheckInResponseDto _$CheckInResponseDtoFromJson(Map<String, dynamic> json) =>
    _CheckInResponseDto(
      mood: json['mood'] as String,
      reply: json['reply'] as String? ?? '',
      contacts:
          (json['contacts'] as List<dynamic>?)
              ?.map((e) => MoodContactDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MoodContactDto>[],
    );

Map<String, dynamic> _$CheckInResponseDtoToJson(_CheckInResponseDto instance) =>
    <String, dynamic>{
      'mood': instance.mood,
      'reply': instance.reply,
      'contacts': instance.contacts,
    };

_MoodDayDto _$MoodDayDtoFromJson(Map<String, dynamic> json) =>
    _MoodDayDto(date: json['date'] as String, mood: json['mood'] as String?);

Map<String, dynamic> _$MoodDayDtoToJson(_MoodDayDto instance) =>
    <String, dynamic>{'date': instance.date, 'mood': instance.mood};

_MoodTotalsDto _$MoodTotalsDtoFromJson(Map<String, dynamic> json) =>
    _MoodTotalsDto(
      good: (json['good'] as num?)?.toInt() ?? 0,
      okay: (json['okay'] as num?)?.toInt() ?? 0,
      low: (json['low'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$MoodTotalsDtoToJson(_MoodTotalsDto instance) =>
    <String, dynamic>{
      'good': instance.good,
      'okay': instance.okay,
      'low': instance.low,
    };

_MoodElderlyDto _$MoodElderlyDtoFromJson(Map<String, dynamic> json) =>
    _MoodElderlyDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
    );

Map<String, dynamic> _$MoodElderlyDtoToJson(_MoodElderlyDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

_MoodLatestDto _$MoodLatestDtoFromJson(Map<String, dynamic> json) =>
    _MoodLatestDto(
      mood: json['mood'] as String,
      note: json['note'] as String?,
      source: json['source'] as String? ?? 'checkin',
    );

Map<String, dynamic> _$MoodLatestDtoToJson(_MoodLatestDto instance) =>
    <String, dynamic>{
      'mood': instance.mood,
      'note': instance.note,
      'source': instance.source,
    };

_MoodHistoryDto _$MoodHistoryDtoFromJson(Map<String, dynamic> json) =>
    _MoodHistoryDto(
      elderly: MoodElderlyDto.fromJson(json['elderly'] as Map<String, dynamic>),
      days:
          (json['days'] as List<dynamic>?)
              ?.map((e) => MoodDayDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MoodDayDto>[],
      totals: json['totals'] == null
          ? const MoodTotalsDto()
          : MoodTotalsDto.fromJson(json['totals'] as Map<String, dynamic>),
      lowStreak: (json['low_streak'] as num?)?.toInt() ?? 0,
      latest: json['latest'] == null
          ? null
          : MoodLatestDto.fromJson(json['latest'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MoodHistoryDtoToJson(_MoodHistoryDto instance) =>
    <String, dynamic>{
      'elderly': instance.elderly,
      'days': instance.days,
      'totals': instance.totals,
      'low_streak': instance.lowStreak,
      'latest': instance.latest,
    };
