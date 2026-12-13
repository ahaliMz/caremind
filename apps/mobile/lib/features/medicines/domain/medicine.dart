import 'package:freezed_annotation/freezed_annotation.dart';

part 'medicine.freezed.dart';

/// A time of day without a date (a dose time). Plain Dart, no Flutter types.
@freezed
abstract class ClockTime with _$ClockTime {
  const factory ClockTime({required int hour, required int minute}) =
      _ClockTime;

  const ClockTime._();

  /// "08:30", the server's format.
  String get wire =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// Reads "8:30", "08:30:00" or "8:30 PM"; null for anything else.
  static ClockTime? tryParse(String? text) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp][Mm])?$',
    ).firstMatch((text ?? '').trim());
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final half = match.group(3)?.toUpperCase();
    if (half == 'PM' && hour < 12) hour += 12;
    if (half == 'AM' && hour == 12) hour = 0;
    if (hour > 23 || minute > 59) return null;
    return ClockTime(hour: hour, minute: minute);
  }
}

/// One scheduled time of a medicine.
@freezed
abstract class MedicineSchedule with _$MedicineSchedule {
  const factory MedicineSchedule({required int id, required ClockTime time}) =
      _MedicineSchedule;
}

/// A medicine in the care space, with its daily times.
@freezed
abstract class Medicine with _$Medicine {
  const factory Medicine({
    required int id,
    required String name,
    @Default('') String dosage,
    @Default('') String instructions,
    int? elderlyId,
    @Default('') String elderlyName,
    @Default(<MedicineSchedule>[]) List<MedicineSchedule> schedules,
  }) = _Medicine;
}

/// Where a dose of today stands.
enum DoseStatus {
  pending('Pending'),
  taken('Taken'),
  takenLate('Taken Late'),
  skipped('Skipped'),
  missed('Missed'),

  /// Added offline; it reaches the server once the phone is online.
  waitingToSync('');

  const DoseStatus(this.wire);
  final String wire;

  static DoseStatus fromWire(Object? value) => DoseStatus.values.firstWhere(
    (s) => s != waitingToSync && s.wire == value,
    orElse: () => pending,
  );

  bool get isTaken => this == taken || this == takenLate;
}

/// One dose on today's list.
@freezed
abstract class TodayDose with _$TodayDose {
  const factory TodayDose({
    /// The dose log's id; null for a medicine still waiting to sync.
    int? logId,
    int? medicineId,
    int? scheduleId,
    required String name,
    @Default('') String dosage,
    @Default('') String instructions,
    ClockTime? time,
    required DoseStatus status,
  }) = _TodayDose;
}

/// What the medicine form holds when saved.
@freezed
abstract class MedicineDraft with _$MedicineDraft {
  const factory MedicineDraft({
    /// Who it is for; the server uses the signed-in elderly person when null.
    int? elderlyId,
    required String name,
    @Default('') String dosage,
    @Default('') String instructions,
    required List<ClockTime> times,
  }) = _MedicineDraft;
}

/// The result of adding a medicine.
sealed class AddMedicineResult {
  const AddMedicineResult();
}

/// Saved on the server, with its schedules (for the phone's alarms).
final class MedicineSaved extends AddMedicineResult {
  const MedicineSaved(this.schedules);
  final List<MedicineSchedule> schedules;
}

/// Offline: queued, and sent once the phone is online.
final class MedicineQueued extends AddMedicineResult {
  const MedicineQueued();
}
