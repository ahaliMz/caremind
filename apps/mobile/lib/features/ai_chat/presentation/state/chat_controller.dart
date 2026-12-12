import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../data/chat_repository_impl.dart';
import '../../domain/chat_message.dart';
import '../../domain/chat_repository.dart';
import 'chat_state.dart';

/// Supplies the phone's UTC offset; replaced in tests.
final tzOffsetProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().timeZoneOffset.inMinutes,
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

  /// Sends [text]. Returns false when nothing was sent (empty, or already sending).
  Future<bool> send(String text, {required String languageCode}) async {
    final clean = text.trim();
    if (clean.isEmpty || state.isSending) return false;
    final userMessage = ChatMessage(
      id: 'l${++_localIds}',
      author: ChatAuthor.user,
      text: clean,
      status: MessageStatus.sending,
    );
    _emit(
      state.copyWith(
        messages: [...state.messages, userMessage],
        isSending: true,
      ),
    );
    await _deliver(userMessage, languageCode);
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
    await _deliver(retry, languageCode);
  }

  Future<void> _deliver(ChatMessage userMessage, String languageCode) async {
    try {
      final reply = await _repository.send(
        ChatRequest(
          text: userMessage.text,
          languageCode: languageCode,
          tzOffsetMinutes: ref.read(tzOffsetProvider)(),
          elderlyId: arg.elderlyId,
          scheduleOnDevice: arg.owner == ChatOwner.elderly,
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

  /// Deletes the conversation on the server, then on screen. Throws a [Failure].
  Future<void> clearConversation() async {
    await _repository.clearHistory();
    _emit(const ChatState(history: HistoryStatus.ready, connected: true));
  }
}
