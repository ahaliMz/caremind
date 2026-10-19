import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';
import 'dart:convert';

class CaregiverMembersScreen extends StatefulWidget {
  const CaregiverMembersScreen({super.key});

  @override
  State<CaregiverMembersScreen> createState() => _CaregiverMembersScreenState();
}

class _CaregiverMembersScreenState extends State<CaregiverMembersScreen> {
  List _members = [];
  Map<String, dynamic>? _careSpace;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);
    try {
      final spaceRes = await ApiClient.get('/care-spaces/current');
      if (spaceRes.statusCode == 200 && mounted) {
        _careSpace = jsonDecode(spaceRes.body);
      }

      final res = await ApiClient.get('/care-spaces/current/members');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _members = jsonDecode(res.body);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'Elderly':
        return const Color(0xFFD97706);
      case 'Caregiver':
        return AppTheme.primary;
      case 'Admin':
        return const Color(0xFF7C3AED);
      default:
        return const Color(0xFF475569);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('কেয়ার স্পেস সদস্যবৃন্দ (Members)', 'Care Space Members'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Iconsax.refresh),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: _loadMembers,
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 600,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadMembers,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Header Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D9488).withOpacity(0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Iconsax.people, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _careSpace?['name'] ?? context.t('আমাদের কেয়ার স্পেস', 'Our Care Space'),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    context.t(
                                      'মোট সক্রিয় সদস্য: ${_members.length} জন',
                                      'Total active members: ${_members.length}',
                                    ),
                                    style: TextStyle(fontSize: 13.5, color: Colors.white.withOpacity(0.9)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Family Connect Code Card (For linking Elderly & other Caregivers)
                      Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Iconsax.key, color: AppTheme.primary, size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  context.t('পারিবারিক কানেক্ট কোড (Family Code)', 'Family Connect Code'),
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    _careSpace?['family_code'] ?? 'CARE-${_careSpace?['id'] ?? '...'}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F766E),
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () {
                                      final code = _careSpace?['family_code'] ?? 'CARE-${_careSpace?['id'] ?? ''}';
                                      Clipboard.setData(ClipboardData(text: code));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(context.t('কোড কপি করা হয়েছে: $code', 'Family code copied: $code')),
                                          backgroundColor: AppTheme.primary,
                                        ),
                                      );
                                    },
                                    icon: const Icon(Iconsax.copy, size: 16),
                                    label: Text(context.t('কপি করুন', 'Copy Code')),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.primary,
                                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.t(
                                '💡 নতুন বয়োজ্যেষ্ঠ (Elderly) অথবা অন্য সেবাকারী সাইন-আপ করার সময় এই কোডটি দিলেই স্বয়ংক্রিয়ভাবে আপনার সাথে যুক্ত হয়ে যাবেন।',
                                '💡 When a new Elderly or Caregiver signs up, entering this code will instantly connect them to this Care Space.',
                              ),
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B), height: 1.4),
                            ),
                          ],
                        ),
                      ),

                      // Member Cards
                      ..._members.map((m) {
                        final role = m['role'] ?? 'Member';
                        final roleColor = _getRoleColor(role);
                        final fullName = '${m['first_name'] ?? ''} ${m['last_name'] ?? ''}'.trim();
                        final email = m['email'] ?? '';

                        String displayRole = role;
                        if (context.isBn) {
                          if (role == 'Elderly') displayRole = 'বয়োজ্যেষ্ঠ';
                          if (role == 'Caregiver') displayRole = 'সেবাকারী';
                          if (role == 'Admin') displayRole = 'অ্যাডমিন';
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: roleColor.withOpacity(0.15),
                                child: Text(
                                  (m['first_name']?[0] ?? 'U').toUpperCase(),
                                  style: TextStyle(color: roleColor, fontWeight: FontWeight.w800, fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fullName.isNotEmpty ? fullName : context.t('ব্যবহারকারী', 'User'),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      email.isNotEmpty ? email : context.t('অ্যাক্টিভ সদস্য', 'Active Member'),
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: roleColor.withOpacity(0.3)),
                                ),
                                child: Text(
                                  displayRole,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: roleColor),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}