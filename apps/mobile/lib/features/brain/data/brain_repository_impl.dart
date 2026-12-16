import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/network/dio_client.dart';
import '../domain/brain_repository.dart';

final brainRepositoryProvider = Provider<BrainRepository>(
  (ref) => BrainRepositoryImpl(ref.watch(dioProvider)),
);

class BrainRepositoryImpl implements BrainRepository {
  BrainRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> logExercise({
    required int total,
    required int correct,
    required int seconds,
  }) async {
    try {
      await _dio.post<Object?>(
        '/activities/brain',
        data: {'total': total, 'correct': correct, 'seconds': seconds},
      );
    } on DioException catch (error) {
      throw Failure.from(error);
    }
  }
}
