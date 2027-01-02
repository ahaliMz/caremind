import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/utils/clock.dart';
import '../../data/chat_repository_impl.dart';
import '../../domain/chat_message.dart';
import '../../domain/chat_repository.dart';
import 'chat_state.dart';

/// Callback overridden in bootstrap so the chat controller stays decoupled
/// from other features while still refreshing open lists on AI mutations.
final onAssistantMutationProvider = Provider<void Function(String? action)>(
  (ref) => (_) {},
);

final chatControllerProvider = NotifierProvider.autoDispose
    .family<ChatController, ChatState, ChatScope>(ChatController.new);

/// The conversation: history paging, sending, retrying and clearing.
class ChatController extends AutoDisposeFamilyNotifier<ChatState, ChatScope> {
  static const pageSize = 20;

  late ChatRepository _repository;
  int _localIds = 0;
  bool _disposed = false;

  @override
  ChatState build(ChatScope arg) {
    _repository = ref.watch(chatRepositoryProvider);
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(_loadLatest);
    return const ChatState();
  }

  void _emit(ChatState next) {
    if (!_disposed) state = next;
  }

  Future<void> _loadLatest() async {
    try {
      final page = await _repository.history(limit: pageSize);
      if (_disposed) return;
      // Messages sent while the history was loading stay after it.
      final loadedIds = page.messages.map((m) => m.id).toSet();
      _emit(
        state.copyWith(
          messages: [
            ...page.messages,
            ...state.messages.where((m) => !loadedIds.contains(m.id)),
          ],
          history: HistoryStatus.ready,
          hasMoreHistory: page.hasMore,
          connected: true,
        ),
      );
    } on Failure {
      _emit(state.copyWith(history: HistoryStatus.failed));
    }
  }

  /// Retries the first history load after it failed.
  Future<void> retryHistory() async {
    if (state.history == HistoryStatus.loading) return;
    _emit(state.copyWith(history: HistoryStatus.loading));
    if (state.oldestServerId == null) return _loadLatest();
    // Messages of this session are on screen: fetch only what came before them.
    _emit(state.copyWith(history: HistoryStatus.ready, hasMoreHistory: true));
    await loadEarlier();
  }

  /// Loads the page before the oldest message (scrolling up). One request at a time.
  Future<void> loadEarlier() async {
    if (!state.hasMoreHistory || state.isLoadingEarlier) return;
    _emit(state.copyWith(isLoadingEarlier: true, earlierError: null));
    try {
      final page = await _repository.history(
        beforeId: state.oldestServerId,
        limit: pageSize,
      );
      if (_disposed) return;
      final known = state.messages.map((m) => m.id).toSet();
      _emit(
        state.copyWith(
          messages: [
            ...page.messages.where((m) => !known.contains(m.id)),
            ...state.messages,
          ],
          hasMoreHistory: page.hasMore,
          isLoadingEarlier: false,
        ),
      );
    } on Failure catch (failure) {
      _emit(state.copyWith(isLoadingEarlier: false, earlierError: failure));
    }
  }

  /// Sends [text] and/or [imageBase64]. Returns false when nothing was sent.
  Future<bool> send(
    String text, {
    required String languageCode,
    String? imageBase64,
  }) async {
    final clean = text.trim();
    final hasPhoto = imageBase64 != null && imageBase64.isNotEmpty;
    if ((clean.isEmpty && !hasPhoto) || state.isSending) return false;
    final userMessage = ChatMessage(
      id: 'l${++_localIds}',
      author: ChatAuthor.user,
      text: clean.isNotEmpty
          ? clean
          : (languageCode == 'bn' ? 'ছবিসহ স্মৃতি' : 'Photo memory'),
      photoBase64: hasPhoto ? imageBase64 : null,
      status: MessageStatus.sending,
    );
    _emit(
      state.copyWith(
        messages: [...state.messages, userMessage],
        isSending: true,
      ),
    );
    await _deliver(
      userMessage,
      languageCode,
      requestText: clean,
      imageBase64: hasPhoto ? imageBase64 : null,
    );
    return true;
  }

  /// Sends a failed message again, in its place.
  Future<void> retrySend(
    String messageId, {
    required String languageCode,
  }) async {
    final failed = state.messageById(messageId);
    if (failed == null ||
        failed.status != MessageStatus.failed ||
        state.isSending) {
      return;
    }
    final retry = failed.copyWith(status: MessageStatus.sending);
    _emit(
      state.copyWith(
        messages: [
          for (final m in state.messages) m.id == messageId ? retry : m,
        ],
        isSending: true,
      ),
    );
    final hasPhoto =
        failed.photoBase64 != null && failed.photoBase64!.isNotEmpty;
    final defaultCaption =
        failed.text == 'ছবিসহ স্মৃতি' || failed.text == 'Photo memory';
    await _deliver(
      retry,
      languageCode,
      requestText: hasPhoto && defaultCaption ? '' : failed.text,
      imageBase64: hasPhoto ? failed.photoBase64 : null,
    );
  }

  Future<void> _deliver(
    ChatMessage userMessage,
    String languageCode, {
    String? requestText,
    String? imageBase64,
  }) async {
    try {
      final reply = await _repository.send(
        ChatRequest(
          text: requestText ?? userMessage.text,
          languageCode: languageCode,
          tzOffsetMinutes: ref.read(tzOffsetProvider)(),
          elderlyId: arg.elderlyId,
          scheduleOnDevice: arg.owner == ChatOwner.elderly,
          imageBase64: imageBase64,
        ),
      );
      if (_disposed) return;
      final sent = userMessage.copyWith(
        status: MessageStatus.sent,
        serverId: reply.serverId,
      );
      _emit(
        state.copyWith(
          messages: [
            for (final m in state.messages) m.id == userMessage.id ? sent : m,
            reply.copyWith(id: 'l${++_localIds}'),
          ],
          isSending: false,
          connected: !reply.answeredOffline,
        ),
      );
      if (!reply.answeredOffline && reply.actionTaken != null) {
        ref.read(onAssistantMutationProvider)(reply.actionTaken);
      }
    } on Failure {
      if (_disposed) return;
      _emit(
        state.copyWith(
          messages: [
            for (final m in state.messages)
              m.id == userMessage.id
                  ? m.copyWith(status: MessageStatus.failed)
                  : m,
          ],
          isSending: false,
        ),
      );
    }
  }

  /// Shows a proactive assistant check-in message locally without a network call.
  void showProactivePrompt({
    required String text,
    List<String> replies = const [],
  }) {
    _emit(
      state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            id: 'l${++_localIds}',
            author: ChatAuthor.assistant,
            text: text,
            actionTaken: 'chat',
            suggestedReplies: replies,
          ),
        ],
        history: HistoryStatus.ready,
      ),
    );
  }

  /// Deletes the conversation on the server, then on screen. Throws a [Failure].
  Future<void> clearConversation() async {
    await _repository.clearHistory();
    _emit(const ChatState(history: HistoryStatus.ready, connected: true));
  }
}
