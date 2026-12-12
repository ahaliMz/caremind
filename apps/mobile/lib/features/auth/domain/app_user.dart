import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// What a person is in a care space. Each role has its own part of the app.
enum UserRole {
  elderly('Elderly'),
  caregiver('Caregiver'),
  doctor('Doctor'),
  admin('Admin'),

  /// A role this app version does not know.
  unknown('');

  const UserRole(this.wire);

  /// The value the server uses.
  final String wire;

  /// Roles with screens in this app. Doctors use the web overview for now.
  bool get hasAppScreens =>
      this == elderly || this == caregiver || this == admin;

  static UserRole fromWire(Object? value) => UserRole.values.firstWhere(
    (role) => role != UserRole.unknown && role.wire == value,
    orElse: () => UserRole.unknown,
  );
}

/// The signed-in person.
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required int id,
    required String email,
    required UserRole role,
    @Default('') String firstName,
    @Default('') String lastName,
    String? phone,
  }) = _AppUser;
}
