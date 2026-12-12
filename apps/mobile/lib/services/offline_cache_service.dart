import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class OfflineCacheService {
  static const _storage = FlutterSecureStorage();

  static const _keyTodayMedicines = 'offline_cached_today_medicines';
  static const _keyMemories = 'offline_cached_memories';
  static const _keyReminders = 'offline_cached_health_reminders';
  static const _keyElderlyProfiles = 'offline_cached_elderly_profiles';
  static const _keyCareContacts = 'offline_cached_care_contacts';
  static const _keyPendingMemories = 'offline_pending_memories_queue';
  static const _keyPendingMedicines = 'offline_pending_medicines_queue';
  static const _keyPendingReminders = 'offline_pending_reminders_queue';

  // --- Today's Medicines ---
  static Future<void> cacheTodayMedicines(List<dynamic> medicines) async {
    try {
      await _storage.write(key: _keyTodayMedicines, value: jsonEncode(medicines));
    } catch (_) {}
  }

  static Future<List<dynamic>> getCachedTodayMedicines() async {
    try {
      final raw = await _storage.read(key: _keyTodayMedicines);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  // --- Memories ---
  static Future<void> cacheMemories(List<dynamic> memories) async {
    try {
      await _storage.write(key: _keyMemories, value: jsonEncode(memories));
    } catch (_) {}
  }

  static Future<List<dynamic>> getCachedMemories() async {
    try {
      final raw = await _storage.read(key: _keyMemories);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  // --- Health Reminders (BP, Sugar, Walking, Water) ---
  static Future<void> cacheHealthReminders(List<dynamic> reminders) async {
    try {
      await _storage.write(key: _keyReminders, value: jsonEncode(reminders));
    } catch (_) {}
  }

  static Future<List<dynamic>> getCachedHealthReminders() async {
    try {
      final raw = await _storage.read(key: _keyReminders);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  // --- Elderly Profiles ---
  static Future<void> cacheElderlyProfiles(List<dynamic> profiles) async {
    try {
      await _storage.write(key: _keyElderlyProfiles, value: jsonEncode(profiles));
    } catch (_) {}
  }

  static Future<List<dynamic>> getCachedElderlyProfiles() async {
    try {
      final raw = await _storage.read(key: _keyElderlyProfiles);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  // --- Emergency / Caregiver Contacts ---
  static Future<void> cacheCareContacts(List<dynamic> contacts) async {
    try {
      await _storage.write(key: _keyCareContacts, value: jsonEncode(contacts));
    } catch (_) {}
  }

  static Future<List<dynamic>> getCachedCareContacts() async {
    try {
      final raw = await _storage.read(key: _keyCareContacts);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  // --- Pending offline queues -------------------------------------------------
  //
  // Every queue change runs through [_synchronized] so an item queued by the voice
  // assistant while a sync is in progress is never overwritten, and each queued item
  // carries a `_qid` so a sync can remove exactly the items the server accepted.

  static Future<void> _queueLock = Future.value();

  static Future<T> _synchronized<T>(Future<T> Function() action) {
    final previous = _queueLock;
    final done = Completer<void>();
    _queueLock = done.future;
    return previous.then((_) => action()).whenComplete(done.complete);
  }

  static String _newQueueId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';

  static Future<List<dynamic>> _readQueue(String key) async {
    try {
      final raw = await _storage.read(key: key);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  static Future<void> _append(String key, Map<String, dynamic> item) {
    return _synchronized(() async {
      try {
        final existing = await _readQueue(key);
        existing.add({...item, '_qid': _newQueueId()});
        await _storage.write(key: key, value: jsonEncode(existing));
      } catch (_) {}
    });
  }

  static Future<void> _removeById(String key, String? qid) {
    return _synchronized(() async {
      try {
        final existing = await _readQueue(key);
        existing.removeWhere((e) => e is Map && e['_qid'] == qid);
        if (existing.isEmpty) {
          await _storage.delete(key: key);
        } else {
          await _storage.write(key: key, value: jsonEncode(existing));
        }
      } catch (_) {}
    });
  }

  static bool _isSyncing = false;

  /// Sends every queued memory, medicine and reminder in order.
  ///
  /// [send] performs the request for one queue item (internal fields removed) and
  /// returns its HTTP response. An item is removed as soon as the server accepts it, or
  /// rejects it permanently (4xx other than 408/429) so one bad item cannot block the
  /// queue forever. Syncing stops at the first offline/5xx response and resumes later
  /// without re-sending anything already delivered.
  /// Returns how many items were delivered.
  static Future<int> flushQueues(
    Future<http.Response> Function(String queue, Map<String, dynamic> item) send,
  ) async {
    if (_isSyncing) return 0;
    _isSyncing = true;
    var delivered = 0;
    try {
      for (final entry in const {
        'memory': _keyPendingMemories,
        'medicine': _keyPendingMedicines,
        'reminder': _keyPendingReminders,
      }.entries) {
        final items = await _synchronized(() => _readQueue(entry.value));
        for (final raw in items) {
          if (raw is! Map) continue;
          final item = Map<String, dynamic>.from(raw);
          final qid = item['_qid']?.toString();
          final payload = Map<String, dynamic>.from(item)
            ..remove('_qid')
            ..remove('queued_at')
            ..remove('created_at');
          final res = await send(entry.key, payload);
          final ok = res.statusCode >= 200 && res.statusCode < 300;
          final permanent = res.statusCode >= 400 &&
              res.statusCode < 500 &&
              res.statusCode != 401 &&
              res.statusCode != 408 &&
              res.statusCode != 429;
          if (ok || permanent) {
            if (qid != null) {
              await _removeById(entry.value, qid);
            } else {
              // Item queued by an older app version (no id): drop it by content.
              await _synchronized(() async {
                final existing = await _readQueue(entry.value);
                final idx = existing.indexWhere((e) => jsonEncode(e) == jsonEncode(raw));
                if (idx >= 0) existing.removeAt(idx);
                await _storage.write(key: entry.value, value: jsonEncode(existing));
              });
            }
            if (ok) delivered++;
          } else {
            return delivered; // offline or server trouble: try again later
          }
        }
      }
      return delivered;
    } finally {
      _isSyncing = false;
    }
  }

  // --- Pending Offline Memories Queue ---
  static Future<void> queuePendingMemory(String rawText) =>
      _append(_keyPendingMemories, {'raw_text': rawText, 'created_at': DateTime.now().toIso8601String()});

  static Future<List<dynamic>> getPendingMemories() => _readQueue(_keyPendingMemories);

  static Future<void> clearPendingMemories() =>
      _synchronized(() async { try { await _storage.delete(key: _keyPendingMemories); } catch (_) {} });

  // --- Pending Offline Medicines Queue ---
  static Future<void> queuePendingMedicine(Map<String, dynamic> medicine) =>
      _append(_keyPendingMedicines, {...medicine, 'queued_at': DateTime.now().toIso8601String()});

  static Future<List<dynamic>> getPendingMedicines() => _readQueue(_keyPendingMedicines);

  static Future<void> clearPendingMedicines() =>
      _synchronized(() async { try { await _storage.delete(key: _keyPendingMedicines); } catch (_) {} });

  // --- Pending Offline Reminders Queue ---
  static Future<void> queuePendingReminder(Map<String, dynamic> reminder) =>
      _append(_keyPendingReminders, {...reminder, 'queued_at': DateTime.now().toIso8601String()});

  static Future<List<dynamic>> getPendingReminders() => _readQueue(_keyPendingReminders);

  static Future<void> clearPendingReminders() =>
      _synchronized(() async { try { await _storage.delete(key: _keyPendingReminders); } catch (_) {} });

  static Future<void> clearAll() async {
    try {
      await _storage.delete(key: _keyTodayMedicines);
      await _storage.delete(key: _keyMemories);
      await _storage.delete(key: _keyReminders);
      await _storage.delete(key: _keyElderlyProfiles);
      await _storage.delete(key: _keyCareContacts);
      await _storage.delete(key: _keyPendingMemories);
      await _storage.delete(key: _keyPendingMedicines);
      await _storage.delete(key: _keyPendingReminders);
    } catch (_) {}
  }
}
