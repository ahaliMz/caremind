import 'package:flutter/widgets.dart';

import '../../domain/app_user.dart';
import '../state/sign_up_controller.dart';

/// The sign-in form's inputs. Owned by the auth page, so they survive a switch
/// to the sign-up tab and back, and a failed attempt.
class SignInFields {
  final email = TextEditingController();
  final password = TextEditingController();

  void dispose() {
    email.dispose();
    password.dispose();
  }
}

/// The registration form's inputs, owned by the auth page like [SignInFields].
class SignUpFields {
  final role = ValueNotifier<UserRole>(UserRole.caregiver);
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();
  final relationship = TextEditingController();
  final careSpace = TextEditingController();
  final age = TextEditingController();
  final emergencyContact = TextEditingController();
  final medicalCondition = TextEditingController();
  final familyCode = TextEditingController();

  SignUpDraft draft({required String defaultCareSpaceName}) => SignUpDraft(
    role: role.value,
    firstName: firstName.text,
    lastName: lastName.text,
    email: email.text,
    password: password.text,
    phone: phone.text,
    relationship: relationship.text,
    careSpaceName: careSpace.text,
    defaultCareSpaceName: defaultCareSpaceName,
    age: age.text,
    emergencyContact: emergencyContact.text,
    medicalCondition: medicalCondition.text,
    familyCode: familyCode.text,
  );

  void dispose() {
    role.dispose();
    for (final c in [
      firstName,
      lastName,
      email,
      password,
      phone,
      relationship,
      careSpace,
      age,
      emergencyContact,
      medicalCondition,
      familyCode,
    ]) {
      c.dispose();
    }
  }
}
