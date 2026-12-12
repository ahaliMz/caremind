import 'app_user.dart';

/// What a new account needs. Caregivers create a care space; an elderly person
/// joins one with the family code a caregiver shared.
sealed class Registration {
  const Registration({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
  });

  final String email;
  final String password;
  final String firstName;
  final String lastName;
}

final class CaregiverRegistration extends Registration {
  const CaregiverRegistration({
    required super.email,
    required super.password,
    required super.firstName,
    required super.lastName,
    required this.phone,
    required this.relationship,
    required this.careSpaceName,
  });

  final String phone;
  final String relationship;
  final String careSpaceName;
}

final class ElderlyRegistration extends Registration {
  const ElderlyRegistration({
    required super.email,
    required super.password,
    required super.firstName,
    required super.lastName,
    required this.age,
    required this.emergencyContact,
    required this.medicalCondition,
    required this.familyCode,
  });

  final String age;
  final String emergencyContact;
  final String medicalCondition;
  final String familyCode;
}

/// How the person can prove who they are after asking for a password reset.
enum ResetChannel {
  /// A one-time code went to their email.
  email,

  /// A one-time code went to their caregiver's app.
  caregiver,

  /// No code was sent: registered phone number and family code only.
  phoneAndFamilyCode;

  bool get sendsCode => this != phoneAndFamilyCode;
}

/// The proof given with a new password: a code, or phone and family code.
sealed class ResetProof {
  const ResetProof();
}

final class CodeProof extends ResetProof {
  const CodeProof(this.code);
  final String code;
}

final class PhoneProof extends ResetProof {
  const PhoneProof({required this.phone, required this.familyCode});
  final String phone;
  final String familyCode;
}

/// Sign-in, accounts and the saved session. Every method throws a `Failure`
/// on error.
abstract interface class AuthRepository {
  /// True when this device holds a session token (it may still be expired).
  Future<bool> hasSavedSession();

  /// The user saved on this device, or null when there is no saved session.
  Future<AppUser?> savedUser();

  /// The user from the server. Null when the server ended the session.
  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  Future<AppUser> register(Registration registration);

  Future<ResetChannel> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required ResetProof proof,
  });

  /// Saves profile changes made elsewhere (the profile screen).
  Future<AppUser?> saveUser(Map<String, dynamic> user);

  /// Tells the server this device signs out; it never throws, because signing
  /// out must also work offline.
  Future<void> signOut({String? pushToken});

  /// Forgets the session on this device.
  Future<void> clearSession();
}
