import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/utils/photo_picker.dart';
import 'package:caremind/core/voice/speech_input.dart';
import 'package:caremind/features/memories/domain/memory.dart';

/// A 1x1 PNG.
const tinyPhoto =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

const glasses = Memory(
  id: 31,
  text: 'চশমা টেবিলের ড্রয়ারে',
  category: MemoryCategory.objectLocation,
);

const eid = Memory(
  id: 30,
  text: 'ঈদে সবাই মিলে গ্রামের বাড়িতে গিয়েছিলাম',
  category: MemoryCategory.family,
  photo: tinyPhoto,
  elderlyId: 5,
  elderlyName: 'Rahim Uddin',
  byCaregiver: true,
);

class FakeMemoriesRepository implements MemoriesRepository {
  FakeMemoriesRepository({
    List<Memory>? first,
    this.hasMore = false,
    this.fromCache = false,
  }) : first = first ?? [glasses, eid];

  List<Memory> first;
  bool hasMore;
  bool fromCache;
  List<Memory> next = const [Memory(id: 12, text: 'Older memory')];
  Failure? failure;
  Failure? nextFailure;
  AddMemoryResult addResult = const MemorySaved();
  final calls = <String>[];
  MemoryDraft? lastDraft;

  @override
  Future<MemoryPage> page({int? beforeId}) async {
    calls.add('page:$beforeId');
    if (beforeId != null) {
      if (nextFailure case final f?) throw f;
      return MemoryPage(items: next, hasMore: false);
    }
    return MemoryPage(
      items: List.of(first),
      hasMore: hasMore,
      fromCache: fromCache,
    );
  }

  @override
  Future<AddMemoryResult> add(
    MemoryDraft draft, {
    bool queueOffline = false,
  }) async {
    calls.add('add');
    lastDraft = draft;
    if (failure case final f?) throw f;
    return addResult;
  }

  @override
  Future<void> update(
    int id, {
    required String text,
    MemoryCategory? category,
  }) async {
    calls.add('update:$id:$text:${category?.wire}');
    if (failure case final f?) throw f;
  }

  @override
  Future<void> delete(int id) async {
    calls.add('delete:$id');
    if (failure case final f?) throw f;
    first = first.where((m) => m.id != id).toList();
  }
}

class FakePhotoPicker implements PhotoPicker {
  @override
  Future<String?> pick(PhotoSource source) async => tinyPhoto;
}

class FakeDictation implements SpeechInput {
  @override
  Future<SpeechStartResult> start({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onLevel,
    required void Function() onDone,
  }) async {
    onResult('আমার চাবি দরজার পাশে', true);
    return SpeechStartResult.started;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}
