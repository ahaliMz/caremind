/// What has to happen on this device when a session starts or ends: push
/// registration, scheduled alarms, offline data. Implemented by the app layer.
abstract interface class SessionEffects {
  /// After sign-in (or a restored session): register this device for push.
  Future<void> onSignedIn();

  /// After sign-out or an expired session: no push, alarms or cached data of
  /// this person may stay on the phone.
  Future<void> onSignedOut();

  /// After the person moved to another care space: alarms and cached data of
  /// the old space go, the push registration stays.
  Future<void> onCareSpaceChanged();

  /// This device's push token, if any, so the server can forget it.
  Future<String?> pushToken();
}
