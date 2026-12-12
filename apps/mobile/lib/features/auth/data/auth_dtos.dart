import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

part 'auth_dtos.freezed.dart';
part 'auth_dtos.g.dart';

int _readId(Object? value) => switch (value) {
  final int id => id,
  final String text => int.tryParse(text) ?? 0,
  _ => 0,
};

/// A user as the server sends it (`/auth/login`, `/auth/register`, `/me`).
@freezed
abstract class UserDto with _$UserDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory UserDto({
    @JsonKey(fromJson: _readId) required int id,
    @Default('') String email,
    @Default('') String role,
    String? firstName,
    String? lastName,
    String? phone,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);

  const UserDto._();

  /// Null for a user without an id: the response was not a real user.
  AppUser? toDomain() => id <= 0
      ? null
      : AppUser(
          id: id,
          email: email,
          role: UserRole.fromWire(role),
          firstName: (firstName ?? '').trim(),
          lastName: (lastName ?? '').trim(),
          phone: (phone ?? '').trim().isEmpty ? null : phone!.trim(),
        );
}

/// `POST /auth/login` and `POST /auth/register`.
@freezed
abstract class SessionResponseDto with _$SessionResponseDto {
  const factory SessionResponseDto({
    String? accessToken,
    String? refreshToken,
    Map<String, dynamic>? user,
  }) = _SessionResponseDto;

  factory SessionResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SessionResponseDtoFromJson(json);
}

/// `POST /auth/forgot-password`.
@freezed
abstract class ResetRequestDto with _$ResetRequestDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ResetRequestDto({
    @Default(false) bool emailSent,
    @Default(false) bool caregiverNotified,
  }) = _ResetRequestDto;

  factory ResetRequestDto.fromJson(Map<String, dynamic> json) =>
      _$ResetRequestDtoFromJson(json);

  const ResetRequestDto._();

  ResetChannel toDomain() => emailSent
      ? ResetChannel.email
      : caregiverNotified
      ? ResetChannel.caregiver
      : ResetChannel.phoneAndFamilyCode;
}
