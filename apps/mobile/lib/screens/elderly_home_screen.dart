import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../auth_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import 'dart:convert';
import 'elderly_ask_screen.dart';
import 'elderly_record_memory_screen.dart';
import 'elderly_medicines_today_screen.dart';
import 'elderly_timeline_screen.dart';
import 'my_profile_screen.dart';
import '../services/notification_service.dart';
import '../services/offline_cache_service.dart';
import '../locale_state.dart';

class ElderlyHomeScreen extends StatefulWidget {
  const ElderlyHomeScreen({super.key});

  @override
  State<ElderlyHomeScreen> createState() => _ElderlyHomeScreenState();
}

class _ElderlyHomeScreenState extends State<ElderlyHomeScreen> {
  Map<String, dynamic>? _nextMedicine;
  bool _speakAnswers = true;
  bool _loading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadNextMedicine();
  }

  void _scheduleRemindersForMedicines(List logs) {
    for (final med in logs) {
      if (med['status'] == 'Pending' && med['time_of_day'] != null) {
        try {
          final timeParts = med['time_of_day'].toString().split(':');
          if (timeParts.length >= 2) {
            final hour = int.parse(timeParts[0]);
            final minute = int.parse(timeParts[1]);
            final id = (med['id'] ?? med['log_id'] ?? 1) as int;
            NotificationService().scheduleMedicineReminder(
              id: id,
              medicineName: med['name'] ?? med['medicine_name'] ?? 'ওষুধ',
              dosage: med['dosage'] ?? '১টি',
              hour: hour,
              minute: minute,
            );
          }
        } catch (_) {}
      }
    }
  }

  Future<void> _loadNextMedicine() async {
    try {
      final response = await ApiClient.get('/medicines/today');
      if (response.statusCode == 200) {
        final List logs = jsonDecode(response.body);
        await OfflineCacheService.cacheTodayMedicines(logs);
        _scheduleRemindersForMedicines(logs);
        final pending = logs.where((l) => l['status'] == 'Pending').toList();
        if (mounted) {
          setState(() {
            _nextMedicine = pending.isNotEmpty ? pending.first : null;
            _isOffline = false;
            _loading = false;
          });
        }
        return;
      }
    } catch (_) {
      // Offline fallback: load cached medicines from local storage
      final cachedLogs = await OfflineCacheService.getCachedTodayMedicines();
      if (cachedLogs.isNotEmpty) {
        final pending = cachedLogs.where((l) => l['status'] == 'Pending').toList();
        if (mounted) {
          setState(() {
            _nextMedicine = pending.isNotEmpty ? pending.first : null;
            _isOffline = true;
            _loading = false;
          });
          return;
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  void _markNextMedicineTaken() async {
    if (_nextMedicine == null) return;
    final logId = _nextMedicine!['log_id'] ?? _nextMedicine!['id'];
    final res = await ApiClient.post('/medicines/$logId/taken', {});
    if (res.statusCode == 200 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('ওষুধ খাওয়া সম্পন্ন হয়েছে! ভালো থাকুন।', 'Medication marked as taken! Stay well.')),
          backgroundColor: AppTheme.success,
        ),
      );
      _loadNextMedicine();
    }
  }

  void _triggerSos() async {
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.warning_2, size: 38, color: AppTheme.dangerSOS),
            ),
            const SizedBox(height: 16),
            Text(
              context.t('জরুরি সাহায্য চাইবেন?', 'Need Emergency Assistance?'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              context.t('হ্যাঁ চাপলে আপনার সেবাকারী ও পরিবারের কাছে তাৎক্ষণিক অ্যালার্ট চলে যাবে।', 'Tapping yes will notify your family and caregivers immediately.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.dangerSOS,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  context.t('হ্যাঁ, সাহায্য পাঠান (Send SOS)', 'Yes, Send Emergency Alert'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  context.t('না, ভুল হয়েছে (Cancel)', 'No, Cancel'),
                  style: const TextStyle(fontSize: 16, color: AppTheme.textMuted),
                ),
              ),
            )
          ],
        ),
      ),
    );

    if (confirm == true) {
      final response = await ApiClient.post('/alerts/sos', {});
      NotificationService().showInstantNotification(
        id: 999,
        title: context.t('জরুরি সহায়তা (SOS)', 'Emergency Help (SOS)'),
        body: context.t('আপনার পরিবার ও সেবাকারীকে জরুরি অ্যালার্ট পাঠানো হয়েছে!', 'Emergency alert sent to your family & caregivers!'),
      );
      if (response.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t('আপনার পরিবার ও সেবাকারীকে জরুরি অ্যালার্ট পাঠানো হয়েছে!', 'Emergency alert sent to your family & caregivers!')),
            backgroundColor: AppTheme.dangerSOS,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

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
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();
    final firstName = auth.user?['first_name'] ?? 'রহীম সাহেব';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.health_and_safety_rounded, color: AppTheme.primaryDark, size: 22),
            ),
            const SizedBox(width: 10),
            const Text('CareMind', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          ],
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: Icon(
              _speakAnswers ? Iconsax.volume_high : Iconsax.volume_cross,
              color: _speakAnswers ? AppTheme.primary : const Color(0xFF94A3B8),
            ),
            tooltip: _speakAnswers
                ? context.t('ভয়েস চালু আছে', 'Voice enabled')
                : context.t('ভয়েস বন্ধ', 'Voice disabled'),
            onPressed: () {
              setState(() => _speakAnswers = !_speakAnswers);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_speakAnswers
                      ? context.t('ভয়েস উত্তর চালু করা হয়েছে', 'Voice answer enabled')
                      : context.t('ভয়েস উত্তর বন্ধ করা হয়েছে', 'Voice answer disabled')),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Iconsax.user, color: AppTheme.primaryDark),
            tooltip: context.t('আমার প্রোফাইল', 'My Profile'),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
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
                    '$firstName (${context.t("বয়োজ্যেষ্ঠ", "Elderly")})',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13.5),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Iconsax.user_edit, color: AppTheme.primary),
              title: Text(context.t('আমার প্রোফাইল (My Profile)', 'My Profile')),
              subtitle: Text(
                context.t('নিজের তথ্য ও পাসওয়ার্ড পরিবর্তন', 'View & edit your profile'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.health, color: Color(0xFF0284C7)),
              title: Text(context.t('আজকের ওষুধসমূহ', 'Today\'s Medicines')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyMedicinesTodayScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.calendar_1, color: Color(0xFFD97706)),
              title: Text(context.t('স্মৃতি ও গুরুত্বপূর্ণ তথ্য', 'Memory Timeline')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyTimelineScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.call, color: AppTheme.dangerSOS),
              title: Text(context.t('জরুরি সহায়তা (SOS)', 'Emergency Help')),
              onTap: () {
                Navigator.pop(context);
                _triggerSos();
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
          maxWidth: 520,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Personalized Greeting Banner
                Container(
                  padding: const EdgeInsets.all(20),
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
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Iconsax.user, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t('শুভ দিন, $firstName 👋', 'Good Day, $firstName 👋'),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.t('আজ আপনাকে কীভাবে সাহায্য করতে পারি?', 'How can I help you today?'),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Offline Mode Badge
                if (_isOffline)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Iconsax.wifi_square, size: 18, color: Color(0xFFD97706)),
                        const SizedBox(width: 8),
                        Text(
                          context.t('অফলাইন মোড (সংরক্ষিত ওষুধ দেখাচ্ছে)', 'Offline Mode (Showing saved medicines)'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                        ),
                      ],
                    ),
                  ),

                // Next Medicine Card
                if (_nextMedicine != null) ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB), // Warm amber background
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Iconsax.clock, color: Color(0xFFD97706), size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.t('পরবর্তী ওষুধের সময় হয়েছে:', 'Upcoming Medication:'),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFB45309)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_nextMedicine!['medicine_name']} (${_nextMedicine!['time_of_day']})',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF78350F)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _markNextMedicineTaken,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD97706),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            icon: const Icon(Iconsax.tick_circle, size: 18),
                            label: Text(
                              context.t('ওষুধ খেয়েছি (Mark as Taken)', 'Mark as Taken'),
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ] else if (!_loading) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.tick_circle, color: Color(0xFF059669), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.t('আজকের কোনো ওষুধ বাকি নেই! আপনি সুস্থ আছেন।', 'No pending medicines for today! Stay healthy.'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF065F46)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // Action Hero Cards
                _buildActionCard(
                  context,
                  title: context.t('জিজ্ঞাসা করুন', 'Ask CareMind'),
                  subtitle: context.t('আমার চশমা কোথায়? চাবি কোথায় রেখেছি? ইত্যাদি', 'Where are my glasses? Where did I keep keys?'),
                  badge: context.t('ভয়েস ও টেক্সট AI', 'Voice & Text AI'),
                  gradient: const [Color(0xFF0D9488), Color(0xFF14B8A6)],
                  icon: Iconsax.microphone,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ElderlyAskScreen(speakAnswer: _speakAnswers)),
                  ),
                ),
                const SizedBox(height: 14),

                _buildActionCard(
                  context,
                  title: context.t('মনে রাখুন', 'Save Memory'),
                  subtitle: context.t('নতুন কথা বা কোনো জিনিস রাখার স্থান সংরক্ষণ করুন', 'Store where items are kept or personal reminders'),
                  badge: context.t('স্মৃতি ভান্ডার', 'Memory Bank'),
                  gradient: const [Color(0xFF4F46E5), Color(0xFF6366F1)],
                  icon: Iconsax.book_saved,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ElderlyRecordMemoryScreen()),
                  ),
                ),
                const SizedBox(height: 14),

                _buildActionCard(
                  context,
                  title: context.t('আজকের ওষুধ', "Today's Medicine"),
                  subtitle: context.t('সকাল, দুপুর ও রাতের ওষুধের শিডিউল দেখুন', 'View morning, noon & night medication schedule'),
                  badge: context.t('ওষুধ ট্র্যাকার', 'Medicine Tracker'),
                  gradient: const [Color(0xFF0284C7), Color(0xFF38BDF8)],
                  icon: Iconsax.health,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ElderlyMedicinesTodayScreen()),
                    );
                    _loadNextMedicine();
                  },
                ),

                const SizedBox(height: 24),

                // Emergency SOS Banner Button
                InkWell(
                  onTap: _triggerSos,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFECDD3), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE11D48).withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE11D48),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Iconsax.warning_2, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.t('জরুরি সাহায্য (SOS Alert)', 'Emergency Help (SOS Alert)'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF9F1239),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.t('বিপদ হলে এক চাপে পরিবারের কাছে বার্তা পাঠান', 'One-touch emergency alert to family & caregivers'),
                                style: const TextStyle(fontSize: 13, color: Color(0xFFBE123C)),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Iconsax.arrow_right_3, size: 16, color: Color(0xFF9F1239)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String badge,
    required List<Color> gradient,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: gradient.first.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: gradient.first.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: gradient.first,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Iconsax.arrow_right_3, size: 16, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
