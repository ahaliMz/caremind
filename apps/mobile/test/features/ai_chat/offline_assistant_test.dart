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

  test('spoken Bengali times and offline dose actions work locally', () async {
    expect(
      OfflineAiAssistant.parseSpokenTime('রাত সাড়ে নয়টায়'),
      (hour: 21, minute: 30),
    );

    final store = OfflineStore();
    await store.write(CacheKey.todayMedicines, [
      {
        'id': 88,
        'medicine_name': 'Napa',
        'status': 'Pending',
        'time_of_day': '09:00',
      },
    ]);
    final assistant = OfflineAiAssistant(store);
    final res = await assistant.handleQuery('ওষুধ খেয়েছি', isBn: true);
    expect(res['action_taken'], 'medicine_taken');

    final queuedDoses = await store.queued(QueueKey.dose);
    expect(queuedDoses.single['log_id'], 88);
    expect(queuedDoses.single['status'], 'Taken');

    final nav = await assistant.handleQuery('শ্বাসের ব্যায়াম খোলো', isBn: true);
    expect(nav['action_taken'], 'navigate');
    expect(nav['navigate_to'], 'calm');
  });

  test('offline-added medicine updates cached today list & photo memory queues image', () async {
    final store = OfflineStore();
    final assistant = OfflineAiAssistant(store);

    final added = await assistant.handleQuery('রাত ৮টায় বিসোরলল 5mg সেট করো', isBn: true);
    expect(added['action_taken'], 'medicine_added');
    final cached = await store.read(CacheKey.todayMedicines);
    expect(cached.any((m) => '${m['medicine_name']}'.contains('বিসোরলল')), isTrue);

    final photoRes = await assistant.handleQuery(
      'বাগানের ছবি',
      isBn: true,
      imageBase64: 'iVBORw0KGgoAAAANSUhEUg==',
    );
    expect(photoRes['action_taken'], 'memory_saved');
    final queuedMem = await store.queued(QueueKey.memory);
    expect(queuedMem.last['image_data'], 'iVBORw0KGgoAAAANSUhEUg==');
    expect(queuedMem.last['raw_text'], 'বাগানের ছবি');

    await assistant.handleQuery('বিকাল ৫টায় পানি খাওয়ার রিমাইন্ডার দাও', isBn: true);
    final rems = await assistant.handleQuery('আজ কী কী রিমাইন্ডার আছে?', isBn: true);
    expect('${rems['answer']}', contains('রিমাইন্ডার'));

    await assistant.handleQuery('চাবি টেবিলে রাখা আছে মনে রাখো', isBn: true);
    final syn = await assistant.handleQuery('তালা খোলার জিনিস কোথায়?', isBn: true);
    expect('${syn['answer']}', contains('চাবি টেবিলে'));

    final math = await assistant.handleQuery('২৫ যোগ ১৫ কত?', isBn: true);
    expect('${math['answer']}', contains('40'));

    final navSpace = await assistant.handleQuery('কেয়ার স্পেস বদলাও', isBn: true);
    expect(navSpace['navigate_to'], 'switch_space');
  });
}
