import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'api_client.dart';
import 'services/notification_service.dart';
import 'services/emergency_alarm_service.dart';
import 'services/offline_cache_service.dart';
import 'services/fcm_service.dart';
import 'dart:convert';

class AuthState extends ChangeNotifier {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  String? _role;
  Map<String, dynamic>? _user;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get role => _role;
  Map<String, dynamic>? get user => _user;

  Future<void> _handleSessionExpired() async {
    await FcmService().unregisterDevice();
    await NotificationService().cancelAll();
    EmergencyAlarmService().stopAlarm();
    await OfflineCacheService.clearAll();
    _isAuthenticated = false;
    _role = null;
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> init() async {
    ApiClient.onSessionExpired = () {
      _handleSessionExpired();
    };
    // 1. Instantly restore session from local secure storage with zero network delay
    try {
      final token = await ApiClient.getAccessToken();
      final cachedUser = await ApiClient.getCachedUser();
      final cachedRole = await ApiClient.getCachedRole();

      if (token == null) {
        // No saved session -> User is not logged in. Instantly show LoginScreen with 0 delay!
        _isLoading = false;
        _isAuthenticated = false;
        notifyListeners();
        return;
      }

      if (cachedRole != null || cachedUser != null) {
        _user = cachedUser;
        _role = cachedRole ?? cachedUser?['role'];
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners(); // Instantly show target HomeScreen without flashing LoginScreen!
      }
    } catch (_) {}

    // 2. Silently sync with backend in background to keep profile & session fresh
    try {
      final response = await ApiClient.get('/me');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = data['user'];
        _role = _user?['role'];
        _isAuthenticated = true;
        if (_user != null) {
          await ApiClient.saveUserSession(_user!);
        }
        FcmService().syncDeviceToken();
      } else if (response.statusCode == 401) {
        // Session was explicitly terminated / invalidated on server
        await ApiClient.clearTokens();
        _user = null;
        _role = null;
        _isAuthenticated = false;
      }
    } catch (_) {
      // Offline / network failure: keep existing authenticated session active
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password, {bool isBn = true}) async {
    try {
      final response = await ApiClient.post('/auth/login', {
        'email': email.trim(),
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await ApiClient.saveTokens(data['accessToken'], data['refreshToken']);
        
        _user = data['user'];
        _role = _user!['role'];
        await ApiClient.saveUserSession(_user!);
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        FcmService().syncDeviceToken();
        return null;
      } else if (response.statusCode == 429) {
        return isBn
            ? 'অতিরিক্ত ভুল প্রচেষ্টার কারণে অ্যাকাউন্টটি সাময়িকভাবে লক হয়েছে (১৫ মিনিট অপেক্ষা করুন)'
            : 'Account temporarily locked due to multiple failed attempts (wait 15 min)';
      } else if (response.statusCode == 403) {
        try {
          final data = jsonDecode(response.body);
          return data['error'] ?? (isBn ? 'অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে। অ্যাডমিনের সাথে যোগাযোগ করুন।' : 'Account is deactivated. Please contact admin.');
        } catch (_) {
          return isBn ? 'অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে।' : 'Account is deactivated.';
        }
      } else if (response.statusCode == 401) {
        return isBn ? 'ভুল ইমেইল বা পাসওয়ার্ড। অনুগ্রহ করে সঠিক তথ্য দিন।' : 'Incorrect email or password. Please try again.';
      } else {
        try {
          final data = jsonDecode(response.body);
          return data['error'] ?? (isBn ? 'লগইন ব্যর্থ হয়েছে।' : 'Login failed.');
        } catch (_) {
          return isBn ? 'লগইন ব্যর্থ হয়েছে (${response.statusCode})' : 'Login failed (${response.statusCode})';
        }
      }
    } catch (e) {
      return isBn ? 'সার্ভারে সংযোগ করা সম্ভব হয়নি: $e' : 'Failed to connect to server: $e';
    }
  }

  Future<String?> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String careSpaceName,
    String role = 'Caregiver',
    String? phone,
    String? age,
    String? medicalCondition,
    String? emergencyContact,
    String? relationship,
    String? familyCode,
    bool isBn = true,
  }) async {
    try {
      final response = await ApiClient.post('/auth/register', {
        'email': email.trim(),
        'password': password,
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'care_space_name': careSpaceName.trim(),
        'role': role,
        if (phone != null && phone.isNotEmpty) 'phone': phone.trim(),
        if (age != null && age.isNotEmpty) 'age': age.trim(),
        if (medicalCondition != null && medicalCondition.isNotEmpty) 'medical_condition': medicalCondition.trim(),
        if (emergencyContact != null && emergencyContact.isNotEmpty) 'emergency_contact': emergencyContact.trim(),
        if (relationship != null && relationship.isNotEmpty) 'relationship': relationship.trim(),
        if (familyCode != null && familyCode.isNotEmpty) 'family_code': familyCode.trim(),
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['accessToken'] != null && data['refreshToken'] != null) {
          await ApiClient.saveTokens(data['accessToken'], data['refreshToken']);
          _user = data['user'];
          _role = _user!['role'];
          await ApiClient.saveUserSession(_user!);
          _isAuthenticated = true;
          _isLoading = false;
          notifyListeners();
          FcmService().syncDeviceToken();
          return null;
        } else {
          return await login(email, password, isBn: isBn);
        }
      } else {
        try {
          final data = jsonDecode(response.body);
          return _cleanError(data['error'], isBn, isBn ? 'নিবন্ধন ব্যর্থ হয়েছে।' : 'Registration failed.');
        } catch (_) {
          return isBn ? 'নিবন্ধন ব্যর্থ হয়েছে (${response.statusCode})' : 'Registration failed (${response.statusCode})';
        }
      }
    } catch (e) {
      return isBn ? 'সার্ভারে সংযোগ করা সম্ভব হয়নি: $e' : 'Failed to connect to server: $e';
    }
  }

