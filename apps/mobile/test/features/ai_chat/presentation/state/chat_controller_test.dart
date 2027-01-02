import 'dart:async';

import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/features/ai_chat/data/chat_repository_impl.dart';
import 'package:caremind/features/ai_chat/domain/chat_message.dart';
import 'package:caremind/features/ai_chat/presentation/state/chat_controller.dart';
import 'package:caremind/features/ai_chat/presentation/state/chat_state.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/chat_fakes.dart';

void main() {
  const elderly = ChatScope(owner: ChatOwner.elderly);
  const caregiver = ChatScope(owner: ChatOwner.caregiver, elderlyId: 5);

  late FakeChatRepository repo;
  late ProviderContainer container;

  ProviderContainer makeContainer() {
    final c = ProviderContainer(
      overrides: [
        chatRepositoryProvider.overrideWithValue(repo),
        tzOffsetProvider.overrideWithValue(() => 360),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Keeps the auto-dispose controller alive and lets the first history load finish.
  Future<ChatController> open(ChatScope scope) async {
    container.listen(chatControllerProvider(scope), (_, _) {});
    await pumpEventQueue();
    return container.read(chatControllerProvider(scope).notifier);
  }

  ChatState stateOf(ChatScope scope) =>
      container.read(chatControllerProvider(scope));

  setUp(() {
    repo = FakeChatRepository(
      stored: [...turn(10, 'Q10', 'A10'), ...turn(11, 'Q11', 'A11')],
      hasMore: true,
    );
    container = makeContainer();
  });

  test('loads the latest conversation when opened', () async {
    await open(elderly);
    final state = stateOf(elderly);
    expect(state.history, HistoryStatus.ready);
    expect(state.messages.map((m) => m.id), ['h10u', 'h10a', 'h11u', 'h11a']);
    expect(state.hasMoreHistory, isTrue);
    expect(state.connected, isTrue);
  });

  test(
    'a failed first load shows the error state, and retry loads it',
    () async {
      repo.historyFailure = const OfflineFailure();
      final controller = await open(elderly);
      expect(stateOf(elderly).history, HistoryStatus.failed);

      repo.historyFailure = null;
      await controller.retryHistory();
      await pumpEventQueue();
      expect(stateOf(elderly).history, HistoryStatus.ready);
      expect(stateOf(elderly).messages, hasLength(4));
    },
  );

  test(
    'sending adds the question and the answer, with the request details',
    () async {
      final controller = await open(caregiver);
      final sent = await controller.send('  Add Napa  ', languageCode: 'en');

      expect(sent, isTrue);
      final messages = stateOf(caregiver).messages;
      expect(messages[messages.length - 2].text, 'Add Napa');
      expect(messages[messages.length - 2].status, MessageStatus.sent);
      expect(messages.last.text, 'Answer to Add Napa');
      expect(messages.last.id.startsWith('l'), isTrue);

      final request = repo.sent.single;
      expect(request.languageCode, 'en');
      expect(request.elderlyId, 5);
      expect(request.tzOffsetMinutes, 360);
      // Alarms ring on the elderly person's phone, not the caregiver's.
      expect(request.scheduleOnDevice, isFalse);
    },
  );

  test('empty text and a second tap while sending send nothing', () async {
    final controller = await open(elderly);
    repo.sendGate = Completer<void>();

    expect(await controller.send('   ', languageCode: 'bn'), isFalse);
    final first = controller.send('একবার', languageCode: 'bn');
    expect(stateOf(elderly).isSending, isTrue);
    expect(await controller.send('দুবার', languageCode: 'bn'), isFalse);

    repo.sendGate!.complete();
    await first;
    expect(repo.sent.map((r) => r.text), ['একবার']);
    expect(repo.sent.single.scheduleOnDevice, isTrue);
  });

  test(
    'a failed send keeps the message, marked failed, and retry delivers it in place',
    () async {
      final controller = await open(elderly);
      repo.sendFailure = const RateLimitedFailure();
      await controller.send('হ্যালো', languageCode: 'bn');

      final failed = stateOf(elderly).messages.last;
      expect(failed.status, MessageStatus.failed);
      expect(stateOf(elderly).isSending, isFalse);

      repo.sendFailure = null;
      await controller.retrySend(failed.id, languageCode: 'bn');
      final messages = stateOf(elderly).messages;
      expect(messages.where((m) => m.text == 'হ্যালো'), hasLength(1));
      expect(messages[messages.length - 2].status, MessageStatus.sent);
      expect(messages.last.text, 'Answer to হ্যালো');
    },
  );

  test(
    'an answer from the on-phone assistant marks the chat as not connected',
    () async {
      final controller = await open(elderly);
      repo.answerOffline = true;
      await controller.send('কয়টা বাজে?', languageCode: 'bn');
      expect(stateOf(elderly).connected, isFalse);
    },
  );

  test(
    'earlier messages load before the oldest one, without duplicates',
    () async {
      repo.stored = [
        ...turn(5, 'Q5', 'A5'),
        ...turn(10, 'Q10', 'A10'),
        ...turn(11, 'Q11', 'A11'),
      ];
      final controller = await open(elderly);
      await controller.loadEarlier();

      expect(repo.historyCalls.last.beforeId, 5);
      expect(stateOf(elderly).messages.first.id, 'h5u');
      expect(
        stateOf(elderly).messages.map((m) => m.id).toSet(),
        hasLength(stateOf(elderly).messages.length),
      );
      expect(stateOf(elderly).hasMoreHistory, isFalse);
    },
  );

  test(
    'a failed earlier page reports the failure and keeps the messages',
    () async {
      final controller = await open(elderly);
      repo.earlierFailure = const TimeoutFailure();
      await controller.loadEarlier();

      expect(stateOf(elderly).earlierError, isA<TimeoutFailure>());
      expect(stateOf(elderly).isLoadingEarlier, isFalse);
      expect(stateOf(elderly).messages, hasLength(4));
    },
  );

  test(
    'clearing removes the conversation on the server and on screen',
    () async {
      final controller = await open(elderly);
      await controller.clearConversation();
      expect(repo.clearCalls, 1);
      expect(stateOf(elderly).messages, isEmpty);
      expect(stateOf(elderly).hasMoreHistory, isFalse);
    },
  );

  test(
    'sending a photo keeps photoBase64 on user message and retries with it',
    () async {
      final controller = await open(elderly);
      repo.sendFailure = const OfflineFailure();
      await controller.send('', languageCode: 'bn', imageBase64: 'iVBORw0KGgo=');

      final failedUser = stateOf(elderly).messages.last;
      expect(failedUser.photoBase64, 'iVBORw0KGgo=');
      expect(failedUser.status, MessageStatus.failed);
      expect(repo.sent.last.imageBase64, 'iVBORw0KGgo=');

      repo.sendFailure = null;
      await controller.retrySend(failedUser.id, languageCode: 'bn');
      expect(repo.sent.last.imageBase64, 'iVBORw0KGgo=');
      expect(repo.sent.last.text, isEmpty);
    },
  );
}
