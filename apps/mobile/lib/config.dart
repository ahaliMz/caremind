import 'package:flutter/foundation.dart';

class AppConfig {
  // Local network IP of host PC running MySQL & Node API (192.168.1.105)
  // Both physical Android phones on the same Wi-Fi and emulators can reach this IP.
  static const String serverHost = '192.168.1.105';

  static String get apiBase {
    if (kIsWeb) {
      return 'http://127.0.0.1:4000/api';
    }
    return 'http://$serverHost:4000/api';
  }
}
