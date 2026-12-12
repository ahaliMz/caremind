import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../domain/chat_message.dart';

part 'chat_state.freezed.dart';

/// Which conversation: the elderly person's own, or a caregiver's chat about
/// the person selected on the dashboard.
@freezed
abstract class ChatScope with _$ChatScope {
  const factory ChatScope({required ChatOwner owner, int? elderlyId}) =
      _ChatScope;
}

enum HistoryStatus { loading, ready, failed }

@freezed
abstract class ChatState with _$ChatState {
  const factory ChatState({
    @Default(<ChatMessage>[]) List<ChatMessage> messages,
    @Default(HistoryStatus.loading) HistoryStatus history,
    @Default(false) bool hasMoreHistory,
    @Default(false) bool isLoadingEarlier,
    Failure? earlierError,
    @Default(false) bool isSending,

    /// The server answered recently (the status dot in the app bar).
    @Default(false) bool connected,
  }) = _ChatState;

  const ChatState._();

  /// Oldest server id loaded so far; earlier pages are fetched before it.
  int? get oldestServerId {
    int? oldest;
    for (final m in messages) {
      final id = m.serverId;
      if (id != null && (oldest == null || id < oldest)) oldest = id;
    }
    return oldest;
  }

  ChatMessage? messageById(String id) {
    for (final m in messages) {
      if (m.id == id) return m;
    }
    return null;
  }
}
