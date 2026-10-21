import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import 'dart:convert';
import '../locale_state.dart';

import '../services/offline_cache_service.dart';

class ElderlyMedicinesTodayScreen extends StatefulWidget {
  const ElderlyMedicinesTodayScreen({super.key});

  @override
  State<ElderlyMedicinesTodayScreen> createState() => _ElderlyMedicinesTodayScreenState();
}

class _ElderlyMedicinesTodayScreenState extends State<ElderlyMedicinesTodayScreen> {
  List _logs = [];
  bool _loading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final response = await ApiClient.get('/medicines/today');
      if (response.statusCode == 200 && mounted) {
        final List logs = jsonDecode(response.body);
        await OfflineCacheService.cacheTodayMedicines(logs);
        setState(() {
          _logs = logs;
          _isOffline = false;
          _loading = false;
        });
        return;
      }
    } catch (_) {
      final cached = await OfflineCacheService.getCachedTodayMedicines();
      if (cached.isNotEmpty && mounted) {
        setState(() {
          _logs = cached;
          _isOffline = true;
          _loading = false;
        });
        return;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _confirm(int id, String status) async {
    await ApiClient.post('/medicines/logs/$id/confirm', {'status': status});
    _loadLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(context.t('আজকের ওষুধের তালিকা', "Today's Medicines"), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: const [LanguageToggle()],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 520,
          child: Column(
            children: [
              if (_isOffline)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFEF3C7),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off_rounded, size: 16, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.t('অফলাইন মোড: সংরক্ষিত ডেটা দেখানো হচ্ছে', 'Offline mode: Showing cached data'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _logs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Iconsax.tick_circle, size: 64, color: Colors.green.shade400),
                                const SizedBox(height: 16),
                                Text(
                                  context.t('আজকের কোনো ওষুধ নেই', 'No medicines scheduled for today'),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        final isPending = log['status'] == 'Pending';
                        final isTaken = log['status'] == 'Taken' || log['status'] == 'Taken Late';
                        final isSkipped = log['status'] == 'Skipped';

                        Color statusColor = const Color(0xFFD97706);
                        String statusText = context.t('বাকি আছে (Pending)', 'Pending');
                        if (isTaken) {
                          statusColor = const Color(0xFF059669);
                          statusText = context.t('খাওয়া হয়েছে (Taken)', 'Taken');
                        } else if (isSkipped) {
                          statusColor = const Color(0xFFDC2626);
                          statusText = context.t('বাদ দেওয়া হয়েছে (Skipped)', 'Skipped');
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isPending ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0),
                              width: isPending ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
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
                                      color: statusColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(Iconsax.health, color: statusColor, size: 26),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          log['medicine_name'] ?? 'ওষুধের নাম',
                                          style: const TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${context.t("ডোজ", "Dose")}: ${log['dosage']} • ${context.t("সময়", "Time")}: ${log['time_of_day']}',
                                          style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      statusText,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (isPending) ...[
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => _confirm(log['id'], 'Taken'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        icon: const Icon(Iconsax.tick_circle, size: 18),
                                        label: Text(context.t('খেয়েছি', 'Taken'), style: const TextStyle(fontWeight: FontWeight.w700)),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _confirm(log['id'], 'Skipped'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(0xFF64748B),
                                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        icon: const Icon(Iconsax.close_circle, size: 18),
                                        label: Text(context.t('বাদ দিন', 'Skip')),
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
            ],
          ),
        ),
      ),
    );
  }
}
