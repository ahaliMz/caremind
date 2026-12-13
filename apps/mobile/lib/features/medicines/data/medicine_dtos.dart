import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/medicine.dart';

part 'medicine_dtos.freezed.dart';
part 'medicine_dtos.g.dart';

int _int(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v) ?? 0,
  _ => 0,
};

int? _intOrNull(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v),
  _ => null,
};

String _text(Object? value) => value?.toString().trim() ?? '';

/// `GET /medicines` schedule.
@freezed
abstract class ScheduleDto with _$ScheduleDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ScheduleDto({
    @JsonKey(fromJson: _int) required int id,
    @JsonKey(fromJson: _text) @Default('') String timeOfDay,
  }) = _ScheduleDto;

  factory ScheduleDto.fromJson(Map<String, dynamic> json) =>
      _$ScheduleDtoFromJson(json);
}

/// `GET /medicines` item.
@freezed
abstract class MedicineDto with _$MedicineDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MedicineDto({
    @JsonKey(fromJson: _int) required int id,
    @JsonKey(fromJson: _text) @Default('') String name,
    @JsonKey(fromJson: _text) @Default('') String dosage,
    @JsonKey(fromJson: _text) @Default('') String instructions,
    @JsonKey(fromJson: _intOrNull) int? elderlyId,
    @JsonKey(fromJson: _text) @Default('') String elderlyFirstName,
    @JsonKey(fromJson: _text) @Default('') String elderlyLastName,
    @Default(<ScheduleDto>[]) List<ScheduleDto> schedules,
  }) = _MedicineDto;

  factory MedicineDto.fromJson(Map<String, dynamic> json) =>
      _$MedicineDtoFromJson(json);

  const MedicineDto._();

  Medicine? toDomain() => id <= 0
      ? null
      : Medicine(
          id: id,
          name: name,
          dosage: dosage,
          instructions: instructions,
          elderlyId: elderlyId,
          elderlyName: '$elderlyFirstName $elderlyLastName'.trim(),
          schedules: [
            for (final s in schedules)
              if (ClockTime.tryParse(s.timeOfDay) case final time?
                  when s.id > 0)
                MedicineSchedule(id: s.id, time: time),
          ],
        );
}

/// `GET /medicines/today` item: one dose log.
@freezed
abstract class TodayDoseDto with _$TodayDoseDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TodayDoseDto({
    @JsonKey(fromJson: _intOrNull) int? id,
    @JsonKey(fromJson: _intOrNull) int? medicineId,
    @JsonKey(fromJson: _intOrNull) int? scheduleId,
    @JsonKey(fromJson: _text) @Default('') String medicineName,
    @JsonKey(fromJson: _text) @Default('') String dosage,
    @JsonKey(fromJson: _text) @Default('') String instructions,
    @JsonKey(fromJson: _text) @Default('') String timeOfDay,
    @JsonKey(fromJson: _text) @Default('') String status,
  }) = _TodayDoseDto;

  factory TodayDoseDto.fromJson(Map<String, dynamic> json) =>
      _$TodayDoseDtoFromJson(json);

  const TodayDoseDto._();

  TodayDose toDomain() => TodayDose(
    logId: id,
    medicineId: medicineId,
    scheduleId: scheduleId,
    name: medicineName,
    dosage: dosage,
    instructions: instructions,
    time: ClockTime.tryParse(timeOfDay),
    status: DoseStatus.fromWire(status),
  );
}
