import 'app_paths.dart';

/// Allow-listed notification payload -> in-app location (CLAUDE.md 9C-F).
///
/// Payloads are untrusted: only known types are accepted, ids must be positive
/// integers, and anything else gives null (navigate nowhere). Never navigates
/// to a raw path taken from a payload. When an item's id is missing, the
/// notification opens the item's parent screen.
String? resolveNotificationLocation(Map<String, Object?> data) {
  int? positiveId(String key) {
    final raw = data[key];
    final id = raw is int ? raw : int.tryParse('${raw ?? ''}');
    return id != null && id > 0 ? id : null;
  }

  return switch (data['type']) {
    // Caregiver: an elderly person pressed the emergency button.
    'EMERGENCY_SOS_ALARM' => switch (positiveId('alert_id')) {
      final id? => AppPaths.caregiverSos(id),
      null => AppPaths.caregiverAlerts,
    },
    // Caregiver: a scheduled dose was missed.
    'MISSED_DOSE_ALERT' => switch (positiveId('log_id')) {
      final id? => AppPaths.caregiverMissedDose(id),
      null => AppPaths.caregiverAlerts,
    },
    // Caregiver: the same question asked again and again.
    'CONFUSION_ALERT' => switch (positiveId('event_id')) {
      final id? => AppPaths.caregiverConfusion(id),
      null => AppPaths.caregiverAlerts,
    },
    'CAREGIVER_ALERT' => AppPaths.caregiverAlerts,
    // Caregiver: an elderly person's password-reset code.
    'PASSWORD_RESET_OTP' => _resetCodeLocation(data),
    // Repeated low mood: the caregiver's mood page for that person.
    'MOOD_LOW_ALERT' => AppPaths.caregiverMood(
      elderlyId: positiveId('elderly_id'),
    ),
    // Elderly: time for a medicine, or a health reminder.
    'MEDICINE_REMINDER_DUE' => switch ((
      positiveId('log_id'),
      positiveId('schedule_id'),
    )) {
      (final log?, _) => AppPaths.elderlyDose(log),
      (null, final schedule?) => AppPaths.elderlyScheduleDose(schedule),
      _ => AppPaths.elderlyMedicines,
    },
    'HEALTH_REMINDER_DUE' => switch (positiveId('reminder_id')) {
      final id? => AppPaths.elderlyReminder(id),
      null => AppPaths.elderlyReminders,
    },
    _ => null,
  };
}

final _sixDigits = RegExp(r'^\d{6}$');
const _maxNameLength = 40;

String _resetCodeLocation(Map<String, Object?> data) {
  final code = '${data['code'] ?? ''}'.trim();
  if (!_sixDigits.hasMatch(code)) return AppPaths.caregiverAlerts;
  // Display text only: control characters removed, length bounded.
  final rawName = '${data['elderly_name'] ?? ''}'
      .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), '')
      .trim();
  final name = rawName.length > _maxNameLength
      ? rawName.substring(0, _maxNameLength)
      : rawName;
  return AppPaths.caregiverResetCode(code: code, name: name);
}
