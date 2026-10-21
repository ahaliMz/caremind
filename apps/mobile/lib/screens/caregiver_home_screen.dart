import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../auth_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';
import 'dart:convert';
import 'caregiver_alerts_screen.dart';
import 'caregiver_medicine_manager_screen.dart';
import 'caregiver_memory_bank_screen.dart';
import 'caregiver_members_screen.dart';
import 'caregiver_elderly_detail_screen.dart';
import 'caregiver_add_reminder_screen.dart';
import 'my_profile_screen.dart';

class CaregiverHomeScreen extends StatefulWidget {
  const CaregiverHomeScreen({super.key});

  @override
  State<CaregiverHomeScreen> createState() => _CaregiverHomeScreenState();
}

class _CaregiverHomeScreenState extends State<CaregiverHomeScreen> {
  int _currentIndex = 0;
  int _dosesTaken = 0, _dosesPending = 0;
  int _activeAlerts = 0;
  List _latestMemories = [];
  List _members = [];
  Map<String, dynamic>? _careSpace;
  Map<String, dynamic>? _dailySummary;
  bool _aiOffline = false;
  bool _loading = true;
  List _elderlyList = [];
  Map<String, dynamic>? _selectedElderly;
  List _healthReminders = [];

  void _confirmLogout(BuildContext context, AuthState auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.logout, color: Color(0xFFDC2626), size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              ctx.t('লগআউট নিশ্চিতকরণ', 'Confirm Logout'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          ctx.t(
            'আপনি কি নিশ্চিত যে আপনি CareMind অ্যাপ থেকে লগআউট করতে চান?',
            'Are you sure you want to log out from CareMind?',
          ),
          style: const TextStyle(fontSize: 14, color: Color(0xFF475569)),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              ctx.t('বাতিল', 'Cancel'),
              style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            child: Text(
              ctx.t('লগআউট করুন', 'Log Out'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      // Load doses
      final medRes = await ApiClient.get('/medicines/today');
      if (medRes.statusCode == 200) {
        final List meds = jsonDecode(medRes.body);
        _dosesTaken = meds.where((m) => m['status'] == 'Taken' || m['status'] == 'Taken Late').length;
        _dosesPending = meds.where((m) => m['status'] == 'Pending').length;
      }

      // Load alerts
      final alertRes = await ApiClient.get('/alerts');
      if (alertRes.statusCode == 200) {
        final List alerts = jsonDecode(alertRes.body);
        _activeAlerts = alerts.where((a) => a['status'] == 'Active').length;
      }

      // Load memories
      final memRes = await ApiClient.get('/memories?limit=3');
      if (memRes.statusCode == 200) {
        _latestMemories = jsonDecode(memRes.body);
      }

      // Load members
      final memsRes = await ApiClient.get('/care-spaces/current/members');
      if (memsRes.statusCode == 200) {
        _members = jsonDecode(memsRes.body);
      }

      // Load care space
      final spaceRes = await ApiClient.get('/care-spaces/current');
      if (spaceRes.statusCode == 200) {
        _careSpace = jsonDecode(spaceRes.body);
      }

      // Load Daily Summary
      final sumRes = await ApiClient.get('/summaries/today');
      if (sumRes.statusCode == 200) {
        final data = jsonDecode(sumRes.body);
        _dailySummary = data['summary'];
      }

      // Load all elderly members in care space
      try {
        final elderlyRes = await ApiClient.get('/care-spaces/current/elderly-list');
        if (elderlyRes.statusCode == 200) {
          final List list = jsonDecode(elderlyRes.body);
          _elderlyList = list;
          if (_selectedElderly == null && _elderlyList.isNotEmpty) {
            _selectedElderly = _elderlyList.first;
          }
        }
      } catch (_) {}

      // Load general health reminders
      try {
        final remRes = await ApiClient.get('/care-spaces/current/reminders');
        if (remRes.statusCode == 200) {
          _healthReminders = jsonDecode(remRes.body);
        }
      } catch (_) {}

      // Check AI Engine Health
      try {
        final healthRes = await ApiClient.get('/health');
        if (healthRes.statusCode == 200) {
          final hData = jsonDecode(healthRes.body);
          _aiOffline = (hData['ai'] == 'offline');
        } else {
          _aiOffline = true;
        }
      } catch (_) {
        _aiOffline = true;
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();
    final caregiverName = auth.user?['first_name'] ?? (context.isBn ? 'সেবাকারী' : 'Caregiver');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: _currentIndex == 1
            ? Text(
                context.t('ওষুধ ব্যবস্থাপনা (Medicine)', 'Medicine Manager'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              )
            : _currentIndex == 2
                ? Text(
                    context.t('স্মৃতি ব্যাংক (Memory Bank)', 'Memory Bank'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  )
                : _currentIndex == 3
                    ? Text(
                        context.t('আরও অপশন (More)', 'More Options'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.t('কেয়ারগিভার ড্যাশবোর্ড', 'Caregiver Dashboard'),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                          ),
                          Text(
                            context.t('স্বাগতম, $caregiverName', 'Welcome, $caregiverName'),
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Iconsax.refresh),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: () {
              setState(() => _loading = true);
              _loadDashboard();
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 12),
                  const Text('CareMind', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(
                    '$caregiverName (${context.t("সেবাকারী", "Caregiver")})',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13.5),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Iconsax.home_2, color: AppTheme.primary),
              title: Text(context.t('হোম ড্যাশবোর্ড', 'Home Dashboard')),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.health, color: Color(0xFF0284C7)),
              title: Text(context.t('ওষুধ ব্যবস্থাপনা', 'Medicine Manager')),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.gallery, color: Color(0xFF4F46E5)),
              title: Text(context.t('স্মৃতি ব্যাংক (Memory Bank)', 'Memory Bank')),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.user_edit, color: AppTheme.primary),
              title: Text(context.t('আমার প্রোফাইল (My Profile)', 'My Profile')),
              subtitle: Text(
                context.t('নিজের তথ্য দেখুন ও আপডেট করুন', 'View & edit your profile'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.user, color: Color(0xFF0F766E)),
              title: Text(context.t('বয়োজ্যেষ্ঠ প্রোফাইল', 'Elderly Profile')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverElderlyDetailScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.warning_2, color: AppTheme.dangerSOS),
              title: Text(context.t('জরুরি অ্যালার্ট কেন্দ্র', 'Alerts Center')),
              trailing: _activeAlerts > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerSOS,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$_activeAlerts', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                    )
                  : null,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAlertsScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.clock, color: Color(0xFFD97706)),
              title: Text(context.t('রিমাইন্ডার যোগ করুন', 'Add Reminder')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAddReminderScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.people, color: Color(0xFF059669)),
              title: Text(context.t('কেয়ার স্পেস সদস্যবৃন্দ', 'Care Space Members')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverMembersScreen()));
              },
            ),
            const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Iconsax.logout, color: Color(0xFFDC2626), size: 18),
              ),
              title: Text(
                context.t('লগআউট (Log Out)', 'Log Out'),
                style: const TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                context.t('অ্যাকাউন্ট থেকে প্রস্থান করুন', 'Sign out of your account'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(context, auth);
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 680,
          child: _buildCurrentTab(context, auth, caregiverName),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Iconsax.home_2),
              activeIcon: const Icon(Iconsax.home_25),
              label: context.t('হোম', 'Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Iconsax.health),
              activeIcon: const Icon(Iconsax.health5),
              label: context.t('ওষুধ', 'Medicine'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Iconsax.gallery),
              activeIcon: const Icon(Iconsax.gallery5),
              label: context.t('স্মৃতি', 'Memory'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Iconsax.element_4),
              activeIcon: const Icon(Iconsax.element_45),
              label: context.t('আরও', 'More'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab(BuildContext context, AuthState auth, String caregiverName) {
    switch (_currentIndex) {
      case 1:
        return const CaregiverMedicineManagerScreen(isTab: true);
      case 2:
        return const CaregiverMemoryBankScreen(isTab: true);
      case 3:
        return _buildMoreTab(context, auth, caregiverName);
      default:
        return _buildDashboardBody(context);
    }
  }

  Widget _buildDashboardBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Elderly Member Switcher
          if (_elderlyList.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Iconsax.user, size: 16, color: AppTheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        context.t('প্রবীণ সদস্য নির্বাচন করুন:', 'Select Elderly Profile:'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _elderlyList.map((eld) {
                        final isSelected = _selectedElderly != null && _selectedElderly!['id'] == eld['id'];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: CircleAvatar(
                              backgroundColor: isSelected ? Colors.white : AppTheme.primary,
                              child: Text(
                                (eld['first_name']?[0] ?? 'E').toUpperCase(),
                                style: TextStyle(
                                  color: isSelected ? AppTheme.primaryDark : Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            label: Text('${eld['first_name']} ${eld['last_name'] ?? ''}'.trim()),
                            selected: isSelected,
                            selectedColor: AppTheme.primary,
                            backgroundColor: const Color(0xFFF1F5F9),
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF1E293B),
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _selectedElderly = eld);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // General Health Reminders Card
          if (_healthReminders.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Iconsax.notification_bing, color: Color(0xFF16A34A), size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.t('দৈনিক স্বাস্থ্য রিমাইন্ডার', 'Daily Health Reminders'),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0F172A)),
                      ),
                      const Spacer(),
                      Text(
                        '${_healthReminders.length} ${context.t("টি সক্রিয়", "Active")}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._healthReminders.map((rem) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline_rounded, size: 18, color: Color(0xFF16A34A)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            rem['title'] ?? '',
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            rem['time_of_day'] ?? '',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ],

          // AI Status Banner
                      if (_aiOffline)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFED7AA)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Iconsax.cloud_cross, color: Color(0xFFEA580C), size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  context.t(
                                    'AI Engine Offline - সিস্টেম ফলব্যাক মোডে চলছে (Fallback active)',
                                    'AI Engine Offline - Running in fallback mode',
                                  ),
                                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFC2410C), fontSize: 13.5),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Urgent Alert Banner if any
                      if (_activeAlerts > 0)
                        InkWell(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAlertsScreen())),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFFECACA), width: 1.5),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: AppTheme.dangerSOS,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Iconsax.warning_2, color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.t(
                                          '$_activeAlerts টি জরুরি অ্যালার্ট সক্রিয়!',
                                          '$_activeAlerts Emergency Alert(s) Active!',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF991B1B),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        context.t(
                                          'এখনই দেখে ব্যবস্থা গ্রহণ করতে ট্যাপ করুন',
                                          'Tap to review and take action now',
                                        ),
                                        style: const TextStyle(fontSize: 13, color: Color(0xFFB91C1C)),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Iconsax.arrow_right_3, size: 16, color: Color(0xFF991B1B)),
                              ],
                            ),
                          ),
                        ),

                      // Family Connect Code Banner (Prominently accessible for Caregiver)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF0D9488).withOpacity(0.35)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D9488).withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D9488).withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Iconsax.key, color: Color(0xFF0D9488), size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.t('পারিবারিক কানেক্ট কোড (Family Code)', 'Family Connect Code'),
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    _careSpace?['family_code'] ?? 'CARE-${_careSpace?['id'] ?? '...'}',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F766E), letterSpacing: 0.8),
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                final code = _careSpace?['family_code'] ?? 'CARE-${_careSpace?['id'] ?? ''}';
                                Clipboard.setData(ClipboardData(text: code));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(context.t('কোড কপি হয়েছে: $code (বয়োজ্যেষ্ঠের সাথে শেয়ার করুন)', 'Copied: $code (Share with elderly)')),
                                    backgroundColor: AppTheme.primary,
                                  ),
                                );
                              },
                              icon: const Icon(Iconsax.copy, size: 15),
                              label: Text(context.t('কপি', 'Copy')),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: const Color(0xFF0D9488),
                                textStyle: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Metric Statistics Cards (Grid)
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: context.t('ওষুধ সম্পন্ন', 'Meds Taken'),
                              value: '$_dosesTaken',
                              subtitle: context.t('আজকের ডোজ', "Today's doses"),
                              color: const Color(0xFF059669),
                              icon: Iconsax.tick_circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: context.t('বাকি ওষুধ', 'Meds Pending'),
                              value: '$_dosesPending',
                              subtitle: context.t('আজকের ডোজ', "Today's doses"),
                              color: const Color(0xFFD97706),
                              icon: Iconsax.clock,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: context.t('মেমরি সংখ্যা', 'Total Memories'),
                              value: '${_latestMemories.length}',
                              subtitle: context.t('সংরক্ষিত স্মৃতি', 'Saved memories'),
                              color: const Color(0xFF4F46E5),
                              icon: Iconsax.gallery,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              title: context.t('সদস্য সংখ্যা', 'Space Members'),
                              value: '${_members.length}',
                              subtitle: context.t('কেয়ার স্পেস', 'Care Space'),
                              color: const Color(0xFF0D9488),
                              icon: Iconsax.people,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Quick Action Shortcut Row
                      Text(
                        context.t('দ্রুত অ্যাকশন (Quick Shortcuts):', 'Quick Shortcuts:'),
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildShortcutButton(
                              label: context.t('ওষুধ যোগ', 'Add Meds'),
                              icon: Iconsax.add_circle,
                              color: const Color(0xFF0284C7),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverMedicineManagerScreen())),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildShortcutButton(
                              label: context.t('রিমাইন্ডার', 'Reminder'),
                              icon: Iconsax.clock,
                              color: const Color(0xFFD97706),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAddReminderScreen())),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildShortcutButton(
                              label: context.t('মেমরি ব্যাংক', 'Memories'),
                              icon: Iconsax.gallery,
                              color: const Color(0xFF4F46E5),
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverMemoryBankScreen())),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Daily AI Summary Card
                      if (_dailySummary != null && _dailySummary!['summary_text'] != null)
                        Container(
                          padding: const EdgeInsets.all(20),
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFCCFBF1), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0D9488).withOpacity(0.06),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Iconsax.magicpen, color: AppTheme.primaryDark, size: 20),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    context.t('দৈনিক কেয়ার সারাংশ (Daily AI Summary)', 'Daily AI Care Summary'),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _dailySummary!['summary_text'] ?? '',
                                style: const TextStyle(fontSize: 14.5, height: 1.5, color: Color(0xFF334155)),
                              ),
                            ],
                          ),
                        ),

                      // Recent Memories Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  context.t('সাম্প্রতিক স্মৃতিসমূহ (Latest Memories)', 'Latest Memories'),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverMemoryBankScreen())),
                                  child: Text(context.t('সব দেখুন', 'View All')),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_latestMemories.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12.0),
                                child: Text(
                                  context.t('কোনো স্মৃতি এখনও যুক্ত করা হয়নি।', 'No memories added yet.'),
                                  style: const TextStyle(color: Color(0xFF94A3B8)),
                                ),
                              )
                            else
                              ..._latestMemories.map((m) => Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFF1F5F9)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Iconsax.book, size: 18, color: Color(0xFF6366F1)),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            m['raw_text'] ?? '',
                                            style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                          ],
                        ),
                      ),

                      // Care Space Members
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t('কেয়ার স্পেস সদস্যবৃন্দ (Care Space Members)', 'Care Space Members'),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _members.map((m) {
                                return Chip(
                                  avatar: CircleAvatar(
                                    backgroundColor: AppTheme.primary,
                                    child: Text(
                                      (m['first_name']?[0] ?? 'U').toUpperCase(),
                                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  label: Text('${m['first_name']} (${m['role']})'),
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
              Icon(icon, size: 20, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // TAB 4: MORE OPTIONS & SETTINGS SCREEN (সুন্দর মোর মেনু)
  // ----------------------------------------------------
  Widget _buildMoreTab(BuildContext context, AuthState auth, String caregiverName) {
    final phone = auth.user?['phone'] ?? auth.user?['email'] ?? '';
    final careSpaceName = _careSpace?['name'] ?? auth.user?['care_space_name'] ?? context.t('পরিবার কেয়ার স্পেস', 'Family Care Space');

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Profile Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D9488).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Text(
                    caregiverName.isNotEmpty ? caregiverName.substring(0, 1).toUpperCase() : 'C',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.primaryDark),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        caregiverName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        phone,
                        style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$careSpaceName • ${context.t("সেবাকারী", "Caregiver")}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.edit, color: Colors.white),
                  tooltip: context.t('প্রোফাইল সম্পাদনা', 'Edit Profile'),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 2. Section: পরিবার ও সেবা
          _buildMoreSectionHeader(context.t('পরিবার ও পরিচর্যা', 'Care & Family')),
          const SizedBox(height: 8),
          _buildMoreCard([
            _buildMoreTile(
              icon: Iconsax.user,
              iconColor: const Color(0xFF0F766E),
              iconBg: const Color(0xFFCCFBF1),
              title: context.t('বয়োজ্যেষ্ঠ প্রোফাইল', 'Elderly Profile'),
              subtitle: context.t('সংযুক্ত বয়োজ্যেষ্ঠের বিবরণ ও স্বাস্থ্য তথ্য', 'Elderly health & profile details'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverElderlyDetailScreen())),
            ),
            _buildMoreDivider(),
            _buildMoreTile(
              icon: Iconsax.people,
              iconColor: const Color(0xFF059669),
              iconBg: const Color(0xFFD1FAE5),
              title: context.t('কেয়ার স্পেস সদস্যবৃন্দ', 'Care Space Members'),
              subtitle: context.t('পরিবারের সদস্য ও ডাক্তার তালিকা', 'Family members and doctors'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverMembersScreen())),
            ),
            _buildMoreDivider(),
            _buildMoreTile(
              icon: Iconsax.warning_2,
              iconColor: AppTheme.dangerSOS,
              iconBg: const Color(0xFFFEE2E2),
              title: context.t('জরুরি অ্যালার্ট কেন্দ্র', 'Alerts Center'),
              subtitle: context.t('মিসড ওষুধ ও জরুরি সতর্কবার্তা', 'Missed medicines & urgent alerts'),
              trailingBadge: _activeAlerts > 0 ? '$_activeAlerts' : null,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAlertsScreen())),
            ),
          ]),
          const SizedBox(height: 18),

          // 3. Section: শিডিউল ও রিপোর্ট
          _buildMoreSectionHeader(context.t('শিডিউল ও ক্লিনিক্যাল রিপোর্ট', 'Schedule & Reports')),
          const SizedBox(height: 8),
          _buildMoreCard([
            _buildMoreTile(
              icon: Iconsax.clock,
              iconColor: const Color(0xFFD97706),
              iconBg: const Color(0xFFFEF3C7),
              title: context.t('রিমাইন্ডার যোগ করুন', 'Add Reminder'),
              subtitle: context.t('নতুন শিডিউল ও অ্যালার্ম তৈরি করুন', 'Create new alarms & reminders'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAddReminderScreen())),
            ),
            _buildMoreDivider(),
            _buildMoreTile(
              icon: Iconsax.document_text,
              iconColor: const Color(0xFF2563EB),
              iconBg: const Color(0xFFDBEAFE),
              title: context.t('ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট', 'Clinical Adherence Report'),
              subtitle: context.t('ওষুধ সেবনের হিস্ট্রি ও সারাংশ', 'Adherence history & summary'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.t('ক্লিনিক্যাল রিপোর্ট তৈরি হচ্ছে...', 'Generating clinical overview...')),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          ]),
          const SizedBox(height: 18),

          // 4. Section: নিরাপত্তা ও অ্যাকাউন্ট
          _buildMoreSectionHeader(context.t('অ্যাকাউন্ট ও নিরাপত্তা', 'Account & Security')),
          const SizedBox(height: 8),
          _buildMoreCard([
            _buildMoreTile(
              icon: Iconsax.user_edit,
              iconColor: AppTheme.primary,
              iconBg: const Color(0xFFE6FFFA),
              title: context.t('আমার প্রোফাইল ও পাসওয়ার্ড পরিবর্তন', 'My Profile & Change Password'),
              subtitle: context.t('ব্যক্তিগত তথ্য ও নিরাপত্তা সেটিংস', 'Personal info & security settings'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen())),
            ),
            _buildMoreDivider(),
            _buildMoreTile(
              icon: Iconsax.logout,
              iconColor: const Color(0xFFDC2626),
              iconBg: const Color(0xFFFEE2E2),
              title: context.t('লগআউট করুন', 'Log Out'),
              subtitle: context.t('ডিভাইস থেকে নিরাপদে প্রস্থান করুন', 'Sign out of your account'),
              isDestructive: true,
              onTap: () => _confirmLogout(context, auth),
            ),
          ]),
          const SizedBox(height: 24),

          // Version Footer
          Center(
            child: Column(
              children: [
                Text(
                  'CareMind • AI Powered Digital Assistant',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 2),
                Text(
                  'v1.0 • BUBT Capstone Project',
                  style: TextStyle(fontSize: 11, color: const Color(0xFFCBD5E1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMoreSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF64748B),
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildMoreCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMoreTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? trailingBadge,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            if (trailingBadge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.dangerSOS,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  trailingBadge,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreDivider() {
    return const Divider(height: 1, thickness: 1, indent: 56, endIndent: 14, color: Color(0xFFF1F5F9));
  }
}
