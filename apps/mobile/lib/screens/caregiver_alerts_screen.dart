import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';
import '../services/emergency_alarm_service.dart';
import '../services/offline_ai_assistant.dart';
import 'dart:convert';

class CaregiverAlertsScreen extends StatefulWidget {
  const CaregiverAlertsScreen({super.key});

  @override
  State<CaregiverAlertsScreen> createState() => _CaregiverAlertsScreenState();
}

class _CaregiverAlertsScreenState extends State<CaregiverAlertsScreen> {
  List _alerts = [];
  bool _loading = true;
  final Set<int> _acknowledgingIds = {};

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.get('/alerts');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _alerts = jsonDecode(res.body);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _ackAlert(int id, {String alertType = 'SOS'}) async {
    if (_acknowledgingIds.contains(id)) return;

    // 1. Instantaneous optimistic update (0ms delay)
    if (alertType == 'SOS') {
      EmergencyAlarmService().markAcknowledged(id);
    } else {
      EmergencyAlarmService().stopAlarm();
    }
    setState(() {
      _acknowledgingIds.add(id);
      final index = _alerts.indexWhere((a) => a['id'] == id && a['alert_type'] == alertType);
      if (index != -1) {
        _alerts[index]['status'] = 'Acknowledged';
      }
    });

    // 2. Immediate feedback SnackBar without waiting for network roundtrip
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.t('অ্যালার্টটি গ্রহণ করা হয়েছে', 'Alert acknowledged successfully'),
        ),
        backgroundColor: AppTheme.success,
        duration: const Duration(seconds: 2),
      ),
    );

    // 3. Asynchronous background network sync
    try {
      String endpoint = '/alerts/$id/ack';
      if (alertType == 'Confusion') {
        endpoint = '/alerts/confusion/$id/ack';
      } else if (alertType == 'MissedDose') {
        endpoint = '/alerts/missed/$id/ack';
      }
      final res = await ApiClient.post(endpoint, {});
      if (res.statusCode != 200 && mounted) {
        // Revert on failure
        setState(() {
          final index = _alerts.indexWhere((a) => a['id'] == id && a['alert_type'] == alertType);
          if (index != -1) {
            _alerts[index]['status'] = 'Active';
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t('অ্যালার্ট গ্রহণে সমস্যা হয়েছে', 'Failed to acknowledge alert')),
            backgroundColor: AppTheme.dangerSOS,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          final index = _alerts.indexWhere((a) => a['id'] == id && a['alert_type'] == alertType);
          if (index != -1) {
            _alerts[index]['status'] = 'Active';
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _acknowledgingIds.remove(id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('জরুরি অ্যালার্ট কেন্দ্র', 'Emergency Alerts Center'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Iconsax.refresh),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: _loadAlerts,
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 680,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadAlerts,
                  child: _alerts.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(22),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFECFDF5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Iconsax.shield_tick, size: 58, color: Color(0xFF059669)),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  context.t('সব নিরাপদ • কোনো সক্রিয় অ্যালার্ট নেই', 'All safe • No active alerts'),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  context.t(
                                    'বয়োজ্যেষ্ঠরা কোনো SOS চাপলে বা স্মৃতি বিভ্রান্তি দেখা দিলে এখানে তাৎক্ষণিক অ্যালার্ট পাবেন।',
                                    'Instant alerts will appear here if an SOS is pressed or confusion is detected.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _alerts.length,
                          itemBuilder: (ctx, index) {
                            final a = _alerts[index];
                            final isActive = a['status'] == 'Active';
                            final alertType = a['alert_type']?.toString() ?? 'SOS';
                            final isConfusion = alertType == 'Confusion';
                            final isMissedDose = alertType == 'MissedDose';
                            final patientName = '${a['first_name'] ?? ''} ${a['last_name'] ?? ''}'.trim();

                            final Color themeColor = isActive
                                ? ((isConfusion || isMissedDose) ? const Color(0xFFD97706) : AppTheme.dangerSOS)
                                : const Color(0xFF64748B);

                            final Color bgColor = isActive
                                ? ((isConfusion || isMissedDose) ? const Color(0xFFFFFBEB) : const Color(0xFFFFF1F2))
                                : Colors.white;

                            final Color borderColor = isActive
                                ? ((isConfusion || isMissedDose) ? const Color(0xFFFDE68A) : const Color(0xFFFECDD3))
                                : const Color(0xFFE2E8F0);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: borderColor, width: isActive ? 1.5 : 1),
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
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: themeColor.withValues(alpha: 0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isActive
                                              ? (isConfusion ? Iconsax.info_circle : Iconsax.warning_2)
                                              : Iconsax.tick_circle,
                                          color: themeColor,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              isConfusion
                                                  ? context.t(
                                                      'স্মৃতি বিভ্রান্তি অ্যালার্ট: ${a['topic_name'] ?? 'বিষয়'}',
                                                      'Memory Confusion Alert: ${a['topic_name'] ?? 'Topic'}',
                                                    )
                                                  : isMissedDose
                                                      ? context.t(
                                                          'মিসড ওষুধ: ${a['topic_name'] ?? 'ওষুধ'}',
                                                          'Missed Dose: ${a['topic_name'] ?? 'Medicine'}',
                                                        )
                                                      : context.t(
                                                          'জরুরি সাহায্য বার্তা ($patientName)',
                                                          'Emergency Help ($patientName)',
                                                        ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 16.5,
                                                fontWeight: FontWeight.w700,
                                                color: isActive ? ((isConfusion || isMissedDose) ? const Color(0xFF78350F) : const Color(0xFF9F1239)) : const Color(0xFF0F172A),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              isActive
                                                  ? context.t('সক্রিয় নোটিফিকেশন • জরুরি মনোযোগ প্রয়োজন', 'Active notification • Needs attention')
                                                  : context.t('এই অ্যালার্টটির সমাধান করা হয়েছে', 'This alert has been resolved'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: isActive ? themeColor : const Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isActive ? themeColor : const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isActive ? context.t('সক্রিয়', 'Active') : context.t('গৃহীত', 'Ack'),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: isActive ? Colors.white : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isConfusion) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFFDE68A)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Iconsax.info_circle, size: 18, color: Color(0xFFD97706)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              context.t(
                                                'গত ২৪ ঘণ্টায় একই বিষয়ে ${a['question_count'] ?? 3} বার প্রশ্ন করেছেন। ডিমেনশিয়া/স্মৃতিবিলোপ সংক্রান্ত লক্ষণ হতে পারে।',
                                                'Asked about the same topic ${a['question_count'] ?? 3} times in 24 hours. May indicate memory confusion.',
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 13, color: Color(0xFF92400E)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (isMissedDose) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFFDE68A)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Iconsax.health, size: 18, color: Color(0xFFD97706)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              context.t(
                                                '$patientName-এর "${a['topic_name']}" (${a['dosage'] ?? '১ ডোজ'}) সেবনের সময় অতিক্রান্ত হয়েছে।',
                                                '$patientName missed "${a['topic_name']}" (${a['dosage'] ?? '1 dose'}).',
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 13, color: Color(0xFF92400E)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (isActive) ...[
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        if ((a['patient_phone'] ?? '').toString().trim().isNotEmpty) ...[
                                          OutlinedButton.icon(
                                            onPressed: () => OfflineAiAssistant.dialPhone(a['patient_phone']?.toString()),
                                            icon: const Icon(Iconsax.call, size: 18, color: Color(0xFF0F766E)),
                                            label: Text(
                                              context.t('কল', 'Call'),
                                              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(color: Color(0xFF0D9488)),
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                        ],
                                        Expanded(
                                          child: AppButton(
                                            text: context.t('ব্যবস্থা গ্রহণ করুন', 'Acknowledge & Take Action'),
                                            icon: const Icon(Iconsax.tick_circle, size: 18, color: Colors.white),
                                            isLoading: _acknowledgingIds.contains(a['id']),
                                            type: (isConfusion || isMissedDose) ? AppButtonType.warning : AppButtonType.danger,
                                            onPressed: () => _ackAlert(a['id'], alertType: alertType),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                ),
        ),
      ),
    );
  }
}
