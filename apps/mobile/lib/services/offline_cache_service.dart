import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OfflineCacheService {
  static const _storage = FlutterSecureStorage();

  static const _keyTodayMedicines = 'offline_cached_today_medicines';
  static const _keyMemories = 'offline_cached_memories';
  static const _keyReminders = 'offline_cached_health_reminders';
  static const _keyElderlyProfiles = 'offline_cached_elderly_profiles';
  static const _keyCareContacts = 'offline_cached_care_contacts';
  static const _keyPendingMemories = 'offline_pending_memories_queue';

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

  // --- Pending Offline Memories Queue ---
  static Future<void> queuePendingMemory(String rawText) async {
    try {
      final existing = await getPendingMemories();
      existing.add({'raw_text': rawText, 'created_at': DateTime.now().toIso8601String()});
      await _storage.write(key: _keyPendingMemories, value: jsonEncode(existing));
    } catch (_) {}
  }

  static Future<List<dynamic>> getPendingMemories() async {
    try {
      final raw = await _storage.read(key: _keyPendingMemories);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded;
      }
    } catch (_) {}
    return [];
  }

  static Future<void> clearPendingMemories() async {
    try {
      await _storage.delete(key: _keyPendingMemories);
    } catch (_) {}
  }

  static Future<void> clearAll() async {
    try {
      await _storage.delete(key: _keyTodayMedicines);
      await _storage.delete(key: _keyMemories);
      await _storage.delete(key: _keyReminders);
      await _storage.delete(key: _keyElderlyProfiles);
      await _storage.delete(key: _keyCareContacts);
      await _storage.delete(key: _keyPendingMemories);
    } catch (_) {}
  }
}
