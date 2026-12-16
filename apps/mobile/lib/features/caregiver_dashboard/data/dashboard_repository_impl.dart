import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../domain/dashboard_snapshot.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepositoryImpl(ref.watch(dioProvider)),
);

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._dio);

  final Dio _dio;

  static const _latestMemoryCount = 3;
  static const _takenStatuses = {'Taken', 'Taken Late'};

  @override
  Future<DashboardSnapshot> snapshot({int? elderlyId}) async {
    final forPerson = {'elderly_id': ?elderlyId};
    try {
      final results = await Future.wait([
        _dio.get<Object?>('/medicines/today', queryParameters: forPerson),
        _dio.get<Object?>('/summaries/today', queryParameters: forPerson),
        _dio.get<Object?>(
          '/memories',
          queryParameters: {'limit': _latestMemoryCount, 'exclude_image': 1},
        ),
        _dio.get<Object?>(
          '/care-spaces/current/reminders',
          queryParameters: forPerson,
        ),
        // The health check must never fail the whole dashboard.
        _dio
            .get<Object?>('/health')
            .then<Response<Object?>?>((r) => r)
            .catchError((Object _) => null),
      ]);
      return _parse(
        doses: results[0]?.data,
        summary: results[1]?.data,
        memories: results[2],
        reminders: results[3]?.data,
        health: results[4]?.data,
      );
    } on DioException catch (error) {
      throw Failure.from(error);
    } on Failure {
      rethrow;
    } catch (error, stack) {
      AppLogger.error('Reading the dashboard failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  static List<Map<String, dynamic>> _rows(Object? data) => [
    if (data is List)
      for (final row in data)
        if (row is Map) Map<String, dynamic>.from(row),
  ];

  static DashboardSnapshot _parse({
    required Object? doses,
    required Object? summary,
    required Response<Object?>? memories,
    required Object? reminders,
    required Object? health,
  }) {
    final doseRows = _rows(doses);
    final memoryRows = _rows(memories?.data);
    final total = int.tryParse(memories?.headers.value('x-total-count') ?? '');
    String? summaryText(String key) {
      final text = summary is Map && summary['summary'] is Map
          ? (summary['summary'] as Map)[key]?.toString().trim()
          : null;
      return text == null || text.isEmpty ? null : text;
    }

    return DashboardSnapshot(
      dosesTaken: doseRows
          .where((d) => _takenStatuses.contains(d['status']))
          .length,
      dosesPending: doseRows.where((d) => d['status'] == 'Pending').length,
      totalMemories: total ?? memoryRows.length,
      latestMemories: [
        for (final m in memoryRows)
          if ((m['raw_text']?.toString().trim() ?? '') case final text
              when text.isNotEmpty)
            text,
      ],
      dailySummary: summaryText('summary_text'),
      dailySummaryEn: summaryText('summary_text_en'),
      reminders: [
        for (final r in _rows(reminders))
          (
            title: r['title']?.toString().trim() ?? '',
            time: r['time_of_day']?.toString().trim() ?? '',
          ),
      ],
      aiOffline: health is Map && health['ai'] == 'offline',
    );
  }
}
