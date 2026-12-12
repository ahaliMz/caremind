// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HistoryItemDto _$HistoryItemDtoFromJson(Map<String, dynamic> json) =>
    _HistoryItemDto(
      id: (json['id'] as num).toInt(),
      questionText: json['question_text'] as String? ?? '',
      answerText: json['answer_text'] as String? ?? '',
    );

Map<String, dynamic> _$HistoryItemDtoToJson(_HistoryItemDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question_text': instance.questionText,
      'answer_text': instance.answerText,
    };
