import 'package:flutter/material.dart';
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
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);
    try {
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
      case 'Doctor':
        return const Color(0xFF0284C7);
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
            icon: const Icon(Icons.refresh_rounded),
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
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.groups_rounded, color: Colors.white, size: 30),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.t('রহিম উদ্দিনের কেয়ার স্পেস', "Rahim Uddin's Care Space"),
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
                          if (role == 'Doctor') displayRole = 'ডাক্তার';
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