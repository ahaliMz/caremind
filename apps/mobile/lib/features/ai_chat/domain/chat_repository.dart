import 'chat_message.dart';

/// What the person said, and for whom the assistant should act.
class ChatRequest {
  const ChatRequest({
    required this.text,
    required this.languageCode,
    required this.tzOffsetMinutes,
    required this.scheduleOnDevice,
    this.elderlyId,
    this.imageBase64,
  });

  final String text;

  /// `bn` or `en`.
  final String languageCode;
  final int tzOffsetMinutes;

  /// The elderly person a caregiver's chat is about (questions only; the server
  /// asks "কার জন্য?" before changing anything when there are several).
  final int? elderlyId;

  /// Alarms for saved medicines and reminders ring on this phone (the elderly
  /// person's own phone), not on a caregiver's.
  final bool scheduleOnDevice;

  /// Optional base64-encoded photo attached in chat (saved as a photo memory).
  final String? imageBase64;
}

/// One page of earlier conversation, oldest first.
class HistoryPage {
  const HistoryPage({required this.messages, required this.hasMore});

  final List<ChatMessage> messages;
  final bool hasMore;
}

/// Conversation with the assistant. Every method throws a `Failure` on error.
abstract interface class ChatRepository {
  /// Sends [request] and returns the assistant's answer. When the server cannot
  /// be reached, the answer comes from the on-phone assistant
  /// (`answeredOffline: true`).
  Future<ChatMessage> send(ChatRequest request);

  /// Earlier turns, newest page first: pass the oldest loaded server id as
  /// [beforeId] to get the page before it. [query] searches the text.
  Future<HistoryPage> history({
    int? beforeId,
    String query = '',
    int limit = 20,
  });

  Future<void> clearHistory();

  /// The photo (base64) of a saved memory, or null when it has none.
  Future<String?> memoryPhoto(int memoryId);
}
