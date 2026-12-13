import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/offline_store.dart';
import '../domain/memory.dart';
import 'memory_dto.dart';

final memoriesRepositoryProvider = Provider<MemoriesRepository>(
  (ref) => MemoriesRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(offlineStoreProvider),
  ),
);

class MemoriesRepositoryImpl implements MemoriesRepository {
  MemoriesRepositoryImpl(this._dio, this._store);

  final Dio _dio;
  final OfflineStore _store;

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

  static List<Map<String, dynamic>> _rows(Object? data) => [
    if (data is List)
      for (final row in data)
        if (row is Map) Map<String, dynamic>.from(row),
  ];

  static List<Memory> _parse(
    List<Map<String, dynamic>> rows, {
    bool queued = false,
  }) => [for (final r in rows) MemoryDto.fromJson(r).toDomain(queued: queued)];

  @override
  Future<MemoryPage> page({int? beforeId}) async {
    const size = MemoriesRepository.pageSize;
    if (beforeId != null) {
      return _guard('Reading more memories', () async {
        final res = await _dio.get<Object?>(
          '/memories',
          queryParameters: {'limit': size, 'before': beforeId},
        );
        final rows = _rows(res.data);
        return MemoryPage(items: _parse(rows), hasMore: rows.length >= size);
      });
    }
    final waiting = _parse(await _store.queued(QueueKey.memory), queued: true);
    try {
      final rows = await _guard('Reading memories', () async {
        final res = await _dio.get<Object?>(
          '/memories',
          queryParameters: {'limit': size},
        );
        return _rows(res.data);
      });
      // Photos are too heavy for secure storage: the saved copy is words only.
      await _store.write(CacheKey.memories, [
        for (final row in rows) Map.of(row)..remove('image_data'),
      ]);
      return MemoryPage(
        items: [...waiting, ..._parse(rows)],
        hasMore: rows.length >= size,
      );
    } on Failure catch (failure) {
      if (!failure.isConnectivity) rethrow;
      final saved = await _store.read(CacheKey.memories);
      if (saved.isEmpty && waiting.isEmpty) rethrow;
      return MemoryPage(
        items: [...waiting, ..._parse(saved)],
        hasMore: false,
        fromCache: true,
      );
    }
  }

  @override
  Future<AddMemoryResult> add(
    MemoryDraft draft, {
    bool queueOffline = false,
  }) async {
    final body = {
      'raw_text': draft.text.trim(),
      'image_data': ?draft.photo,
      'elderly_id': ?draft.elderlyId,
      'category': ?draft.category?.wire,
    };
    try {
      return await _guard('Saving a memory', () async {
        await _dio.post<Object?>('/memories', data: body);
        return const MemorySaved();
      });
    } on Failure catch (failure) {
      // Only words are queued: a photo is too large for the offline queue.
      if (!queueOffline || !failure.isConnectivity || draft.photo != null) {
        rethrow;
      }
      await _store.enqueue(QueueKey.memory, {'raw_text': draft.text.trim()});
      return const MemoryQueued();
    }
  }

  @override
  Future<void> update(
    int id, {
    required String text,
    MemoryCategory? category,
  }) => _guard('Updating a memory', () async {
    await _dio.patch<Object?>(
      '/memories/$id',
      data: {'raw_text': text.trim(), 'category': ?category?.wire},
    );
  });

  @override
  Future<void> delete(int id) => _guard('Deleting a memory', () async {
    await _dio.delete<Object?>('/memories/$id');
  });
}
