import 'package:caremind/core/storage/offline_store.dart';
import 'package:caremind/features/ai_chat/data/offline_assistant.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('action keys map to Bangla and English labels', () {
    expect(
      OfflineAiAssistant.actionLabel('memory_saved', isBn: true),
      'স্মৃতি সেভ হয়েছে',
    );
    expect(
      OfflineAiAssistant.actionLabel('memory_saved', isBn: false),
      'Memory Saved',
    );
    expect(
      OfflineAiAssistant.actionLabel('medicine_added', isBn: true),
      'নতুন ওষুধ সেভ হয়েছে',
    );
    expect(
      OfflineAiAssistant.actionLabel('reminder_created', isBn: false),
      'Reminder Scheduled',
    );
    expect(
      OfflineAiAssistant.actionLabel('sos_triggered', isBn: false),
      'SOS Alert Sent',
    );
  });

  test('greetings are answered offline in Bangla and English', () async {
    final assistant = OfflineAiAssistant(OfflineStore());

    final bn = await assistant.handleQuery('কেমন আছো?', isBn: true);
    expect(bn['offline'], isTrue);
    expect(bn['action_taken'], 'chat');
    expect((bn['answer'] as String).isNotEmpty, isTrue);

    final en = await assistant.handleQuery('How are you?', isBn: false);
    expect(en['offline'], isTrue);
    expect(en['action_taken'], 'chat');
    expect((en['answer'] as String).contains('great'), isTrue);

    final doing = await assistant.handleQuery('তুমি কি করছো?', isBn: true);
    expect(doing['action_taken'], 'chat');
    expect((doing['answer'] as String).contains('সাথেই আছি'), isTrue);
  });

  test('a memory told offline is queued for the next sync', () async {
    final store = OfflineStore();
    final assistant = OfflineAiAssistant(store);
    await assistant.handleQuery('মনে রাখো চশমা আলমারিতে রেখেছি', isBn: true);
    final queued = await store.queued(QueueKey.memory);
    expect(queued, isNotEmpty);
    expect(queued.single['raw_text'], contains('চশমা'));
  });
}
