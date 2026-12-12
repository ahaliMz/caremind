import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../domain/app_user.dart';
import '../../domain/auth_repository.dart';
import 'auth_form_state.dart';
import 'session_controller.dart';

final signUpControllerProvider =
    NotifierProvider.autoDispose<SignUpController, AuthFormState>(
      SignUpController.new,
    );

/// What the registration form holds when it is submitted.
class SignUpDraft {
  const SignUpDraft({
    required this.role,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    this.phone = '',
    this.relationship = '',
    this.careSpaceName = '',
    this.defaultCareSpaceName = '',
    this.age = '',
    this.emergencyContact = '',
    this.medicalCondition = '',
    this.familyCode = '',
  });

  /// Caregiver or elderly; other roles cannot register in the app.
  final UserRole role;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String phone;
  final String relationship;
  final String careSpaceName;

  /// Used when the caregiver leaves the care space name empty.
  final String defaultCareSpaceName;
  final String age;
  final String emergencyContact;
  final String medicalCondition;
  final String familyCode;
}

/// The registration form. On success the router's redirect leaves the page.
class SignUpController extends AutoDisposeNotifier<AuthFormState> {
  bool _disposed = false;

  @override
  AuthFormState build() {
    ref.onDispose(() => _disposed = true);
    return AuthFormState.idle;
  }

  void _set(AuthFormState next) {
    if (!_disposed) state = next;
  }

  /// The first rule the draft breaks, in the order the form shows its fields.
  static AuthProblem? validate(SignUpDraft d) {
    if (d.firstName.trim().isEmpty) return AuthProblem.missingFirstName;
    if (d.email.trim().isEmpty || d.password.isEmpty) {
      return AuthProblem.missingSignUpCredentials;
    }
    if (!emailPattern.hasMatch(d.email.trim())) return AuthProblem.invalidEmail;
    if (d.password.length < minPasswordLength) return AuthProblem.shortPassword;
    if (d.role == UserRole.elderly) {
      if (d.age.trim().isEmpty) return AuthProblem.missingAge;
      if (d.emergencyContact.trim().isEmpty) {
        return AuthProblem.missingEmergencyContact;
      }
      if (d.familyCode.trim().isEmpty) return AuthProblem.missingFamilyCode;
    } else if (d.phone.trim().isEmpty) {
      return AuthProblem.missingCaregiverPhone;
    }
    return null;
  }

  static Registration registrationFor(SignUpDraft d) =>
      d.role == UserRole.elderly
      ? ElderlyRegistration(
          email: d.email,
          password: d.password,
          firstName: d.firstName,
          lastName: d.lastName,
          age: d.age,
          emergencyContact: d.emergencyContact,
          medicalCondition: d.medicalCondition,
          familyCode: d.familyCode,
        )
      : CaregiverRegistration(
          email: d.email,
          password: d.password,
          firstName: d.firstName,
          lastName: d.lastName,
          phone: d.phone,
          relationship: d.relationship,
          careSpaceName: d.careSpaceName.trim().isEmpty
              ? d.defaultCareSpaceName
              : d.careSpaceName,
        );

  Future<void> submit(SignUpDraft draft) async {
    if (state.submitting) return;
    final problem = validate(draft);
    if (problem != null) {
      _set(AuthFormState(problem: problem));
      return;
    }
    _set(AuthFormState.busy);
    try {
      await ref
          .read(sessionControllerProvider.notifier)
          .register(registrationFor(draft));
      _set(AuthFormState.idle);
    } on Failure catch (failure) {
      _set(AuthFormState(failure: failure));
    }
  }

  void clearError() {
    if (state.hasError) _set(AuthFormState.idle);
  }
}
