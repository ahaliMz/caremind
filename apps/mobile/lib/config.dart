import 'package:flutter/foundation.dart';

class AppConfig {
  // 24/7 Live Cloud API hosted on Render.com & TiDB Cloud
  static const String liveCloudUrl = 'https://caremind-api-bhlv.onrender.com/api';

  // Local fallback if needed
  static const String localHost = '192.168.1.105';

  static String get apiBase {
    // Connects 24/7 to the live Cloud API on both mobile and web
    return liveCloudUrl;
  }
}
