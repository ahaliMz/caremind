import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/offline_store.dart';
import '../../../core/utils/cached.dart';
import '../../../core/utils/clock.dart';
import '../domain/reminder.dart';
import '../domain/reminders_repository.dart';
import 'reminder_dto.dart';

final remindersRepositoryProvider = Provider<RemindersRepository>(
  (ref) => RemindersRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(offlineStoreProvider),
    ref.watch(tzOffsetProvider),
  ),
);

class RemindersRepositoryImpl implements RemindersRepository {
  RemindersRepositoryImpl(this._dio, this._store, this._tzOffset);

  final Dio _dio;
  final OfflineStore _store;
  final int Function() _tzOffset;

  static const _path = '/care-spaces/current/reminders';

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

  static List<HealthReminder> _parse(
    List<Map<String, dynamic>> rows, {
    bool queued = false,
  }) => [
    for (final r in rows) ReminderDto.fromJson(r).toDomain(queued: queued),
  ];

  @override
  Future<Cached<List<HealthReminder>>> reminders() async {
    final waiting = _parse(
      await _store.queued(QueueKey.reminder),
      queued: true,
    );
    try {
      final rows = await _guard('Reading reminders', () async {
        final res = await _dio.get<Object?>(_path);
        return _rows(res.data);
      });
      await _store.write(CacheKey.reminders, rows);
      return Cached([...waiting, ..._parse(rows)]);
    } on Failure catch (failure) {
      if (!failure.isConnectivity) rethrow;
      final saved = await _store.read(CacheKey.reminders);
      if (saved.isEmpty && waiting.isEmpty) rethrow;
      return Cached([...waiting, ..._parse(saved)], fromCache: true);
    }
  }

  Map<String, Object> _body(ReminderDraft d) => {
    'title': d.title.trim(),
    'time_of_day': d.time.wire,
    'repeat_type': d.repeat.wire,
    'tz_offset_minutes': _tzOffset(),
    'elderly_id': ?d.elderlyId,
  };

  @override
  Future<AddReminderResult> add(
    ReminderDraft draft, {
    bool queueOffline = false,
  }) async {
    final body = _body(draft);
    try {
      return await _guard('Adding a reminder', () async {
        final res = await _dio.post<Map<String, dynamic>>(_path, data: body);
        final id = int.tryParse('${res.data?['id']}') ?? 0;
        if (id <= 0) throw const BadResponseFailure();
        return ReminderSaved(id);
      });
    } on Failure catch (failure) {
      if (!queueOffline || !failure.isConnectivity) rethrow;
      await _store.enqueue(QueueKey.reminder, body);
      return const ReminderQueued();
    }
  }

  @override
  Future<void> update(int id, ReminderDraft draft) =>
      _guard('Updating a reminder', () async {
        await _dio.patch<Object?>(
          '$_path/$id',
          data: {
            'title': draft.title.trim(),
            'time_of_day': draft.time.wire,
            'repeat_type': draft.repeat.wire,
            'tz_offset_minutes': _tzOffset(),
          },
        );
      });

  @override
  Future<void> delete(int id) => _guard('Deleting a reminder', () async {
    await _dio.delete<Object?>('$_path/$id');
  });
}
