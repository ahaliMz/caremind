import 'package:flutter/material.dart';
import 'api_client.dart';
import 'dart:convert';

class AuthState extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _role;
  Map<String, dynamic>? _user;

  bool get isAuthenticated => _isAuthenticated;
  String? get role => _role;
  Map<String, dynamic>? get user => _user;

  Future<void> init() async {
    final response = await ApiClient.get('/me');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _user = data['user'];
      _role = _user!['role'];
      _isAuthenticated = true;
    } else {
      _isAuthenticated = false;
    }
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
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
        _isAuthenticated = true;
        notifyListeners();
        return null;
      } else if (response.statusCode == 429) {
        return 'অতিরিক্ত ভুল প্রচেষ্টার কারণে অ্যাকাউন্টটি সাময়িকভাবে লক হয়েছে (১৫ মিনিট অপেক্ষা করুন)';
      } else if (response.statusCode == 403) {
        try {
          final data = jsonDecode(response.body);
          return data['error'] ?? 'অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে। অ্যাডমিনের সাথে যোগাযোগ করুন।';
        } catch (_) {
          return 'অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে।';
        }
      } else if (response.statusCode == 401) {
        return 'ভুল ইমেইল বা পাসওয়ার্ড। অনুগ্রহ করে সঠিক তথ্য দিন।';
      } else {
        try {
          final data = jsonDecode(response.body);
          return data['error'] ?? 'লগইন ব্যর্থ হয়েছে।';
        } catch (_) {
          return 'লগইন ব্যর্থ হয়েছে (${response.statusCode})';
        }
      }
    } catch (e) {
      return 'সার্ভারে সংযোগ করা সম্ভব হয়নি: $e';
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
          _isAuthenticated = true;
          notifyListeners();
          return null;
        } else {
          return await login(email, password);
        }
      } else {
        try {
          final data = jsonDecode(response.body);
          return data['error'] ?? 'নিবন্ধন ব্যর্থ হয়েছে।';
        } catch (_) {
          return 'নিবন্ধন ব্যর্থ হয়েছে (${response.statusCode})';
        }
      }
    } catch (e) {
      return 'সার্ভারে সংযোগ করা সম্ভব হয়নি: $e';
    }
  }

  void updateUser(Map<String, dynamic> updatedUser) {
    _user = updatedUser;
    if (updatedUser['role'] != null) {
      _role = updatedUser['role'];
    }
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await ApiClient.post('/auth/logout', {});
    } catch (_) {}
    await ApiClient.clearTokens();
    _isAuthenticated = false;
    _role = null;
    _user = null;
    notifyListeners();
  }
}
