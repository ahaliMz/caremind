// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calm_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CalmContactDto _$CalmContactDtoFromJson(Map<String, dynamic> json) =>
    _CalmContactDto(
      name: json['name'] as String? ?? '',
      kind: json['kind'] as String?,
      phone: json['phone'] as String?,
    );

Map<String, dynamic> _$CalmContactDtoToJson(_CalmContactDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'kind': instance.kind,
      'phone': instance.phone,
    };

_OrientationDto _$OrientationDtoFromJson(Map<String, dynamic> json) =>
    _OrientationDto(
      name: json['name'] as String? ?? '',
      family:
          (json['family'] as List<dynamic>?)
              ?.map((e) => CalmContactDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CalmContactDto>[],
    );

Map<String, dynamic> _$OrientationDtoToJson(_OrientationDto instance) =>
    <String, dynamic>{'name': instance.name, 'family': instance.family};
