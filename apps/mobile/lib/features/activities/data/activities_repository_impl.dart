import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../domain/activity_summary.dart';
import 'activity_dtos.dart';

final activitiesRepositoryProvider = Provider<ActivitiesRepository>(
  (ref) => ActivitiesRepositoryImpl(ref.watch(dioProvider)),
);

class ActivitiesRepositoryImpl implements ActivitiesRepository {
  ActivitiesRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<ActivitySummary> summary({
    int? elderlyId,
    required int days,
    required int tzOffsetMinutes,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/activities',
        queryParameters: {
          'days': days,
          'tz_offset_minutes': tzOffsetMinutes,
          'elderly_id': ?elderlyId,
        },
      );
      final data = res.data;
      if (data == null) throw const BadResponseFailure();
      return ActivitySummaryDto.fromJson(data).toDomain();
    } on DioException catch (error) {
      throw Failure.from(error);
    } on Failure {
      rethrow;
    } catch (error, stack) {
      AppLogger.error('Reading activities failed', error, stack);
      throw const BadResponseFailure();
    }
  }
}
