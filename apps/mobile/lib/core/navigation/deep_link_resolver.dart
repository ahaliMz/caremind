import 'app_paths.dart';

/// Allow-listed notification payload -> in-app location (CLAUDE.md 9C-F).
///
/// Payloads are untrusted: only known types are accepted, ids must be positive
/// integers, and anything else gives null (navigate nowhere). Never navigates to a
/// raw path taken from a payload. Notification types still handled by the older
/// code move in here as their screens are migrated.
String? resolveNotificationLocation(Map<String, Object?> data) {
  int? positiveId(String key) {
    final raw = data[key];
    final id = raw is int ? raw : int.tryParse('${raw ?? ''}');
    return id != null && id > 0 ? id : null;
  }

  return switch (data['type']) {
    // Repeated low mood: the caregiver's mood page for that person.
    'MOOD_LOW_ALERT' => AppPaths.caregiverMood(
      elderlyId: positiveId('elderly_id'),
    ),
    _ => null,
  };
}
