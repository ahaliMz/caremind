// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ask_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AskResponseDto _$AskResponseDtoFromJson(Map<String, dynamic> json) =>
    _AskResponseDto(
      answer: json['answer'] as String? ?? '',
      intent: json['intent'] as String?,
      actionTaken: json['action_taken'] as String?,
      navigateTo: json['navigate_to'] as String?,
      matchedImageData: json['matched_image_data'] as String?,
      matchedMemoryId: (json['matched_memory_id'] as num?)?.toInt(),
      questionId: (json['question_id'] as num?)?.toInt(),
      contacts:
          (json['contacts'] as List<dynamic>?)
              ?.map((e) => ContactDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ContactDto>[],
      createdMedicine: json['created_medicine'] == null
          ? null
          : CreatedMedicineDto.fromJson(
              json['created_medicine'] as Map<String, dynamic>,
            ),
      createdReminder: json['created_reminder'] == null
          ? null
          : CreatedReminderDto.fromJson(
              json['created_reminder'] as Map<String, dynamic>,
            ),
      suggestedReplies:
          (json['suggested_replies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      suggestedAction: json['suggested_action'] as String?,
    );

Map<String, dynamic> _$AskResponseDtoToJson(_AskResponseDto instance) =>
    <String, dynamic>{
      'answer': instance.answer,
      'intent': instance.intent,
      'action_taken': instance.actionTaken,
      'navigate_to': instance.navigateTo,
      'matched_image_data': instance.matchedImageData,
      'matched_memory_id': instance.matchedMemoryId,
      'question_id': instance.questionId,
      'contacts': instance.contacts,
      'created_medicine': instance.createdMedicine,
      'created_reminder': instance.createdReminder,
      'suggested_replies': instance.suggestedReplies,
      'suggested_action': instance.suggestedAction,
    };

_ContactDto _$ContactDtoFromJson(Map<String, dynamic> json) => _ContactDto(
  name: json['name'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
);

Map<String, dynamic> _$ContactDtoToJson(_ContactDto instance) =>
    <String, dynamic>{'name': instance.name, 'phone': instance.phone};

_CreatedMedicineDto _$CreatedMedicineDtoFromJson(Map<String, dynamic> json) =>
    _CreatedMedicineDto(
      name: json['name'] as String? ?? '',
      dosage: json['dosage'] as String? ?? '',
    );

Map<String, dynamic> _$CreatedMedicineDtoToJson(_CreatedMedicineDto instance) =>
    <String, dynamic>{'name': instance.name, 'dosage': instance.dosage};

_CreatedReminderDto _$CreatedReminderDtoFromJson(Map<String, dynamic> json) =>
    _CreatedReminderDto(
      title: json['title'] as String? ?? '',
      timeOfDay: json['time_of_day'] as String? ?? '',
    );

Map<String, dynamic> _$CreatedReminderDtoToJson(_CreatedReminderDto instance) =>
    <String, dynamic>{
      'title': instance.title,
      'time_of_day': instance.timeOfDay,
    };
