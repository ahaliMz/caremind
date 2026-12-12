// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AlertDto _$AlertDtoFromJson(Map<String, dynamic> json) => _AlertDto(
  id: _int(json['id']),
  alertType: json['alert_type'] == null ? '' : _text(json['alert_type']),
  status: json['status'] == null ? '' : _text(json['status']),
  createdAt: json['created_at'] == null ? '' : _text(json['created_at']),
  firstName: json['first_name'] == null ? '' : _text(json['first_name']),
  lastName: json['last_name'] == null ? '' : _text(json['last_name']),
  patientPhone: json['patient_phone'] == null
      ? ''
      : _text(json['patient_phone']),
  topicName: json['topic_name'] == null ? '' : _text(json['topic_name']),
  questionCount: _intOrNull(json['question_count']),
  dosage: json['dosage'] == null ? '' : _text(json['dosage']),
);

Map<String, dynamic> _$AlertDtoToJson(_AlertDto instance) => <String, dynamic>{
  'id': instance.id,
  'alert_type': instance.alertType,
  'status': instance.status,
  'created_at': instance.createdAt,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'patient_phone': instance.patientPhone,
  'topic_name': instance.topicName,
  'question_count': instance.questionCount,
  'dosage': instance.dosage,
};
