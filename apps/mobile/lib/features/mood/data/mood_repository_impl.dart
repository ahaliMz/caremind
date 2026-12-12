import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../domain/mood.dart';
import '../domain/mood_repository.dart';
import 'mood_dtos.dart';

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref) => MoodRepositoryImpl(ref.watch(dioProvider)),
);

class MoodRepositoryImpl implements MoodRepository {
  MoodRepositoryImpl(this._dio);

  final Dio _dio;

  /// Runs a request and turns every error into a [Failure].
  Future<T> _guard<T>(String what, Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw Failure.from(error);
    } on Failure {
      rethrow;
    } catch (error, stack) {
      AppLogger.error('Reading $what failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  @override
  Future<TodayMood> today({required int tzOffsetMinutes}) =>
      _guard('today\'s mood', () async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/moods/today',
          queryParameters: {'tz_offset_minutes': tzOffsetMinutes},
        );
        return TodayMoodDto.fromJson(res.data ?? const {}).toDomain();
      });

  @override
  Future<MoodCheckInResult> checkIn(
    Mood mood, {
    required String languageCode,
    required int tzOffsetMinutes,
  }) => _guard('the mood check-in', () async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/moods',
      data: {
        'mood': mood.wire,
        'lang': languageCode,
        'tz_offset_minutes': tzOffsetMinutes,
      },
    );
    final result = CheckInResponseDto.fromJson(
      res.data ?? const {'mood': ''},
    ).toDomain();
    if (result == null) throw const BadResponseFailure();
    return result;
  });

  @override
  Future<MoodHistory> history({
    int? elderlyId,
    required int days,
    required int tzOffsetMinutes,
  }) => _guard('mood history', () async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/moods',
      queryParameters: {
        'days': days,
        'tz_offset_minutes': tzOffsetMinutes,
        if (elderlyId != null) 'elderly_id': elderlyId,
      },
    );
    final data = res.data;
    if (data == null) throw const BadResponseFailure();
    return MoodHistoryDto.fromJson(data).toDomain();
  });
}
