import 'package:freezed_annotation/freezed_annotation.dart';

import 'assistant_destination.dart';

part 'chat_message.freezed.dart';

enum ChatAuthor { user, assistant }

enum MessageStatus { sending, sent, failed }

/// A family member or doctor the assistant offers to call.
@freezed
abstract class CareContact with _$CareContact {
  const factory CareContact({required String name, required String phone}) =
      _CareContact;
}

/// A medicine the assistant just saved.
@freezed
abstract class SavedMedicine with _$SavedMedicine {
  const factory SavedMedicine({required String name, required String dosage}) =
      _SavedMedicine;
}

/// A reminder the assistant just saved.
@freezed
abstract class SavedReminder with _$SavedReminder {
  const factory SavedReminder({
    required String title,
    required String timeOfDay,
  }) = _SavedReminder;
}

/// One message in the conversation.
@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    /// Stable id: `h<serverId>u` / `h<serverId>a` for history, `l<n>` for this session.
    required String id,
    required ChatAuthor author,
    required String text,
    @Default(MessageStatus.sent) MessageStatus status,

    /// The id of the server's question/answer row (history paging uses it).
    int? serverId,

    /// Answered on the phone because the server could not be reached.
    @Default(false) bool answeredOffline,
    String? actionTaken,
    AssistantDestination? destination,
    int? photoMemoryId,

    /// Photo from a matched memory, kept only for this session.
    String? photoBase64,
    @Default(<CareContact>[]) List<CareContact> contacts,
    SavedMedicine? savedMedicine,
    SavedReminder? savedReminder,
    @Default(<String>[]) List<String> suggestedReplies,

    /// The answer offers the calm space (breathing, orientation).
    @Default(false) bool offerCalm,
  }) = _ChatMessage;

  const ChatMessage._();

  bool get isUser => author == ChatAuthor.user;

  bool get savedMemory => actionTaken == 'memory_saved';
}
