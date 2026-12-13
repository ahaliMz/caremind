import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../medicines/domain/medicine.dart';
import '../domain/adherence_report.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryImpl(ref.watch(dioProvider)),
);

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._dio);

  final Dio _dio;

  Future<T> _guard<T>(String what, Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw Failure.from(error);
    } on Failure {
      rethrow;
    } catch (error, stack) {
      AppLogger.error('$what failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  static int _int(Object? v) => switch (v) {
    final int i => i,
    final num n => n.round(),
    final String s => int.tryParse(s) ?? 0,
    _ => 0,
  };

  static String _text(Object? v) => v?.toString().trim() ?? '';

  @override
  Future<AdherenceReport> adherence({int? elderlyId}) =>
      _guard('Reading the report', () async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/reports/adherence',
          queryParameters: {'elderly_id': ?elderlyId},
        );
        final d = res.data;
        if (d == null) throw const BadResponseFailure();
        return parse(d);
      });

  /// Parses `GET /reports/adherence` (also used by tests).
  static AdherenceReport parse(Map<String, dynamic> d) {
    final elderly = d['elderly'] is Map ? d['elderly'] as Map : const {};
    return AdherenceReport(
      patientName:
          '${_text(elderly['first_name'])} ${_text(elderly['last_name'])}'
              .trim(),
      careLevel: _text(elderly['care_level']),
      spaceName: _text(d['spaceName']),
      totalDoses: _int(d['totalDoses']),
      takenDoses: _int(d['takenDoses']),
      lateDoses: _int(d['lateDoses']),
      missedDoses: _int(d['missedDoses']),
      adherenceRate: _int(d['adherenceRate']),
      confusionCount: _int(d['confusionCount']),
      sosCount: _int(d['sosCount']),
      recommendationBn: _text(d['aiRecommendationBn']),
      recommendationEn: _text(d['aiRecommendationEn']),
      doses: [
        if (d['logs'] is List)
          for (final l in d['logs'] as List)
            if (l is Map)
              ReportDose(
                id: _int(l['id']),
                medicine: _text(l['medicine_name']),
                dosage: _text(l['dosage']),
                scheduledFor: DateTime.tryParse(
                  _text(l['scheduled_for']),
                )?.toLocal(),
                status: DoseStatus.fromWire(l['status']),
              ),
      ],
      days: [
        if (d['dailyBreakdown'] is List)
          for (final day in d['dailyBreakdown'] as List)
            if (day is Map)
              if (DateTime.tryParse(_text(day['date'])) case final date?)
                ReportDay(
                  date: date,
                  total: _int(day['total']),
                  taken: _int(day['taken']),
                  late: _int(day['late']),
                  missed: _int(day['missed']),
                ),
      ],
    );
  }

  @override
  Future<Uri> pdfLink({int? elderlyId}) =>
      _guard('Creating the PDF link', () async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/reports/adherence-link',
          data: {'elderly_id': ?elderlyId},
        );
        final path = res.data?['path'];
        if (path is! String || !path.startsWith('/')) {
          throw const BadResponseFailure();
        }
        final origin = Uri.parse(
          AppConfig.apiBase,
        ).replace(path: '', query: null);
        return Uri.parse(
          '${origin.toString().replaceAll(RegExp(r'/+$'), '')}$path',
        );
      });
}
