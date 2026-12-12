import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'config.dart';

class ApiClient {
  static const _storage = FlutterSecureStorage();
  static VoidCallback? onSessionExpired;

  static Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: 'accessToken');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: 'accessToken', value: access);
    await _storage.write(key: 'refreshToken', value: refresh);
  }

  static Future<void> saveUserSession(Map<String, dynamic> user) async {
    await _storage.write(key: 'cached_user', value: jsonEncode(user));
    if (user['role'] != null) {
      await _storage.write(key: 'cached_role', value: user['role'].toString());
    }
  }

  static Future<Map<String, dynamic>?> getCachedUser() async {
    final raw = await _storage.read(key: 'cached_user');
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> getCachedRole() async {
    return await _storage.read(key: 'cached_role');
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'accessToken');
  }

  static Future<void> clearTokens() async {
    await _storage.delete(key: 'accessToken');
    await _storage.delete(key: 'refreshToken');
    await _storage.delete(key: 'cached_user');
    await _storage.delete(key: 'cached_role');
  }

  static Future<bool>? _refreshInFlight;

  /// Refreshes the access token once for every caller waiting on it (the Dio
  /// client in `core/network` shares this, so two clients never refresh twice).
  static Future<bool> refreshAccessToken() => _refreshToken();

  static Future<bool> _refreshToken() {
    if (_refreshInFlight != null) {
      return _refreshInFlight!;
    }
    _refreshInFlight = _performTokenRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
    return _refreshInFlight!;
  }

  static Future<bool> _performTokenRefresh() async {
    final refresh = await _storage.read(key: 'refreshToken');
    if (refresh == null) return false;

    final response = await http.post(
      Uri.parse('${AppConfig.apiBase}/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refresh}),
    ).timeout(requestTimeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['accessToken'] != null) {
        await _storage.write(key: 'accessToken', value: data['accessToken']);
        return true;
      }
    }
    // Only end the session when the server definitively rejects the refresh token.
    // A cold-starting or briefly failing server (5xx) must not log the patient out and
    // wipe the offline queue of medicines/memories they entered.
    if (response.statusCode == 400 || response.statusCode == 401 || response.statusCode == 403) {
      await clearTokens();
      onSessionExpired?.call();
    }
    return false;
  }

  /// True when the request never reached the server (no network / timeout).
  /// Server-side rejections (4xx) and errors (5xx) are NOT offline and must not be
  /// queued for later retry.
  static bool isOffline(http.Response response) =>
      response.headers[offlineHeader] == '1';

  static const String offlineHeader = 'x-caremind-offline';

  static Future<http.Response> get(String endpoint) async {
    return _request(endpoint, (headers) => http.get(Uri.parse('${AppConfig.apiBase}$endpoint'), headers: headers));
  }

  static Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    return _request(endpoint, (headers) => http.post(
      Uri.parse('${AppConfig.apiBase}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    ));
  }

  static Future<http.Response> patch(String endpoint, Map<String, dynamic> body) async {
    return _request(endpoint, (headers) => http.patch(
      Uri.parse('${AppConfig.apiBase}$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    ));
  }

  static Future<http.Response> delete(String endpoint) async {
    return _request(endpoint, (headers) => http.delete(
      Uri.parse('${AppConfig.apiBase}$endpoint'),
      headers: headers,
    ));
  }


  static const Duration requestTimeout = Duration(seconds: 30);

  static Future<http.Response> _request(String endpoint, Future<http.Response> Function(Map<String, String>) requestFunc) async {
    try {
      var headers = await _getHeaders();
      var response = await requestFunc(headers).timeout(requestTimeout);
      
      if (response.statusCode == 401 &&
          !endpoint.startsWith('/auth/login') &&
          !endpoint.startsWith('/auth/refresh') &&
          !endpoint.startsWith('/auth/register') &&
          !endpoint.startsWith('/auth/forgot-password') &&
          !endpoint.startsWith('/auth/reset-password')) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          headers = await _getHeaders();
          response = await requestFunc(headers).timeout(requestTimeout);
        }
      }
      return response;
    } catch (e) {
      // Graceful timeout or connection error response
      return http.Response(
        '{"error": "Network timeout or connection error"}',
        504,
        headers: {offlineHeader: '1'},
      );
    }
  }
}
