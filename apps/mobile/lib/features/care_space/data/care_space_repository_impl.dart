import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/offline_store.dart';
import '../domain/care_space.dart';
import '../domain/care_space_repository.dart';
import 'care_space_dtos.dart';
import '../../../core/utils/cached.dart';

final careSpaceRepositoryProvider = Provider<CareSpaceRepository>(
  (ref) => CareSpaceRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(offlineStoreProvider),
  ),
);

class CareSpaceRepositoryImpl implements CareSpaceRepository {
  CareSpaceRepositoryImpl(this._dio, this._store);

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
      AppLogger.error('Reading $what failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  static List<Map<String, dynamic>> _maps(Object? data) => [
    if (data is List)
      for (final item in data)
        if (item is Map) Map<String, dynamic>.from(item),
  ];

  @override
  Future<Cached<List<ElderlyMember>>> elderly() async {
    try {
      final rows = await _guard('the elderly list', () async {
        final res = await _dio.get<Object?>(
          '/care-spaces/current/elderly-list',
        );
        return _maps(res.data);
      });
      await _store.write(CacheKey.elderlyProfiles, rows);
      return Cached(_parse(rows));
    } on Failure catch (failure) {
      if (!failure.isConnectivity) rethrow;
      final saved = await _store.read(CacheKey.elderlyProfiles);
      if (saved.isEmpty) rethrow;
      return Cached(_parse(saved), fromCache: true);
    }
  }

  static List<ElderlyMember> _parse(List<Map<String, dynamic>> rows) => [
    for (final row in rows)
      if (ElderlyMemberDto.fromJson(row).toDomain() case final e when e.id > 0)
        e,
  ];

  @override
  Future<CareSpace> current() => _guard('the care space', () async {
    final res = await _dio.get<Map<String, dynamic>>('/care-spaces/current');
    final data = res.data;
    if (data == null) throw const BadResponseFailure();
    return CareSpaceDto.fromJson(data).toDomain();
  });

  @override
  Future<List<CareMember>> members() => _guard('the members', () async {
    final res = await _dio.get<Object?>('/care-spaces/current/members');
    return [
      for (final row in _maps(res.data)) CareMemberDto.fromJson(row).toDomain(),
    ];
  });

  @override
  Future<void> updateMedical(int elderlyId, MedicalDetails d) =>
      _guard('Saving the medical card', () async {
        await _dio.patch<Object?>(
          '/care-spaces/current/elderly',
          data: {
            'elderly_id': elderlyId,
            'blood_group': d.bloodGroup.trim(),
            'allergies': d.allergies.trim(),
            'chronic_conditions': d.chronicConditions.trim(),
            'emergency_contact_name': d.emergencyContactName.trim(),
            'emergency_contact_phone': d.emergencyContactPhone.trim(),
            'primary_doctor_name': d.primaryDoctorName.trim(),
            'primary_doctor_phone': d.primaryDoctorPhone.trim(),
            'medical_notes': d.medicalNotes.trim(),
          },
        );
      });
}
