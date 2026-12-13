import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/domain/app_user.dart';
import '../domain/my_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(ref.watch(dioProvider)),
);

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._dio);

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

  static String _text(Object? v) => v?.toString().trim() ?? '';

  @override
  Future<MyProfile> load() => _guard('Reading the profile', () async {
    final res = await _dio.get<Map<String, dynamic>>('/me');
    final data = res.data;
    if (data == null) throw const BadResponseFailure();
    return parse(data);
  });

  /// Parses `GET /me` (also used by tests).
  static MyProfile parse(Map<String, dynamic> data) {
    final user = data['user'];
    if (user is! Map) throw const BadResponseFailure();
    final role = UserRole.fromWire(user['role']);
    final ep = data['elderly_profile'] is Map
        ? data['elderly_profile'] as Map
        : const {};
    final blood = _text(ep['blood_group']);
    return MyProfile(
      email: _text(user['email']),
      role: role,
      firstName: _text(user['first_name']),
      lastName: _text(user['last_name']),
      phone: _text(user['phone']),
      careSpaceName: _text(data['care_space_name']),
      familyCode: _text(data['family_code']),
      health: role == UserRole.elderly
          ? ElderlyHealth(
              careLevel: CareLevel.fromWire(ep['care_level']),
              medicalNotes: _text(ep['medical_notes']),
              bloodGroup: bloodGroups.contains(blood) ? blood : '',
              allergies: _text(ep['allergies']),
              chronicConditions: _text(ep['chronic_conditions']),
              emergencyContactName: _text(ep['emergency_contact_name']),
              emergencyContactPhone: _text(ep['emergency_contact_phone']),
              primaryDoctorName: _text(ep['primary_doctor_name']),
              primaryDoctorPhone: _text(ep['primary_doctor_phone']),
            )
          : null,
    );
  }

  /// The `PATCH /me` body (also used by tests).
  static Map<String, Object> body(ProfileChanges c) => {
    'first_name': c.firstName.trim(),
    'last_name': c.lastName.trim(),
    'phone': c.phone.trim(),
    if (c.health case final h?) ...{
      'care_level': h.careLevel.wire,
      'medical_notes': h.medicalNotes.trim(),
      'blood_group': h.bloodGroup.trim(),
      'allergies': h.allergies.trim(),
      'chronic_conditions': h.chronicConditions.trim(),
      'emergency_contact_name': h.emergencyContactName.trim(),
      'emergency_contact_phone': h.emergencyContactPhone.trim(),
      'primary_doctor_name': h.primaryDoctorName.trim(),
      'primary_doctor_phone': h.primaryDoctorPhone.trim(),
    },
    if (c.password case final p?) ...{
      'current_password': p.current,
      'new_password': p.next,
    },
  };

  @override
  Future<void> save(ProfileChanges changes) => _guard(
    'Saving the profile',
    () => _dio.patch<Object?>('/me', data: body(changes)),
  );

  @override
  Future<void> joinCareSpace(String familyCode) => _guard(
    'Joining a care space',
    () => _dio.post<Object?>(
      '/care-spaces/join',
      data: {'family_code': familyCode.trim()},
    ),
  );
}
