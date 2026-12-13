import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/app_user.dart';

part 'my_profile.freezed.dart';

/// How much help an elderly person needs.
enum CareLevel {
  independent('Independent'),
  reminders('Needs Reminder'),
  fullMonitor('Full Monitor');

  const CareLevel(this.wire);

  /// The value the server uses.
  final String wire;

  /// Unknown or missing values mean reminders, the server's default.
  static CareLevel fromWire(Object? value) => CareLevel.values.firstWhere(
    (level) => level.wire == value,
    orElse: () => CareLevel.reminders,
  );
}

/// Blood groups offered on the profile.
const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

/// An elderly person's own health and emergency details.
@freezed
abstract class ElderlyHealth with _$ElderlyHealth {
  const factory ElderlyHealth({
    @Default(CareLevel.reminders) CareLevel careLevel,
    @Default('') String medicalNotes,
    @Default('') String bloodGroup,
    @Default('') String allergies,
    @Default('') String chronicConditions,
    @Default('') String emergencyContactName,
    @Default('') String emergencyContactPhone,
    @Default('') String primaryDoctorName,
    @Default('') String primaryDoctorPhone,
  }) = _ElderlyHealth;
}

/// The signed-in person's own profile.
@freezed
abstract class MyProfile with _$MyProfile {
  const factory MyProfile({
    required String email,
    required UserRole role,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String phone,
    @Default('') String careSpaceName,
    @Default('') String familyCode,

    /// Only for elderly people.
    ElderlyHealth? health,
  }) = _MyProfile;
}

/// A new password, proven with the current one.
class PasswordChange {
  const PasswordChange({
    required this.current,
    required this.next,
    required this.confirmation,
  });

  final String current;
  final String next;
  final String confirmation;

  static const minLength = 6;
}

/// Why the profile cannot be saved yet.
enum ProfileProblem {
  firstNameMissing,
  currentPasswordMissing,
  passwordShort,
  passwordMismatch,
}

/// What the person changed on their profile.
class ProfileChanges {
  const ProfileChanges({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.health,
    this.password,
  });

  final String firstName;
  final String lastName;
  final String phone;

  /// Only sent by elderly people.
  final ElderlyHealth? health;

  /// Null when the password stays.
  final PasswordChange? password;

  /// The first thing to fix, or null when the changes can be saved.
  ProfileProblem? get problem {
    if (firstName.trim().isEmpty) return ProfileProblem.firstNameMissing;
    final p = password;
    if (p == null) return null;
    if (p.current.isEmpty) return ProfileProblem.currentPasswordMissing;
    if (p.next.length < PasswordChange.minLength) {
      return ProfileProblem.passwordShort;
    }
    if (p.next != p.confirmation) return ProfileProblem.passwordMismatch;
    return null;
  }
}

/// The person's own profile. Every method throws a `Failure` on error.
abstract interface class ProfileRepository {
  Future<MyProfile> load();

  Future<void> save(ProfileChanges changes);

  /// Moves the person into the care space of [familyCode].
  Future<void> joinCareSpace(String familyCode);
}
