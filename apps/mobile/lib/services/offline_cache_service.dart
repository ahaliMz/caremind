import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OfflineCacheService {
  static const _storage = FlutterSecureStorage();

  static const _keyTodayMedicines = 'offline_cached_today_medicines';
  static const _keyMemories = 'offline_cached_memories';
  static const _keyReminders = 'offline_cached_health_reminders';
  static const _keyElderlyProfiles = 'offline_cached_elderly_profiles';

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

  static Future<void> clearAll() async {
    try {
      await _storage.delete(key: _keyTodayMedicines);
      await _storage.delete(key: _keyMemories);
      await _storage.delete(key: _keyReminders);
      await _storage.delete(key: _keyElderlyProfiles);
    } catch (_) {}
  }
}
