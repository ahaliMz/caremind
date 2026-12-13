import 'package:freezed_annotation/freezed_annotation.dart';

import '../../medicines/domain/medicine.dart';

part 'adherence_report.freezed.dart';

/// One dose in the report's log.
@freezed
abstract class ReportDose with _$ReportDose {
  const factory ReportDose({
    required int id,
    required String medicine,
    @Default('') String dosage,
    DateTime? scheduledFor,
    required DoseStatus status,
  }) = _ReportDose;
}

/// One day of the 7-day breakdown.
@freezed
abstract class ReportDay with _$ReportDay {
  const factory ReportDay({
    required DateTime date,
    @Default(0) int total,
    @Default(0) int taken,
    @Default(0) int late,
    @Default(0) int missed,
  }) = _ReportDay;
}

/// The last seven days of medicine adherence and safety for one person.
@freezed
abstract class AdherenceReport with _$AdherenceReport {
  const factory AdherenceReport({
    @Default('') String patientName,
    @Default('') String careLevel,
    @Default('') String spaceName,
    @Default(0) int totalDoses,
    @Default(0) int takenDoses,
    @Default(0) int lateDoses,
    @Default(0) int missedDoses,
    @Default(100) int adherenceRate,
    @Default(0) int confusionCount,
    @Default(0) int sosCount,
    @Default(<ReportDose>[]) List<ReportDose> doses,
    @Default(<ReportDay>[]) List<ReportDay> days,
    @Default('') String recommendationBn,
    @Default('') String recommendationEn,
  }) = _AdherenceReport;
}

/// The report (online only). Every method throws a `Failure` on error.
abstract interface class ReportsRepository {
  Future<AdherenceReport> adherence({int? elderlyId});

  /// A short-lived link to the doctor's PDF (no login token in the URL).
  Future<Uri> pdfLink({int? elderlyId});
}
