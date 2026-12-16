import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/offline_store.dart';
import '../../../core/utils/cached.dart';
import '../../../core/utils/clock.dart';
import '../domain/medicine.dart';
import '../domain/medicines_repository.dart';
import 'medicine_dtos.dart';

final medicinesRepositoryProvider = Provider<MedicinesRepository>(
  (ref) => MedicinesRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(offlineStoreProvider),
    ref.watch(tzOffsetProvider),
  ),
);

class MedicinesRepositoryImpl implements MedicinesRepository {
  MedicinesRepositoryImpl(this._dio, this._store, this._tzOffset);

  final Dio _dio;
  final OfflineStore _store;
  final int Function() _tzOffset;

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

  @override
  Future<List<Medicine>> medicines() => _guard('Reading medicines', () async {
    final res = await _dio.get<Object?>('/medicines');
    return [
      for (final row in _rows(res.data))
        if (MedicineDto.fromJson(row).toDomain() case final medicine?) medicine,
    ];
  });

  @override
  Future<Cached<List<TodayDose>>> today({int? elderlyId}) async {
    final waiting = [
      for (final change in await _store.queued(QueueKey.medicine))
        _waitingDose(change),
    ];
    // Doses recorded offline show as recorded before the server knows.
    final recorded = {
      for (final change in await _store.queued(QueueKey.dose))
        change['log_id']: DoseStatus.fromWire(change['status']),
    };
    List<TodayDose> doses(List<Map<String, dynamic>> rows) => [
      ...waiting,
      for (final dose in _parse(rows))
        if (recorded[dose.logId] case final status?)
          dose.copyWith(status: status)
        else
          dose,
    ];
    try {
      final rows = await _guard('Reading today\'s doses', () async {
        final res = await _dio.get<Object?>(
          '/medicines/today',
          queryParameters: {
            'tz_offset_minutes': _tzOffset(),
            'elderly_id': ?elderlyId,
          },
        );
        return _rows(res.data);
      });
      if (elderlyId == null) await _store.write(CacheKey.todayMedicines, rows);
      return Cached(doses(rows));
    } on Failure catch (failure) {
      if (!failure.isConnectivity || elderlyId != null) rethrow;
      final saved = await _store.read(CacheKey.todayMedicines);
      if (saved.isEmpty && waiting.isEmpty) rethrow;
      return Cached(doses(saved), fromCache: true);
    }
  }

  static List<TodayDose> _parse(List<Map<String, dynamic>> rows) => [
    for (final row in rows) TodayDoseDto.fromJson(row).toDomain(),
  ];

  /// A medicine added offline, shown on today's list until it syncs.
  static TodayDose _waitingDose(Map<String, dynamic> change) {
    final times = change['schedule_times'];
    final first = times is List && times.isNotEmpty ? '${times.first}' : '';
    return TodayDose(
      name: '${change['name'] ?? ''}',
      dosage: '${change['dosage'] ?? ''}',
      time: ClockTime.tryParse(first),
      status: DoseStatus.waitingToSync,
    );
  }

  Map<String, Object> _body(MedicineDraft draft) => {
    'name': draft.name.trim(),
    'dosage': draft.dosage.trim(),
    'instructions': draft.instructions.trim(),
    'schedule_times': [for (final t in draft.times) t.wire],
    'tz_offset_minutes': _tzOffset(),
    'elderly_id': ?draft.elderlyId,
  };

  @override
  Future<AddMedicineResult> add(
    MedicineDraft draft, {
    bool queueOffline = false,
  }) async {
    final body = _body(draft);
    try {
      return await _guard('Adding a medicine', () async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/medicines',
          data: body,
        );
        final created = res.data?['created_schedules'];
        return MedicineSaved([
          if (created is List)
            for (final s in created)
              if (s is Map)
                if ((
                      int.tryParse('${s['schedule_id']}'),
                      ClockTime.tryParse('${s['time_of_day']}'),
                    )
                    case (final id?, final time?) when id > 0)
                  MedicineSchedule(id: id, time: time),
        ]);
      });
    } on Failure catch (failure) {
      if (!queueOffline || !failure.isConnectivity) rethrow;
      await _store.enqueue(QueueKey.medicine, body);
      return const MedicineQueued();
    }
  }

  @override
  Future<void> update(int medicineId, MedicineDraft draft, {int? scheduleId}) =>
      _guard('Updating a medicine', () async {
        await _dio.patch<Object?>(
          '/medicines/$medicineId',
          data: {
            'name': draft.name.trim(),
            'dosage': draft.dosage.trim(),
            'instructions': draft.instructions.trim(),
            if (draft.times.isNotEmpty) 'time_of_day': draft.times.first.wire,
            'schedule_id': ?scheduleId,
            'tz_offset_minutes': _tzOffset(),
          },
        );
      });

  @override
  Future<void> delete(int medicineId) =>
      _guard('Deleting a medicine', () async {
        await _dio.delete<Object?>('/medicines/$medicineId');
      });

  @override
  Future<DoseRecording> confirm(int logId, DoseStatus status) async {
    try {
      await _guard(
        'Recording a dose',
        () => _dio.post<Object?>(
          '/medicines/logs/$logId/confirm',
          data: {'status': status.wire},
        ),
      );
      return DoseRecording.saved;
    } on Failure catch (failure) {
      // A server in trouble is like no internet: the dose must not be lost.
      if (!failure.isConnectivity && failure is! ServerFailure) rethrow;
      await _store.enqueue(QueueKey.dose, {
        'log_id': logId,
        'status': status.wire,
      });
      return DoseRecording.waitingToSync;
    }
  }
}
