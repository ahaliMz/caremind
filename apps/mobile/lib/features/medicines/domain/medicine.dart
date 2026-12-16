import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/clock_time.dart';

export '../../../core/utils/clock_time.dart';

part 'medicine.freezed.dart';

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

/// What happened to "I took it".
enum DoseRecording {
  saved,

  /// No internet: kept on the phone and sent as soon as it can be.
  waitingToSync,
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
