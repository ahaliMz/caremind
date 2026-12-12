// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'care_space_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ElderlyMemberDto _$ElderlyMemberDtoFromJson(Map<String, dynamic> json) =>
    _ElderlyMemberDto(
      id: _int(json['id']),
      firstName: json['first_name'] == null ? '' : _text(json['first_name']),
      lastName: json['last_name'] == null ? '' : _text(json['last_name']),
      email: _optional(json['email']),
      phone: _optional(json['phone']),
      age: _intOrNull(json['age']),
      careLevel: json['care_level'] == null ? '' : _text(json['care_level']),
      medicalNotes: json['medical_notes'] == null
          ? ''
          : _text(json['medical_notes']),
      bloodGroup: json['blood_group'] == null ? '' : _text(json['blood_group']),
      allergies: json['allergies'] == null ? '' : _text(json['allergies']),
      chronicConditions: json['chronic_conditions'] == null
          ? ''
          : _text(json['chronic_conditions']),
      emergencyContactName: json['emergency_contact_name'] == null
          ? ''
          : _text(json['emergency_contact_name']),
      emergencyContactPhone: json['emergency_contact_phone'] == null
          ? ''
          : _text(json['emergency_contact_phone']),
      primaryDoctorName: json['primary_doctor_name'] == null
          ? ''
          : _text(json['primary_doctor_name']),
      primaryDoctorPhone: json['primary_doctor_phone'] == null
          ? ''
          : _text(json['primary_doctor_phone']),
    );

Map<String, dynamic> _$ElderlyMemberDtoToJson(_ElderlyMemberDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'email': instance.email,
      'phone': instance.phone,
      'age': instance.age,
      'care_level': instance.careLevel,
      'medical_notes': instance.medicalNotes,
      'blood_group': instance.bloodGroup,
      'allergies': instance.allergies,
      'chronic_conditions': instance.chronicConditions,
      'emergency_contact_name': instance.emergencyContactName,
      'emergency_contact_phone': instance.emergencyContactPhone,
      'primary_doctor_name': instance.primaryDoctorName,
      'primary_doctor_phone': instance.primaryDoctorPhone,
    };

_CareSpaceDto _$CareSpaceDtoFromJson(Map<String, dynamic> json) =>
    _CareSpaceDto(
      id: _int(json['id']),
      name: json['name'] == null ? '' : _text(json['name']),
      familyCode: json['family_code'] == null ? '' : _text(json['family_code']),
    );

Map<String, dynamic> _$CareSpaceDtoToJson(_CareSpaceDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'family_code': instance.familyCode,
    };

_CareMemberDto _$CareMemberDtoFromJson(Map<String, dynamic> json) =>
    _CareMemberDto(
      id: _int(json['id']),
      role: json['role'] == null ? '' : _text(json['role']),
      firstName: json['first_name'] == null ? '' : _text(json['first_name']),
      lastName: json['last_name'] == null ? '' : _text(json['last_name']),
      email: json['email'] == null ? '' : _text(json['email']),
      phone: _optional(json['phone']),
    );

Map<String, dynamic> _$CareMemberDtoToJson(_CareMemberDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': instance.role,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'email': instance.email,
      'phone': instance.phone,
    };
