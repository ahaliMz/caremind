import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/alert.dart';

part 'alert_dto.freezed.dart';
part 'alert_dto.g.dart';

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

/// `GET /alerts` item: SOS, confusion and missed doses in one list.
@freezed
abstract class AlertDto with _$AlertDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory AlertDto({
    @JsonKey(fromJson: _int) required int id,
    @JsonKey(fromJson: _text) @Default('') String alertType,
    @JsonKey(fromJson: _text) @Default('') String status,
    @JsonKey(fromJson: _text) @Default('') String createdAt,
    @JsonKey(fromJson: _text) @Default('') String firstName,
    @JsonKey(fromJson: _text) @Default('') String lastName,
    @JsonKey(fromJson: _text) @Default('') String patientPhone,
    @JsonKey(fromJson: _text) @Default('') String topicName,
    @JsonKey(fromJson: _intOrNull) int? questionCount,
    @JsonKey(fromJson: _text) @Default('') String dosage,
  }) = _AlertDto;

  factory AlertDto.fromJson(Map<String, dynamic> json) =>
      _$AlertDtoFromJson(json);

  const AlertDto._();

  /// Null for an unknown alert type (a newer server) or a missing id.
  CareAlert? toDomain() {
    final kind = AlertKind.fromWire(alertType);
    if (kind == null || id <= 0) return null;
    return CareAlert(
      id: id,
      kind: kind,
      active: status == 'Active',
      createdAt: DateTime.tryParse(createdAt)?.toLocal(),
      patientName: '$firstName $lastName'.trim(),
      patientPhone: patientPhone.isEmpty ? null : patientPhone,
      topic: topicName,
      questionCount: questionCount,
      dosage: dosage,
    );
  }
}
