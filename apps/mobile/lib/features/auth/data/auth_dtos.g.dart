// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserDto _$UserDtoFromJson(Map<String, dynamic> json) => _UserDto(
  id: _readId(json['id']),
  email: json['email'] as String? ?? '',
  role: json['role'] as String? ?? '',
  firstName: json['first_name'] as String?,
  lastName: json['last_name'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$UserDtoToJson(_UserDto instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'role': instance.role,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'phone': instance.phone,
};

_SessionResponseDto _$SessionResponseDtoFromJson(Map<String, dynamic> json) =>
    _SessionResponseDto(
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
      user: json['user'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SessionResponseDtoToJson(_SessionResponseDto instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'refreshToken': instance.refreshToken,
      'user': instance.user,
    };

_ResetRequestDto _$ResetRequestDtoFromJson(Map<String, dynamic> json) =>
    _ResetRequestDto(
      emailSent: json['email_sent'] as bool? ?? false,
      caregiverNotified: json['caregiver_notified'] as bool? ?? false,
    );

Map<String, dynamic> _$ResetRequestDtoToJson(_ResetRequestDto instance) =>
    <String, dynamic>{
      'email_sent': instance.emailSent,
      'caregiver_notified': instance.caregiverNotified,
    };
