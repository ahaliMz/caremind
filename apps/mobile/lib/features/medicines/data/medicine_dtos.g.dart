// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleDto _$ScheduleDtoFromJson(Map<String, dynamic> json) => _ScheduleDto(
  id: _int(json['id']),
  timeOfDay: json['time_of_day'] == null ? '' : _text(json['time_of_day']),
);

Map<String, dynamic> _$ScheduleDtoToJson(_ScheduleDto instance) =>
    <String, dynamic>{'id': instance.id, 'time_of_day': instance.timeOfDay};

_MedicineDto _$MedicineDtoFromJson(Map<String, dynamic> json) => _MedicineDto(
  id: _int(json['id']),
  name: json['name'] == null ? '' : _text(json['name']),
  dosage: json['dosage'] == null ? '' : _text(json['dosage']),
  instructions: json['instructions'] == null ? '' : _text(json['instructions']),
  elderlyId: _intOrNull(json['elderly_id']),
  elderlyFirstName: json['elderly_first_name'] == null
      ? ''
      : _text(json['elderly_first_name']),
  elderlyLastName: json['elderly_last_name'] == null
      ? ''
      : _text(json['elderly_last_name']),
  schedules:
      (json['schedules'] as List<dynamic>?)
          ?.map((e) => ScheduleDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ScheduleDto>[],
);

Map<String, dynamic> _$MedicineDtoToJson(_MedicineDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'dosage': instance.dosage,
      'instructions': instance.instructions,
      'elderly_id': instance.elderlyId,
      'elderly_first_name': instance.elderlyFirstName,
      'elderly_last_name': instance.elderlyLastName,
      'schedules': instance.schedules,
    };

_TodayDoseDto _$TodayDoseDtoFromJson(Map<String, dynamic> json) =>
    _TodayDoseDto(
      id: _intOrNull(json['id']),
      medicineId: _intOrNull(json['medicine_id']),
      scheduleId: _intOrNull(json['schedule_id']),
      medicineName: json['medicine_name'] == null
          ? ''
          : _text(json['medicine_name']),
      dosage: json['dosage'] == null ? '' : _text(json['dosage']),
      instructions: json['instructions'] == null
          ? ''
          : _text(json['instructions']),
      timeOfDay: json['time_of_day'] == null ? '' : _text(json['time_of_day']),
      status: json['status'] == null ? '' : _text(json['status']),
    );

Map<String, dynamic> _$TodayDoseDtoToJson(_TodayDoseDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'medicine_id': instance.medicineId,
      'schedule_id': instance.scheduleId,
      'medicine_name': instance.medicineName,
      'dosage': instance.dosage,
      'instructions': instance.instructions,
      'time_of_day': instance.timeOfDay,
      'status': instance.status,
    };
