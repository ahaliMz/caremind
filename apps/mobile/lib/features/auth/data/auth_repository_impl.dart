import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_store.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'auth_dtos.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) =>
      AuthRepositoryImpl(ref.watch(dioProvider), ref.watch(tokenStoreProvider)),
);

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dio, this._store);

  final Dio _dio;
  final TokenStore _store;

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
  Future<bool> hasSavedSession() async => await _store.accessToken() != null;

  @override
  Future<AppUser?> savedUser() async {
    if (await _store.accessToken() == null) return null;
    final cached = await _store.cachedUser();
    if (cached == null) return null;
    try {
      return UserDto.fromJson(cached).toDomain();
    } on Object catch (error) {
      AppLogger.warn('Saved user could not be read', error);
      return null;
    }
  }

  @override
  Future<AppUser?> currentUser() =>
      _guard('Reading the current user', () async {
        try {
          final res = await _dio.get<Map<String, dynamic>>('/me');
          final raw = res.data?['user'];
          if (raw is! Map<String, dynamic>) throw const BadResponseFailure();
          final user = UserDto.fromJson(raw).toDomain();
          if (user == null) throw const BadResponseFailure();
          await _store.saveUser(raw);
          return user;
        } on DioException catch (error) {
          // 401 after the interceptor's refresh: the server ended the session.
          if (error.response?.statusCode == 401) return null;
          rethrow;
        }
      });

  /// Stores the tokens and user of a sign-in or registration response.
  Future<AppUser?> _startSession(Map<String, dynamic>? data) async {
    final session = SessionResponseDto.fromJson(data ?? const {});
    final access = session.accessToken;
    final refresh = session.refreshToken;
    final raw = session.user;
    if (access == null || refresh == null || raw == null) return null;
    final user = UserDto.fromJson(raw).toDomain();
    if (user == null) throw const BadResponseFailure();
    await _store.saveTokens(accessToken: access, refreshToken: refresh);
    await _store.saveUser(raw);
    return user;
  }

  @override
  Future<AppUser> signIn({required String email, required String password}) =>
      _guard('Signing in', () async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/auth/login',
          data: {'email': email.trim(), 'password': password},
        );
        final user = await _startSession(res.data);
        if (user == null) throw const BadResponseFailure();
        return user;
      });

  @override
  Future<AppUser> register(
    Registration registration,
  ) => _guard('Registering', () async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: _registrationBody(registration),
    );
    // Older servers answered without tokens; signing in completes the session.
    return await _startSession(res.data) ??
        await signIn(
          email: registration.email,
          password: registration.password,
        );
  });

  static Map<String, Object> _registrationBody(Registration r) {
    String? present(String value) => value.trim().isEmpty ? null : value.trim();
    final common = <String, Object>{
      'email': r.email.trim(),
      'password': r.password,
      'first_name': r.firstName.trim(),
      'last_name': r.lastName.trim(),
    };
    return switch (r) {
      CaregiverRegistration() => {
        ...common,
        'role': UserRole.caregiver.wire,
        'care_space_name': r.careSpaceName.trim(),
        'phone': ?present(r.phone),
        'relationship': ?present(r.relationship),
      },
      ElderlyRegistration() => {
        ...common,
        // The care space comes from the family code.
        'role': UserRole.elderly.wire,
        'age': ?present(r.age),
        'emergency_contact': ?present(r.emergencyContact),
        'medical_condition': ?present(r.medicalCondition),
        'family_code': ?present(r.familyCode),
      },
    };
  }

  @override
  Future<ResetChannel> requestPasswordReset(String email) =>
      _guard('Requesting a password reset', () async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/auth/forgot-password',
          data: {'email': email.trim()},
        );
        return ResetRequestDto.fromJson(res.data ?? const {}).toDomain();
      });

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required ResetProof proof,
  }) => _guard('Resetting the password', () async {
    await _dio.post<Object?>(
      '/auth/reset-password',
      data: {
        'email': email.trim(),
        'new_password': newPassword,
        ...switch (proof) {
          CodeProof(:final code) => {'otp_code': code.trim()},
          PhoneProof(:final phone, :final familyCode) => {
            'phone': phone.trim(),
            'family_code': familyCode.trim(),
          },
        },
      },
    );
  });

  @override
  Future<AppUser?> saveUser(Map<String, dynamic> user) async {
    final parsed = UserDto.fromJson(user).toDomain();
    if (parsed != null) await _store.saveUser(user);
    return parsed;
  }

  @override
  Future<void> signOut({String? pushToken}) async {
    try {
      await _dio.post<Object?>(
        '/auth/logout',
        data: {
          if (pushToken != null && pushToken.isNotEmpty) 'fcm_token': pushToken,
        },
      );
    } on DioException catch (error) {
      // Offline or already signed out on the server: the device still signs out.
      AppLogger.warn('Sign-out request failed', error);
    }
  }

  @override
  Future<void> clearSession() => _store.clear();
}