  static String _cleanError(dynamic rawError, bool isBn, String fallback) {
    if (rawError == null) return fallback;
    final str = rawError.toString();
    if (str.contains('(') && str.contains(')')) {
      final match = RegExp(r'\(([^)]+)\)').firstMatch(str);
      if (!isBn && match != null && match.group(1) != null) {
        return match.group(1)!.trim();
      } else if (isBn) {
        return str.split('(').first.trim();
      }
    }
    return str;
  }

  void updateUser(Map<String, dynamic> updatedUser) {
    _user = updatedUser;
    if (updatedUser['role'] != null) {
      _role = updatedUser['role'];
    }
    ApiClient.saveUserSession(_user!);
    notifyListeners();
  }

  Future<Map<String, dynamic>> requestPasswordReset(String email, {bool isBn = true}) async {
    try {
      final response = await ApiClient.post('/auth/forgot-password', {'email': email.trim()});
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, ...data};
      }
      return {
        'success': false,
        'error': _cleanError(data['error'], isBn, isBn ? 'অনুরোধ ব্যর্থ হয়েছে' : 'Request failed'),
      };
    } catch (_) {
      return {
        'success': false,
        'error': isBn ? 'সার্ভারের সাথে সংযোগ করা যাচ্ছে না' : 'Unable to reach server',
      };
    }
  }

  Future<String?> resetPassword({
    required String email,
    required String newPassword,
    String? otpCode,
    String? phone,
    String? familyCode,
    bool isBn = true,
  }) async {
    try {
      final response = await ApiClient.post('/auth/reset-password', {
        'email': email.trim(),
        'new_password': newPassword,
        if (otpCode != null && otpCode.trim().isNotEmpty) 'otp_code': otpCode.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (familyCode != null && familyCode.trim().isNotEmpty) 'family_code': familyCode.trim(),
      });
      if (response.statusCode == 200) return null;
      final data = jsonDecode(response.body);
      return _cleanError(data['error'], isBn, isBn ? 'পাসওয়ার্ড পরিবর্তন ব্যর্থ হয়েছে' : 'Password reset failed');
    } catch (_) {
      return isBn ? 'সার্ভারের সাথে সংযোগ করা যাচ্ছে না' : 'Unable to reach server';
    }
  }

  Future<void> logout() async {
    try {
      String? fcmToken;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (_) {}
      await ApiClient.post('/auth/logout', {
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
      });
    } catch (_) {}
    // Even if the logout request failed (offline), drop this device's push token so the
    // next person using the phone never receives this user's SOS or medicine alerts.
    await FcmService().unregisterDevice();
    await NotificationService().cancelAll();
    EmergencyAlarmService().stopAlarm();
    await OfflineCacheService.clearAll();
    await ApiClient.clearTokens();
    _isAuthenticated = false;
    _role = null;
    _user = null;
    _isLoading = false;
    notifyListeners();
  }
}
