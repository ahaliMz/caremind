import 'alert.dart';

/// The caregiver's alerts. Every method throws a `Failure` on error.
abstract interface class AlertsRepository {
  /// Every alert of the care space, newest first.
  Future<List<CareAlert>> alerts();

  Future<void> acknowledge(AlertKind kind, int id);
}

/// The phone side of an SOS: siren, vibration, showing over the lock screen.
abstract interface class SosAlarm {
  /// Rings for [alert] unless it was already acknowledged on this phone.
  Future<void> start(
    CareAlert alert, {
    required String title,
    required String body,
  });

  void stop();

  /// Acknowledged here; it never rings again even if the server is behind.
  void markAcknowledged(int alertId);

  /// Closed without acknowledging ("later"): it stops ringing and does not
  /// ring again on this phone, but stays active in the alert list.
  void silence(int alertId);

  /// True when [alertId] must not ring: acknowledged or silenced here.
  bool isAcknowledged(int alertId);
}
