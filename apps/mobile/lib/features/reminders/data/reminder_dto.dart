import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/clock_time.dart';
import '../domain/reminder.dart';

part 'reminder_dto.freezed.dart';
part 'reminder_dto.g.dart';

int? _intOrNull(Object? value) => switch (value) {
  final int v => v,
  final String v => int.tryParse(v),
  _ => null,
};

String _text(Object? value) => value?.toString().trim() ?? '';

/// `GET /care-spaces/current/reminders` item (also a queued offline change).
@freezed
abstract class ReminderDto with _$ReminderDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ReminderDto({
    @JsonKey(fromJson: _intOrNull) int? id,
    @JsonKey(fromJson: _text) @Default('') String title,
    @JsonKey(fromJson: _text) @Default('') String timeOfDay,
    @JsonKey(fromJson: _text) @Default('') String repeatType,
    @JsonKey(fromJson: _intOrNull) int? elderlyId,
    @JsonKey(fromJson: _text) @Default('') String elderlyFirstName,
    @JsonKey(fromJson: _text) @Default('') String elderlyLastName,
  }) = _ReminderDto;

  factory ReminderDto.fromJson(Map<String, dynamic> json) =>
      _$ReminderDtoFromJson(json);

  const ReminderDto._();

  HealthReminder toDomain({bool queued = false}) => HealthReminder(
    id: queued || (id ?? 0) <= 0 ? null : id,
    title: title,
    time: ClockTime.tryParse(timeOfDay),
    repeat: RepeatType.fromWire(repeatType),
    elderlyId: elderlyId,
    elderlyName: '$elderlyFirstName $elderlyLastName'.trim(),
  );
}
