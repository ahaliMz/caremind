// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MemoryDto _$MemoryDtoFromJson(Map<String, dynamic> json) => _MemoryDto(
  id: _intOrNull(json['id']),
  rawText: json['raw_text'] == null ? '' : _text(json['raw_text']),
  category: json['category'] == null ? '' : _text(json['category']),
  imageData: json['image_data'] == null ? '' : _text(json['image_data']),
  elderlyId: _intOrNull(json['elderly_id']),
  elderlyFirstName: json['elderly_first_name'] == null
      ? ''
      : _text(json['elderly_first_name']),
  elderlyLastName: json['elderly_last_name'] == null
      ? ''
      : _text(json['elderly_last_name']),
  creatorRole: json['creator_role'] == null ? '' : _text(json['creator_role']),
);

Map<String, dynamic> _$MemoryDtoToJson(_MemoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'raw_text': instance.rawText,
      'category': instance.category,
      'image_data': instance.imageData,
      'elderly_id': instance.elderlyId,
      'elderly_first_name': instance.elderlyFirstName,
      'elderly_last_name': instance.elderlyLastName,
      'creator_role': instance.creatorRole,
    };
