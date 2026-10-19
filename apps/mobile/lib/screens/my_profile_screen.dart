import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../api_client.dart';
import '../auth_state.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _successMsg;

  // Controllers
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Elderly specific
  final _medicalNotesCtrl = TextEditingController();
  String _careLevel = 'Needs Reminder';

  // Password change
  bool _showPasswordSection = false;
  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;

  Map<String, dynamic>? _profileData;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _medicalNotesCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiClient.get('/me');
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        _profileData = data;
        final u = data['user'] ?? {};
        final ep = data['elderly_profile'] ?? {};

        _firstNameCtrl.text = u['first_name'] ?? '';
        _lastNameCtrl.text = u['last_name'] ?? '';
        _phoneCtrl.text = u['phone'] ?? '';
        _emailCtrl.text = u['email'] ?? '';

        if (ep['medical_notes'] != null) {
          _medicalNotesCtrl.text = ep['medical_notes'];
        }
        if (ep['care_level'] != null) {
          _careLevel = ep['care_level'];
        }
      } else {
        _error = 'প্রোফাইল লোড করা সম্ভব হয়নি (${res.statusCode})';
      }
    } catch (e) {
      _error = 'সার্ভারে সংযোগ ব্যর্থ: $e';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleUpdate() async {
    if (_firstNameCtrl.text.trim().isEmpty) {
      setState(() => _error = context.isBn ? 'নামের প্রথম অংশ আবশ্যক' : 'First name is required');
      return;
    }

    if (_showPasswordSection && _newPassCtrl.text.isNotEmpty) {
      if (_newPassCtrl.text.length < 6) {
        setState(() => _error = context.isBn ? 'নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে' : 'Password must be at least 6 characters');
        return;
      }
      if (_newPassCtrl.text != _confirmPassCtrl.text) {
        setState(() => _error = context.isBn ? 'নতুন পাসওয়ার্ড দুটি মিলছে না' : 'New passwords do not match');
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = null;
      _successMsg = null;
    });

    try {
      final body = <String, dynamic>{
        'first_name': _firstNameCtrl.text.trim(),
        'last_name': _lastNameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
      };

      final auth = context.read<AuthState>();
      final isElderly = auth.role == 'Elderly';

      if (isElderly) {
        body['medical_notes'] = _medicalNotesCtrl.text.trim();
        body['care_level'] = _careLevel;
      }

      if (_showPasswordSection && _newPassCtrl.text.isNotEmpty) {
        if (_currentPassCtrl.text.isNotEmpty) {
          body['current_password'] = _currentPassCtrl.text;
        }
        body['new_password'] = _newPassCtrl.text;
      }

      final res = await ApiClient.patch('/me', body);

      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        if (data['user'] != null) {
          auth.updateUser(data['user']);
        }

        _currentPassCtrl.clear();
        _newPassCtrl.clear();
        _confirmPassCtrl.clear();
        _showPasswordSection = false;

        setState(() {
          _successMsg = context.t(
            'প্রোফাইল সফলভাবে আপডেট করা হয়েছে!',
            'Profile updated successfully!',
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_successMsg!),
            backgroundColor: AppTheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        try {
          final data = jsonDecode(res.body);
          setState(() => _error = data['error'] ?? 'আপডেট ব্যর্থ হয়েছে');
        } catch (_) {
          setState(() => _error = 'আপডেট ব্যর্থ হয়েছে (${res.statusCode})');
        }
      }
    } catch (e) {
      setState(() => _error = 'সার্ভার সমস্যা: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final role = auth.role ?? 'Caregiver';
    final isElderly = role == 'Elderly';

    String displayRole = role;
    Color roleColor = AppTheme.primary;
    if (role == 'Elderly') {
      displayRole = context.isBn ? 'বয়োজ্যেষ্ঠ (Elderly)' : 'Elderly';
      roleColor = const Color(0xFFD97706);
    } else if (role == 'Caregiver') {
      displayRole = context.isBn ? 'সেবাকারী (Caregiver)' : 'Caregiver';
      roleColor = AppTheme.primary;
    } else if (role == 'Admin') {
      displayRole = context.isBn ? 'সিস্টেম অ্যাডমিন' : 'Admin';
      roleColor = const Color(0xFF7C3AED);
    }

    final familyCode = _profileData?['family_code'];
    final spaceName = _profileData?['care_space_name'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('আমার প্রোফাইল (My Profile)', 'My Profile'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [
          LanguageToggle(),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 600,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 40,
                              backgroundColor: roleColor.withValues(alpha: 0.15),
                              child: Text(
                                (_firstNameCtrl.text.isNotEmpty ? _firstNameCtrl.text[0] : 'U').toUpperCase(),
                                style: TextStyle(
                                  color: roleColor,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '${_firstNameCtrl.text} ${_lastNameCtrl.text}'.trim(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _emailCtrl.text,
                              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: roleColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: roleColor.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                displayRole,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: roleColor,
                                ),
                              ),
                            ),
                            if (familyCode != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Iconsax.key, size: 16, color: Color(0xFF0F766E)),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${context.t("কেয়ার স্পেস:", "Space:")} ${spaceName != null ? "$spaceName ($familyCode)" : familyCode}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0F766E),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () {
                                        Clipboard.setData(ClipboardData(text: familyCode));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(context.t('কোড কপি করা হয়েছে!', 'Code copied!')),
                                            backgroundColor: AppTheme.primary,
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                      child: const Icon(Iconsax.copy, size: 16, color: Color(0xFF0F766E)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Success or Error banner
                      if (_error != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFCA5A5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Iconsax.info_circle, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: const TextStyle(color: Colors.red, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (_successMsg != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF6EE7B7)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Iconsax.tick_circle, color: Color(0xFF059669), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _successMsg!,
                                  style: const TextStyle(color: Color(0xFF065F46), fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Personal Information Form Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Iconsax.user_edit, color: AppTheme.primary, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  context.t('ব্যক্তিগত তথ্য সম্পাদনা', 'Edit Personal Information'),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _firstNameCtrl,
                                    decoration: InputDecoration(
                                      labelText: context.t('নামের প্রথম অংশ *', 'First Name *'),
                                      prefixIcon: const Icon(Iconsax.user, size: 18),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _lastNameCtrl,
                                    decoration: InputDecoration(
                                      labelText: context.t('শেষ অংশ', 'Last Name'),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: context.t('ফোন নম্বর', 'Phone Number'),
                                prefixIcon: const Icon(Iconsax.call, size: 18),
                                hintText: '017XXXXXXXX',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _emailCtrl,
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: context.t('ইমেইল ঠিকানা (পরিবর্তনযোগ্য নয়)', 'Email Address (Read Only)'),
                                prefixIcon: const Icon(Iconsax.sms, size: 18),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Elderly Special Details Card
                      if (isElderly) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Iconsax.health, color: Color(0xFFD97706), size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    context.t('স্বাস্থ্য ও কেয়ার লেভেল', 'Health & Care Level'),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                initialValue: _careLevel,
                                decoration: InputDecoration(
                                  labelText: context.t('কেয়ার লেভেল', 'Care Level'),
                                  prefixIcon: const Icon(Iconsax.shield_tick, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'Needs Reminder',
                                    child: Text(context.t('নিয়মিত রিমাইন্ডার প্রয়োজন', 'Needs Reminder')),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Independent',
                                    child: Text(context.t('স্বাভাবিক ও স্বাধীন', 'Independent')),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Full Monitor',
                                    child: Text(context.t('সার্বক্ষণিক নজরদারি প্রয়োজন', 'Full Monitor')),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _careLevel = val);
                                },
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _medicalNotesCtrl,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: context.t('স্বাস্থ্য নোট বা সমস্যা', 'Medical Notes / Condition'),
                                  prefixIcon: const Icon(Iconsax.document_text, size: 18),
                                  hintText: context.t('যেমন: হালকা স্মৃতিভ্রম, উচ্চ রক্তচাপ', 'e.g. Mild memory loss, hypertension'),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Password Change Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => setState(() => _showPasswordSection = !_showPasswordSection),
                              child: Row(
                                children: [
                                  const Icon(Iconsax.lock, color: Color(0xFF475569), size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      context.t('পাসওয়ার্ড পরিবর্তন করুন (ঐচ্ছিক)', 'Change Password (Optional)'),
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                    ),
                                  ),
                                  Icon(
                                    _showPasswordSection ? Iconsax.arrow_up_2 : Iconsax.arrow_down_1,
                                    size: 18,
                                    color: const Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ),
                            if (_showPasswordSection) ...[
                              const SizedBox(height: 16),
                              TextField(
                                controller: _currentPassCtrl,
                                obscureText: _obscureCurrent,
                                decoration: InputDecoration(
                                  labelText: context.t('বর্তমান পাসওয়ার্ড', 'Current Password'),
                                  prefixIcon: const Icon(Iconsax.key, size: 18),
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscureCurrent ? Iconsax.eye_slash : Iconsax.eye, size: 18),
                                    onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                                  ),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _newPassCtrl,
                                obscureText: _obscureNew,
                                decoration: InputDecoration(
                                  labelText: context.t('নতুন পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)', 'New Password (min 6 chars)'),
                                  prefixIcon: const Icon(Iconsax.lock, size: 18),
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscureNew ? Iconsax.eye_slash : Iconsax.eye, size: 18),
                                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                                  ),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _confirmPassCtrl,
                                obscureText: true,
                                decoration: InputDecoration(
                                  labelText: context.t('নতুন পাসওয়ার্ড নিশ্চিত করুন', 'Confirm New Password'),
                                  prefixIcon: const Icon(Iconsax.shield_tick, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Save Button
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _handleUpdate,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 2,
                          ),
                          icon: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : const Icon(Iconsax.tick_circle, size: 20),
                          label: Text(
                            context.t('পরিবর্তন সংরক্ষণ করুন (Save Changes)', 'Save Changes'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
