import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../domain/alert.dart';
import '../domain/alerts_repository.dart';
import 'alert_dto.dart';

final alertsRepositoryProvider = Provider<AlertsRepository>(
  (ref) => AlertsRepositoryImpl(ref.watch(dioProvider)),
);

class AlertsRepositoryImpl implements AlertsRepository {
  AlertsRepositoryImpl(this._dio);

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

  @override
  Future<List<CareAlert>> alerts() => _guard('Reading alerts', () async {
    final res = await _dio.get<Object?>('/alerts');
    final data = res.data;
    if (data is! List) throw const BadResponseFailure();
    return [
      for (final row in data)
        if (row is Map)
          if (AlertDto.fromJson(Map<String, dynamic>.from(row)).toDomain()
              case final alert?)
            alert,
    ];
  });

  @override
  Future<void> acknowledge(AlertKind kind, int id) =>
      _guard('Acknowledging an alert', () async {
        final path = switch (kind) {
          AlertKind.sos => '/alerts/$id/ack',
          AlertKind.confusion => '/alerts/confusion/$id/ack',
          AlertKind.missedDose => '/alerts/missed/$id/ack',
        };
        await _dio.post<Object?>(path);
      });
}
