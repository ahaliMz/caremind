import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/assistant_destination.dart';
import '../domain/chat_message.dart';

part 'ask_response_dto.freezed.dart';
part 'ask_response_dto.g.dart';

/// `POST /ask` response.
@freezed
abstract class AskResponseDto with _$AskResponseDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory AskResponseDto({
    @Default('') String answer,
    String? intent,
    String? actionTaken,
    String? navigateTo,
    String? matchedImageData,
    int? matchedMemoryId,
    int? questionId,
    @Default(<ContactDto>[]) List<ContactDto> contacts,
    CreatedMedicineDto? createdMedicine,
    CreatedReminderDto? createdReminder,
    @Default(<String>[]) List<String> suggestedReplies,

    /// 'calm' when the answer should offer the calm space (fear, "where am I").
    String? suggestedAction,
  }) = _AskResponseDto;

  factory AskResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AskResponseDtoFromJson(json);

  const AskResponseDto._();

  ChatMessage toMessage({required String id}) {
    final photo = matchedImageData?.trim();
    return ChatMessage(
      id: id,
      author: ChatAuthor.assistant,
      text: answer.trim(),
      serverId: questionId,
      actionTaken: actionTaken,
      destination: actionTaken == 'navigate'
          ? AssistantDestination.fromServer(navigateTo)
          : null,
      photoBase64: photo == null || photo.isEmpty ? null : photo,
      photoMemoryId: photo == null || photo.isEmpty ? null : matchedMemoryId,
      contacts: [
        for (final c in contacts)
          if (c.phone.trim().isNotEmpty)
            CareContact(
              name: c.name.trim().isEmpty ? c.phone : c.name,
              phone: c.phone,
            ),
      ],
      savedMedicine: createdMedicine == null
          ? null
          : SavedMedicine(
              name: createdMedicine!.name,
              dosage: createdMedicine!.dosage,
            ),
      savedReminder: createdReminder == null
          ? null
          : SavedReminder(
              title: createdReminder!.title,
              timeOfDay: createdReminder!.timeOfDay,
            ),
      suggestedReplies: [
        for (final r in suggestedReplies)
          if (r.trim().isNotEmpty) r.trim(),
      ],
      offerCalm: suggestedAction == 'calm',
    );
  }
}

@freezed
abstract class ContactDto with _$ContactDto {
  const factory ContactDto({
    @Default('') String name,
    @Default('') String phone,
  }) = _ContactDto;

  factory ContactDto.fromJson(Map<String, dynamic> json) =>
      _$ContactDtoFromJson(json);
}

@freezed
abstract class CreatedMedicineDto with _$CreatedMedicineDto {
  const factory CreatedMedicineDto({
    @Default('') String name,
    @Default('') String dosage,
  }) = _CreatedMedicineDto;

  factory CreatedMedicineDto.fromJson(Map<String, dynamic> json) =>
      _$CreatedMedicineDtoFromJson(json);
}

@freezed
abstract class CreatedReminderDto with _$CreatedReminderDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory CreatedReminderDto({
    @Default('') String title,
    @Default('') String timeOfDay,
  }) = _CreatedReminderDto;

  factory CreatedReminderDto.fromJson(Map<String, dynamic> json) =>
      _$CreatedReminderDtoFromJson(json);
}
