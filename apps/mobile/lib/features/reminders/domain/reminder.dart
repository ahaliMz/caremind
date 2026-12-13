import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/clock_time.dart';

part 'reminder.freezed.dart';

/// How often a health reminder rings.
enum RepeatType {
  daily('daily'),
  weekly('weekly'),
  once('once');

  const RepeatType(this.wire);
  final String wire;

  static RepeatType fromWire(Object? value) =>
      RepeatType.values.firstWhere((r) => r.wire == value, orElse: () => daily);
}

/// A health reminder (blood pressure, a walk, water...).
@freezed
abstract class HealthReminder with _$HealthReminder {
  const factory HealthReminder({
    /// Null for a reminder added offline that has not synced yet.
    int? id,
    required String title,
    ClockTime? time,
    @Default(RepeatType.daily) RepeatType repeat,

    /// Null: for every elderly member of the care space.
    int? elderlyId,
    @Default('') String elderlyName,
  }) = _HealthReminder;

  const HealthReminder._();

  bool get waitingToSync => id == null;
}

/// What the reminder form holds when saved.
@freezed
abstract class ReminderDraft with _$ReminderDraft {
  const factory ReminderDraft({
    /// Who it is for; null for everyone (caregiver) or oneself (elderly).
    int? elderlyId,
    required String title,
    required ClockTime time,
    @Default(RepeatType.daily) RepeatType repeat,
  }) = _ReminderDraft;
}

/// The result of adding a reminder.
sealed class AddReminderResult {
  const AddReminderResult();
}

final class ReminderSaved extends AddReminderResult {
  const ReminderSaved(this.id);
  final int id;
}

/// Offline: queued, and sent once the phone is online.
final class ReminderQueued extends AddReminderResult {
  const ReminderQueued();
}
