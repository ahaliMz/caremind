import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/chat_message.dart';

part 'history_item_dto.freezed.dart';
part 'history_item_dto.g.dart';

/// One logged turn from `GET /ask/history`.
@freezed
abstract class HistoryItemDto with _$HistoryItemDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HistoryItemDto({
    required int id,
    @Default('') String questionText,
    @Default('') String answerText,
  }) = _HistoryItemDto;

  factory HistoryItemDto.fromJson(Map<String, dynamic> json) =>
      _$HistoryItemDtoFromJson(json);

  const HistoryItemDto._();

  /// The turn as a question bubble and an answer bubble.
  List<ChatMessage> toMessages() => [
    if (questionText.trim().isNotEmpty)
      ChatMessage(
        id: 'h${id}u',
        author: ChatAuthor.user,
        text: questionText.trim(),
        serverId: id,
      ),
    if (answerText.trim().isNotEmpty)
      ChatMessage(
        id: 'h${id}a',
        author: ChatAuthor.assistant,
        text: answerText.trim(),
        serverId: id,
      ),
  ];
}
