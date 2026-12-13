import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory.freezed.dart';

/// What a memory is about. The AI sets it when the person leaves it on Auto.
enum MemoryCategory {
  medicine('Medicine'),
  objectLocation('Object Location'),
  documentLocation('Document Location'),
  appointment('Appointment'),
  person('Person'),
  instruction('Instruction'),
  health('Health'),
  family('Family'),
  personalEvent('Personal Event'),
  other('Other');

  const MemoryCategory(this.wire);
  final String wire;

  static MemoryCategory? fromWire(Object? value) =>
      MemoryCategory.values.where((c) => c.wire == value).firstOrNull;

  /// The `?category=` value of the memory bank's filter.
  String get segment => name;

  static MemoryCategory? fromSegment(String? value) =>
      MemoryCategory.values.where((c) => c.segment == value).firstOrNull;
}

/// A saved memory: words, optionally a photo, for one person or the family.
@freezed
abstract class Memory with _$Memory {
  const factory Memory({
    /// Null for a memory recorded offline that has not synced yet.
    int? id,
    required String text,
    MemoryCategory? category,

    /// The photo (base64), when the list was loaded with photos.
    String? photo,
    int? elderlyId,
    @Default('') String elderlyName,
    @Default(false) bool byCaregiver,
  }) = _Memory;

  const Memory._();

  bool get waitingToSync => id == null;
}

/// One page of memories, newest first.
@freezed
abstract class MemoryPage with _$MemoryPage {
  const factory MemoryPage({
    required List<Memory> items,
    required bool hasMore,
    @Default(false) bool fromCache,
  }) = _MemoryPage;
}

/// What the memory form holds when saved.
@freezed
abstract class MemoryDraft with _$MemoryDraft {
  const factory MemoryDraft({
    /// For one person; null for the whole family (caregiver) or oneself.
    int? elderlyId,
    @Default('') String text,

    /// Null: let the AI decide.
    MemoryCategory? category,
    String? photo,
  }) = _MemoryDraft;

  const MemoryDraft._();

  bool get isEmpty => text.trim().isEmpty && photo == null;
}

sealed class AddMemoryResult {
  const AddMemoryResult();
}

final class MemorySaved extends AddMemoryResult {
  const MemorySaved();
}

/// Offline: queued (words only), and sent once the phone is online.
final class MemoryQueued extends AddMemoryResult {
  const MemoryQueued();
}

/// Memories. Every method throws a `Failure` on error.
abstract interface class MemoriesRepository {
  static const pageSize = 20;

  /// A page of memories older than [beforeId] (the first page when null).
  /// The first page is offline-first (saved copy without photos).
  Future<MemoryPage> page({int? beforeId});

  /// Saves a memory; offline, words-only memories are queued when allowed.
  Future<AddMemoryResult> add(MemoryDraft draft, {bool queueOffline});

  Future<void> update(int id, {required String text, MemoryCategory? category});

  Future<void> delete(int id);
}
