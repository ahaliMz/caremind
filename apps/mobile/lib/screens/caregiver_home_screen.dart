import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../auth_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';
import '../services/emergency_alarm_service.dart';
import '../services/fcm_service.dart';
import 'dart:convert';
import 'caregiver_alerts_screen.dart';
import 'caregiver_medicine_manager_screen.dart';
import 'caregiver_memory_bank_screen.dart';
import 'caregiver_members_screen.dart';
import 'caregiver_elderly_detail_screen.dart';
import 'caregiver_add_reminder_screen.dart';
import 'caregiver_adherence_report_screen.dart';
import 'elderly_ask_screen.dart';
import 'my_profile_screen.dart';
import '../widgets/emergency_medical_card_dialog.dart';

class CaregiverHomeScreen extends StatefulWidget {
  const CaregiverHomeScreen({super.key});

  @override
  State<CaregiverHomeScreen> createState() => _CaregiverHomeScreenState();
}

class _CaregiverHomeScreenState extends State<CaregiverHomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  int _dosesTaken = 0, _dosesPending = 0;
  int _activeAlerts = 0;
  int _totalMemoriesCount = 0;
  List _latestMemories = [];
  List _members = [];
  Map<String, dynamic>? _careSpace;
  Map<String, dynamic>? _dailySummary;
  bool _aiOffline = false;
  bool _loading = true;
  List _elderlyList = [];
  Map<String, dynamic>? _selectedElderly;
  List _healthReminders = [];
  Timer? _sosPollTimer;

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
          AppButton(
            text: ctx.t('লগআউট করুন', 'Log Out'),
            type: AppButtonType.danger,
            isFullWidth: false,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            minHeight: 40,
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDashboard();
    _startSosPolling();
    FcmService().init(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _checkActiveSosAlerts();
      _loadDashboard();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sosPollTimer?.cancel();
    _sosPollTimer = null;
    EmergencyAlarmService().stopAlarm();
    super.dispose();
  }

  void _startSosPolling() {
    _sosPollTimer?.cancel();
    // Poll every 5 seconds for immediate emergency SOS detection
    _sosPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _checkActiveSosAlerts();
    });
  }

  bool _isPollingSos = false;

  Future<void> _checkActiveSosAlerts() async {
    if (!mounted || _isPollingSos) return;
    _isPollingSos = true;
    try {
      final res = await ApiClient.get('/alerts');
      if (res.statusCode == 200 && mounted) {
        final List alerts = jsonDecode(res.body);
        final activeSos = alerts
            .where((a) =>
                a['status'] == 'Active' &&
                a['alert_type'] == 'SOS' &&
                !EmergencyAlarmService().isAcknowledged(a['id']))
            .toList();

        final totalActive = alerts
            .where((a) => a['status'] == 'Active' && !EmergencyAlarmService().isAcknowledged(a['id']))
            .length;
        if (totalActive != _activeAlerts) {
          setState(() {
            _activeAlerts = totalActive;
          });
        }

        if (activeSos.isNotEmpty) {
          final latestSos = activeSos.first;
          EmergencyAlarmService().triggerAlarm(
            context: context,
            alert: latestSos,
            onAcknowledge: (alertId) async {
              try {
                await ApiClient.post('/alerts/$alertId/ack', {});
                if (mounted) {
                  _loadDashboard();
                }
              } catch (_) {}
            },
          );
        }
      }
    } catch (_) {
    } finally {
      _isPollingSos = false;
    }
  }

  Future<void> _fetchElderlyDashboardData(int elderlyId) async {
    try {
      final responses = await Future.wait([
        ApiClient.get('/medicines/today?elderly_id=$elderlyId'),
        ApiClient.get('/summaries/today?elderly_id=$elderlyId'),
        ApiClient.get('/alerts?elderly_id=$elderlyId'),
        ApiClient.get('/care-spaces/current/reminders?elderly_id=$elderlyId'),
      ]);

      if (!mounted) return;

      final medRes = responses[0];
      final sumRes = responses[1];
      final alertRes = responses[2];
      final remRes = responses[3];

      setState(() {
        if (medRes.statusCode == 200) {
          final List meds = jsonDecode(medRes.body);
          _dosesTaken = meds.where((m) => m['status'] == 'Taken' || m['status'] == 'Taken Late').length;
          _dosesPending = meds.where((m) => m['status'] == 'Pending').length;
        }

        if (sumRes.statusCode == 200) {
          final data = jsonDecode(sumRes.body);
          _dailySummary = data['summary'];
        }

        if (alertRes.statusCode == 200) {
          final List alerts = jsonDecode(alertRes.body);
          _activeAlerts = alerts.where((a) => a['status'] == 'Active').length;
        }

        if (remRes.statusCode == 200) {
          _healthReminders = jsonDecode(remRes.body);
        }
      });
    } catch (_) {}
  }

  Future<void> _loadDashboard() async {
    try {
      // 1. Fetch elderly list first so we know who is selected
      final elderlyRes = await ApiClient.get('/care-spaces/current/elderly-list');
      if (elderlyRes.statusCode == 200) {
        final List list = jsonDecode(elderlyRes.body);
        _elderlyList = list;
        if (_elderlyList.isNotEmpty) {
          if (_selectedElderly == null || !_elderlyList.any((e) => e['id'] == _selectedElderly!['id'])) {
            _selectedElderly = _elderlyList.first;
          }
        } else {
          _selectedElderly = null;
        }
      }

      final int? activeElderlyId = _selectedElderly?['id'];

      // 2. Fetch all dashboard data
      final responses = await Future.wait([
        activeElderlyId != null
            ? ApiClient.get('/medicines/today?elderly_id=$activeElderlyId')
            : ApiClient.get('/medicines/today'),
        activeElderlyId != null
            ? ApiClient.get('/alerts?elderly_id=$activeElderlyId')
            : ApiClient.get('/alerts'),
        ApiClient.get('/memories?limit=3&exclude_image=1'),
        ApiClient.get('/care-spaces/current/members'),
        ApiClient.get('/care-spaces/current'),
        activeElderlyId != null
            ? ApiClient.get('/summaries/today?elderly_id=$activeElderlyId')
            : ApiClient.get('/summaries/today'),
        activeElderlyId != null
            ? ApiClient.get('/care-spaces/current/reminders?elderly_id=$activeElderlyId')
            : ApiClient.get('/care-spaces/current/reminders'),
        ApiClient.get('/health'),
      ]);

      if (!mounted) return;

      final medRes = responses[0];
      final alertRes = responses[1];
      final memRes = responses[2];
      final memsRes = responses[3];
      final spaceRes = responses[4];
      final sumRes = responses[5];
      final remRes = responses[6];
      final healthRes = responses[7];

      // Doses
      if (medRes.statusCode == 200) {
        final List meds = jsonDecode(medRes.body);
        _dosesTaken = meds.where((m) => m['status'] == 'Taken' || m['status'] == 'Taken Late').length;
        _dosesPending = meds.where((m) => m['status'] == 'Pending').length;
      }

      // Alerts
      if (alertRes.statusCode == 200) {
        final List alerts = jsonDecode(alertRes.body);
        _activeAlerts = alerts
            .where((a) => a['status'] == 'Active' && !EmergencyAlarmService().isAcknowledged(a['id']))
            .length;
        final activeSos = alerts
            .where((a) =>
                a['status'] == 'Active' &&
                a['alert_type'] == 'SOS' &&
                !EmergencyAlarmService().isAcknowledged(a['id']))
            .toList();
        if (activeSos.isNotEmpty) {
          final latestSos = activeSos.first;
          EmergencyAlarmService().triggerAlarm(
            context: context,
            alert: latestSos,
            onAcknowledge: (alertId) async {
              try {
                await ApiClient.post('/alerts/$alertId/ack', {});
                if (mounted) {
                  _loadDashboard();
                }
              } catch (_) {}
            },
          );
        }
      }

      // Memories
      if (memRes.statusCode == 200) {
        _latestMemories = jsonDecode(memRes.body);
        final headerCount = memRes.headers['x-total-count'];
        _totalMemoriesCount = headerCount != null ? (int.tryParse(headerCount) ?? _latestMemories.length) : _latestMemories.length;
      }

      // Members
      if (memsRes.statusCode == 200) {
        _members = jsonDecode(memsRes.body);
      }

      // Care Space
      if (spaceRes.statusCode == 200) {
        _careSpace = jsonDecode(spaceRes.body);
      }

      // Daily Summary
      if (sumRes.statusCode == 200) {
        final data = jsonDecode(sumRes.body);
        _dailySummary = data['summary'];
      }

      // Health Reminders
      if (remRes.statusCode == 200) {
        _healthReminders = jsonDecode(remRes.body);
      }

      // AI Engine Health
      if (healthRes.statusCode == 200) {
        final hData = jsonDecode(healthRes.body);
        _aiOffline = (hData['ai'] == 'offline');
      } else {
        _aiOffline = false;
      }
    } catch (_) {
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
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: _currentIndex == 1
            ? Text(
                context.t('ওষুধ ব্যবস্থাপনা', 'Medicine Manager'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              )
            : _currentIndex == 2
                ? Text(
                    context.t('স্মৃতি ব্যাংক', 'Memory Bank'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  )
                : _currentIndex == 3
                    ? Text(
                        context.t('আরও অপশন', 'More Options'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.t('কেয়ারগিভার ড্যাশবোর্ড', 'Caregiver Dashboard'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                          ),
                          Text(
                            context.t('স্বাগতম, $caregiverName', 'Welcome, $caregiverName'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
        actions: [
          const LanguageToggle(),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            icon: const Icon(Iconsax.magicpen, size: 20, color: AppTheme.primaryDark),
            tooltip: context.t('ভয়েস AI সহকারী', 'Voice AI Assistant'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ElderlyAskScreen(
                    elderlyId: _selectedElderly?['id'],
                    isCaregiverMode: true,
                  ),
                ),
              ).then((_) => _loadDashboard());
            },
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            icon: const Icon(Iconsax.refresh, size: 21),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: () {
              setState(() => _loading = true);
              _loadDashboard();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 680,
          child: _buildCurrentTab(context, auth, caregiverName),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(
            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x0F0D9488),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
                icon: const Icon(Iconsax.home_2, size: 22),
                activeIcon: const Icon(Iconsax.home_25, size: 22),
                label: context.t('হোম', 'Home'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Iconsax.health, size: 22),
                activeIcon: const Icon(Iconsax.health5, size: 22),
                label: context.t('ওষুধ', 'Medicine'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Iconsax.gallery, size: 22),
                activeIcon: const Icon(Iconsax.gallery5, size: 22),
                label: context.t('স্মৃতি', 'Memory'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Iconsax.element_4, size: 22),
                activeIcon: const Icon(Iconsax.element_45, size: 22),
                label: context.t('আরও', 'More'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTab(BuildContext context, AuthState auth, String caregiverName) {
    switch (_currentIndex) {
      case 1:
        return CaregiverMedicineManagerScreen(
          isTab: true,
          initialElderlyId: _selectedElderly?['id'],
        );
      case 2:
        return CaregiverMemoryBankScreen(
          isTab: true,
          initialElderlyId: _selectedElderly?['id'],
        );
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
          // Top Box: Connected Elderly Members in Care Space
          // Select Elderly Profile Box (matches user screenshot)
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
                      Expanded(
                        child: Text(
                          context.t('প্রবীণ সদস্য নির্বাচন করুন:', 'Select Elderly Profile:'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
                        ),
                      ),
                      if (_selectedElderly != null)
                        InkWell(
                          onTap: () => EmergencyMedicalCardDialog.show(context, _selectedElderly!),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.medical_services_rounded, color: Color(0xFFDC2626), size: 13),
                                const SizedBox(width: 4),
                                Text(
                                  context.t('মেডিকেল কার্ড (ICE)', 'Medical ID'),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB91C1C),
                                  ),
                                ),
                              ],
                            ),
                          ),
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
                              child: isSelected
                                  ? const Icon(Icons.check, size: 12, color: AppTheme.primaryDark)
                                  : Text(
                                      (eld['first_name']?[0] ?? 'E').toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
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
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF1E293B),
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                            onSelected: (val) {
                              if (val && _selectedElderly?['id'] != eld['id']) {
                                setState(() => _selectedElderly = eld);
                                _fetchElderlyDashboardData(eld['id']);
                              }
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
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.t('দৈনিক স্বাস্থ্য রিমাইন্ডার', 'Daily Health Reminders'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0F172A)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CaregiverAddReminderScreen(
                                initialElderlyId: _selectedElderly?['id'],
                                elderlyList: _elderlyList,
                              ),
                            ),
                          );
                          if (updated == true && mounted) {
                            _loadDashboard();
                          }
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Text(
                            '${_healthReminders.length} ${context.t("টি • পরিচালনা", "Active • Manage")}',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                          ),
                        ),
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
                                    'এআই ইঞ্জিন অফলাইন - সিস্টেম ফলব্যাক মোডে চলছে',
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
                                          '$_activeAlerts Emergency Alerts Active!',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                          border: Border.all(color: const Color(0xFF0D9488).withValues(alpha: 0.35)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D9488).withValues(alpha: 0.05),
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
                                    context.t('পারিবারিক কানেক্ট কোড', 'Family Connect Code'),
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
                                    content: Text(context.t('কোড কপি হয়েছে: $code', 'Family code copied: $code')),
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
                              value: '$_totalMemoriesCount',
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
                      const SizedBox(height: 16),

                      // Daily AI Summary Card
                      if (_dailySummary != null && _dailySummary!['summary_text'] != null)
                        Container(
                          padding: const EdgeInsets.all(20),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFCCFBF1), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0D9488).withValues(alpha: 0.06),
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
                                    context.t('দৈনিক কেয়ার সারাংশ', 'Daily AI Care Summary'),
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
                                Expanded(
                                  child: Text(
                                    context.t('সাম্প্রতিক স্মৃতিসমূহ', 'Latest Memories'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () async {
                                    final changed = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CaregiverMemoryBankScreen(
                                          initialElderlyId: _selectedElderly?['id'],
                                          openAddOnStart: true,
                                        ),
                                      ),
                                    );
                                    if (changed == true && mounted) {
                                      _loadDashboard();
                                    }
                                  },
                                  icon: const Icon(Iconsax.add_circle, size: 16, color: AppTheme.primary),
                                  label: Text(context.t('যোগ করুন', 'Add'), style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    final changed = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CaregiverMemoryBankScreen(
                                          initialElderlyId: _selectedElderly?['id'],
                                        ),
                                      ),
                                    );
                                    if (changed == true && mounted) {
                                      _loadDashboard();
                                    }
                                  },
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
                      const SizedBox(height: 24),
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
            color: Colors.black.withValues(alpha: 0.02),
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
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CaregiverElderlyDetailScreen(
                    elderlyId: _selectedElderly?['id'],
                  ),
                ),
              ),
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
              icon: Iconsax.book_saved,
              iconColor: const Color(0xFF4F46E5),
              iconBg: const Color(0xFFEEF2FF),
              title: context.t('বয়োজ্যেষ্ঠের জন্য স্মৃতি যোগ করুন', 'Add Memory for Elderly'),
              subtitle: context.t('গুরুত্বপূর্ণ তথ্য, ছবি ও নোট সংরক্ষণ করুন', 'Save helpful info, photos & notes'),
              onTap: () async {
                final changed = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaregiverMemoryBankScreen(
                      initialElderlyId: _selectedElderly?['id'],
                      openAddOnStart: true,
                    ),
                  ),
                );
                if (changed == true && mounted) {
                  _loadDashboard();
                }
              },
            ),
            _buildMoreDivider(),
            _buildMoreTile(
              icon: Iconsax.clock,
              iconColor: const Color(0xFFD97706),
              iconBg: const Color(0xFFFEF3C7),
              title: context.t('স্বাস্থ্য রিমাইন্ডার ও অ্যালার্ম', 'Health Reminders & Alarms'),
              subtitle: context.t('রিমাইন্ডার দেখুন, যোগ করুন ও পরিচালনা করুন', 'View, create & manage alarms'),
              onTap: () async {
                final updated = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaregiverAddReminderScreen(
                      initialElderlyId: _selectedElderly?['id'],
                      elderlyList: _elderlyList,
                    ),
                  ),
                );
                if (updated == true && mounted) {
                  _loadDashboard();
                }
              },
            ),
            _buildMoreDivider(),
            _buildMoreTile(
              icon: Iconsax.document_text,
              iconColor: const Color(0xFF2563EB),
              iconBg: const Color(0xFFDBEAFE),
              title: context.t('ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট', 'Clinical Adherence Report'),
              subtitle: context.t('ওষুধ সেবনের হিস্ট্রি ও সারাংশ', 'Adherence history & summary'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CaregiverAdherenceReportScreen(
                    elderlyId: _selectedElderly?['id'],
                    elderlyName: '${_selectedElderly?['first_name'] ?? ''} ${_selectedElderly?['last_name'] ?? ''}'.trim(),
                    elderlyList: _elderlyList,
                  ),
                ),
              ),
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
                  context.t('কেয়ারমাইন্ড • এআই চালিত ডিজিটাল পরিচর্যা সহকারী', 'CareMind • AI Powered Digital Care Assistant'),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
