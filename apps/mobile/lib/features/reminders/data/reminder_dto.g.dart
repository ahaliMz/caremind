// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReminderDto _$ReminderDtoFromJson(Map<String, dynamic> json) => _ReminderDto(
  id: _intOrNull(json['id']),
  title: json['title'] == null ? '' : _text(json['title']),
  timeOfDay: json['time_of_day'] == null ? '' : _text(json['time_of_day']),
  repeatType: json['repeat_type'] == null ? '' : _text(json['repeat_type']),
  elderlyId: _intOrNull(json['elderly_id']),
  elderlyFirstName: json['elderly_first_name'] == null
      ? ''
      : _text(json['elderly_first_name']),
  elderlyLastName: json['elderly_last_name'] == null
      ? ''
      : _text(json['elderly_last_name']),
);

Map<String, dynamic> _$ReminderDtoToJson(_ReminderDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'time_of_day': instance.timeOfDay,
      'repeat_type': instance.repeatType,
      'elderly_id': instance.elderlyId,
      'elderly_first_name': instance.elderlyFirstName,
      'elderly_last_name': instance.elderlyLastName,
    };
