/// Someone the elderly person can call when the alert cannot be sent.
class SosContact {
  const SosContact({required this.name, required this.phone});

  final String name;
  final String phone;
}

/// Asking the family for emergency help. Every method throws a `Failure` on
/// error, except [contacts], which falls back to the copy on the phone.
abstract interface class SosRepository {
  /// Alerts every caregiver of the care space.
  Future<void> send();

  /// Caregivers, emergency contact and doctor with a phone number, first
  /// to call first. Offline: the copy saved on this phone.
  Future<List<SosContact>> contacts();
}

/// Tells the person on the phone itself that help was asked for, so they see
/// it even after leaving the app.
abstract interface class SosConfirmation {
  Future<void> show({required String title, required String body});
}
