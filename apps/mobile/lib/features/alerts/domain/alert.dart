import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert.freezed.dart';

/// What an alert is about. Each kind is acknowledged through its own endpoint.
enum AlertKind {
  /// The elderly person pressed the emergency button.
  sos('SOS'),

  /// The same question asked again and again (possible confusion).
  confusion('Confusion'),

  /// A scheduled medicine was not taken.
  missedDose('MissedDose');

  const AlertKind(this.wire);
  final String wire;

  static AlertKind? fromWire(Object? value) =>
      AlertKind.values.where((k) => k.wire == value).firstOrNull;
}

/// One alert in the caregiver's alert centre.
@freezed
abstract class CareAlert with _$CareAlert {
  const factory CareAlert({
    required int id,
    required AlertKind kind,
    required bool active,
    DateTime? createdAt,
    @Default('') String patientName,
    String? patientPhone,

    /// The confusion topic, or the missed medicine's name.
    @Default('') String topic,
    int? questionCount,
    @Default('') String dosage,
  }) = _CareAlert;
}
