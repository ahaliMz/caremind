// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivityCountDto _$ActivityCountDtoFromJson(Map<String, dynamic> json) =>
    _ActivityCountDto(
      days: (json['days'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ActivityCountDtoToJson(_ActivityCountDto instance) =>
    <String, dynamic>{
      'days': instance.days,
      'correct': instance.correct,
      'total': instance.total,
    };

_ActivitySummaryDto _$ActivitySummaryDtoFromJson(Map<String, dynamic> json) =>
    _ActivitySummaryDto(
      calm: json['calm'] == null
          ? const ActivityCountDto()
          : ActivityCountDto.fromJson(json['calm'] as Map<String, dynamic>),
      stories: json['stories'] == null
          ? const ActivityCountDto()
          : ActivityCountDto.fromJson(json['stories'] as Map<String, dynamic>),
      brain: json['brain'] == null
          ? const ActivityCountDto()
          : ActivityCountDto.fromJson(json['brain'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ActivitySummaryDtoToJson(_ActivitySummaryDto instance) =>
    <String, dynamic>{
      'calm': instance.calm,
      'stories': instance.stories,
      'brain': instance.brain,
    };
