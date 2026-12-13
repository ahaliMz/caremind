class AppConfig {
  // 24/7 Live Cloud API hosted on Render.com & TiDB Cloud
  static const String liveCloudUrl =
      'https://caremind-api-bhlv.onrender.com/api';

  /// Optional override for testing against another server, e.g. a local API reached
  /// through `adb reverse tcp:4000 tcp:4000`:
  ///   fvm flutter run --dart-define=API_BASE=http://127.0.0.1:4000/api
  /// Release builds leave it empty and use [liveCloudUrl].
  static const String _apiBaseOverride = String.fromEnvironment('API_BASE');

  static String get apiBase =>
      _apiBaseOverride.isNotEmpty ? _apiBaseOverride : liveCloudUrl;
}
