import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../logger/app_logger.dart';

final offlineStoreProvider = Provider<OfflineStore>((ref) => OfflineStore());

/// Lists kept on the phone for offline use (Decision Record: offline-first for
/// today's medicines, reminders, memories and care contacts). The key names are
/// the ones the app has always used, so cached data survives an update.
enum CacheKey {
  todayMedicines('offline_cached_today_medicines'),
  memories('offline_cached_memories'),
  reminders('offline_cached_health_reminders'),
  elderlyProfiles('offline_cached_elderly_profiles'),
  careContacts('offline_cached_care_contacts'),
  aiChatHistory('offline_cached_ai_chat_history');

  const CacheKey(this.storageKey);
  final String storageKey;
}

/// Changes made offline, sent in this order once the server can be reached.
enum QueueKey {
  /// First: the family is told about a missed dose until this arrives.
  dose('offline_pending_dose_records_queue'),
  memory('offline_pending_memories_queue'),
  medicine('offline_pending_medicines_queue'),
  reminder('offline_pending_reminders_queue');

  const QueueKey(this.storageKey);
  final String storageKey;
}

/// What happened to one queued change when it was sent.
enum SendOutcome {
  /// The server accepted it.
  delivered,

  /// The server refused it for good (a 4xx); it is dropped so it cannot block
  /// the queue forever.
  rejected,

  /// Offline or server trouble: stop and try again later.
  retryLater,
}

/// User-scoped offline data in secure storage. Cleared on sign-out.
class OfflineStore {
  OfflineStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  /// Every queue change runs through one lock, so an item queued while a sync
  /// runs is never overwritten.
  Future<void> _lock = Future.value();
  bool _syncing = false;

  static const queueIdField = '_qid';
  static const _internalFields = {queueIdField, 'queued_at', 'created_at'};

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final previous = _lock;
    final done = Completer<void>();
    _lock = done.future;
    return previous.then((_) => action()).whenComplete(done.complete);
  }

  Future<List<Map<String, dynamic>>> _readRaw(String key) async {
    try {
      final raw = await _storage.read(key: key);
      if (raw == null) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return [
        for (final item in decoded)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } on FormatException catch (error) {
      AppLogger.warn('Offline data "$key" could not be read', error);
      return [];
    }
  }

  Future<void> _writeRaw(String key, List<Map<String, dynamic>> items) =>
      items.isEmpty
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: jsonEncode(items));

  /// The last saved copy of a list, or an empty list.
  Future<List<Map<String, dynamic>>> read(CacheKey key) =>
      _readRaw(key.storageKey);

  Future<void> write(CacheKey key, List<Map<String, dynamic>> items) =>
      _storage.write(key: key.storageKey, value: jsonEncode(items));

  /// Changes waiting in [key], oldest first.
  Future<List<Map<String, dynamic>>> queued(QueueKey key) =>
      _synchronized(() => _readRaw(key.storageKey));

  Future<bool> get hasQueued async {
    for (final key in QueueKey.values) {
      if ((await queued(key)).isNotEmpty) return true;
    }
    return false;
  }

  Future<void> enqueue(QueueKey key, Map<String, dynamic> change) =>
      _synchronized(() async {
        final items = await _readRaw(key.storageKey);
        items.add({
          ...change,
          queueIdField:
              '${DateTime.now().microsecondsSinceEpoch}-'
              '${Random().nextInt(1 << 32)}',
          'queued_at': DateTime.now().toIso8601String(),
        });
        await _writeRaw(key.storageKey, items);
      });

  /// Sends every queued change in order. An item leaves the queue as soon as
  /// the server accepted or refused it for good; the first "try later" stops
  /// the sync without re-sending what was already delivered.
  /// Returns how many changes were delivered.
  Future<int> flush(
    Future<SendOutcome> Function(QueueKey queue, Map<String, dynamic> change)
    send,
  ) async {
    if (_syncing) return 0;
    _syncing = true;
    var delivered = 0;
    try {
      for (final queue in QueueKey.values) {
        for (final item in await queued(queue)) {
          final change = Map<String, dynamic>.of(item)
            ..removeWhere((key, _) => _internalFields.contains(key));
          final outcome = await send(queue, change);
          if (outcome == SendOutcome.retryLater) return delivered;
          await _remove(queue, item);
          if (outcome == SendOutcome.delivered) delivered++;
        }
      }
      return delivered;
    } finally {
      _syncing = false;
    }
  }

  Future<void> _remove(QueueKey queue, Map<String, dynamic> item) =>
      _synchronized(() async {
        final items = await _readRaw(queue.storageKey);
        final id = item[queueIdField];
        // Items queued by an old app version have no id: match by content.
        final index = id == null
            ? items.indexWhere((e) => jsonEncode(e) == jsonEncode(item))
            : items.indexWhere((e) => e[queueIdField] == id);
        if (index >= 0) items.removeAt(index);
        await _writeRaw(queue.storageKey, items);
      });

  /// Sign-out: nothing of this person stays on the phone.
  Future<void> clearAll() async {
    for (final key in CacheKey.values) {
      await _storage.delete(key: key.storageKey);
    }
    await _synchronized(() async {
      for (final key in QueueKey.values) {
        await _storage.delete(key: key.storageKey);
      }
    });
  }
}
