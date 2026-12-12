import 'dart:async';

import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/voice/speech_input.dart';
import 'package:caremind/core/voice/speech_output.dart';
import 'package:caremind/features/ai_chat/domain/chat_message.dart';
import 'package:caremind/features/ai_chat/domain/chat_repository.dart';

/// In-memory chat backend with controllable answers and failures.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({List<ChatMessage>? stored, this.hasMore = false})
    : stored = stored ?? [];

  /// Messages the server has.
  List<ChatMessage> stored;
  bool hasMore;
  Failure? historyFailure;
  Failure? earlierFailure;
  Failure? sendFailure;
  bool answerOffline = false;
  String? photo = 'iVBORw0KGgo=';

  /// When set, `send` waits for it (to test "sending" states).
  Completer<void>? sendGate;

  final List<ChatRequest> sent = [];
  final List<({int? beforeId, String query})> historyCalls = [];
  int clearCalls = 0;
  int _ids = 100;

  @override
  Future<ChatMessage> send(ChatRequest request) async {
    sent.add(request);
    await sendGate?.future;
    final failure = sendFailure;
    if (failure != null) throw failure;
    final id = ++_ids;
    return ChatMessage(
      id: 'reply$id',
      author: ChatAuthor.assistant,
      text: 'Answer to ${request.text}',
      serverId: answerOffline ? null : id,
      answeredOffline: answerOffline,
    );
  }

  @override
  Future<HistoryPage> history({
    int? beforeId,
    String query = '',
    int limit = 20,
  }) async {
    historyCalls.add((beforeId: beforeId, query: query));
    if (beforeId == null && query.isEmpty && historyFailure != null) {
      throw historyFailure!;
    }
    if (beforeId != null && earlierFailure != null) throw earlierFailure!;
    if (query.isNotEmpty) {
      return HistoryPage(
        messages: stored.where((m) => m.text.contains(query)).toList(),
        hasMore: false,
      );
    }
    if (beforeId != null) {
      final older = stored.where((m) => (m.serverId ?? 0) < beforeId).toList();
      return HistoryPage(messages: older, hasMore: false);
    }
    return HistoryPage(messages: stored, hasMore: hasMore);
  }

  @override
  Future<void> clearHistory() async {
    clearCalls++;
    stored = [];
  }

  @override
  Future<String?> memoryPhoto(int memoryId) async {
    if (memoryId == 404) throw const NotFoundFailure();
    return photo;
  }
}

/// History turn helper: a question and its answer with server id [id].
List<ChatMessage> turn(int id, String question, String answer) => [
  ChatMessage(
    id: 'h${id}u',
    author: ChatAuthor.user,
    text: question,
    serverId: id,
  ),
  ChatMessage(
    id: 'h${id}a',
    author: ChatAuthor.assistant,
    text: answer,
    serverId: id,
  ),
];

/// Microphone that never touches a plugin: the test says what was heard.
class FakeSpeechInput implements SpeechInput {
  SpeechStartResult nextResult = SpeechStartResult.started;
  void Function(String words, bool isFinal)? _onResult;
  void Function()? _onDone;
  int starts = 0;

  @override
  Future<SpeechStartResult> start({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onLevel,
    required void Function() onDone,
  }) async {
    starts++;
    _onResult = onResult;
    _onDone = onDone;
    return nextResult;
  }

  void hear(String words) => _onResult?.call(words, true);

  void finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<void> stop() async => finish();

  @override
  Future<void> cancel() async => _onDone = null;
}

/// Speaker that records what it was asked to say.
class FakeSpeechOutput implements SpeechOutput {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text, {required String languageTag}) async =>
      spoken.add(text);

  @override
  Future<void> stop() async {}
}
