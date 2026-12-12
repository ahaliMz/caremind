import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import 'dart:convert';
import '../locale_state.dart';

import '../services/offline_cache_service.dart';
import '../services/notification_service.dart';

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

  List<dynamic> _withPendingMeds(List<dynamic> baseLogs, List<dynamic> pendingMeds) {
    final mapped = pendingMeds.whereType<Map>().map((m) {
      final times = (m['schedule_times'] as List?)?.join(', ') ?? '';
      return <String, dynamic>{
        'medicine_name': m['name'] ?? '',
        'dosage': (m['dosage'] ?? '').toString().isNotEmpty ? m['dosage'] : '-',
        'time_of_day': times.isNotEmpty ? times : '--:--',
        'status': 'PendingSync',
        'is_pending_sync': true,
      };
    }).toList();
    return [...mapped, ...baseLogs];
  }

  Future<void> _loadLogs() async {
    final pendingMeds = await OfflineCacheService.getPendingMedicines();
    try {
      // Same timezone as the home screen, so both agree on which day "today" is.
      final response = await ApiClient.get('/medicines/today?tz_offset_minutes=${DateTime.now().timeZoneOffset.inMinutes}');
      if (response.statusCode == 200 && mounted) {
        final List logs = jsonDecode(response.body);
        await OfflineCacheService.cacheTodayMedicines(logs);
        setState(() {
          _logs = _withPendingMeds(logs, pendingMeds);
          _isOffline = false;
          _loading = false;
        });
        return;
      }
    } catch (_) {}

    final cached = await OfflineCacheService.getCachedTodayMedicines();
    if ((cached.isNotEmpty || pendingMeds.isNotEmpty) && mounted) {
      setState(() {
        _logs = _withPendingMeds(cached, pendingMeds);
        _isOffline = true;
        _loading = false;
      });
      return;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _confirm(int id, String status) async {
    final res = await ApiClient.post('/medicines/logs/$id/confirm', {'status': status});
    if (!mounted) return;
    if (res.statusCode != 200) {
      // The patient must know the dose was NOT recorded, otherwise the caregiver gets a
      // missed-dose alert for a medicine that was actually taken.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ApiClient.isOffline(res)
              ? context.t('ইন্টারনেট নেই, তাই রেকর্ড করা যায়নি। সংযোগ পেলে আবার চাপুন।', 'No internet: not recorded. Please tap again when online.')
              : context.t('রেকর্ড করা যায়নি। আবার চেষ্টা করুন।', 'Could not record. Please try again.')),
          backgroundColor: AppTheme.dangerSOS,
        ),
      );
      return;
    }
    _loadLogs();
  }

  Future<void> _addMedicine() async {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController(text: context.t('১টি ট্যাবলেট', '1 tablet'));
    final instrCtrl = TextEditingController();
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);
    bool saving = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          final timeStr = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Iconsax.add_circle, color: AppTheme.primaryDark),
                    const SizedBox(width: 10),
                    Text(
                      ctx.t('নতুন ওষুধ যোগ করুন', 'Add New Medicine'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: ctx.t('ওষুধের নাম (যেমন: নাপা)', 'Medicine Name')),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dosageCtrl,
                  decoration: InputDecoration(labelText: ctx.t('ডোজ / পরিমাণ', 'Dosage')),
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showTimePicker(context: ctx, initialTime: selectedTime);
                    if (picked != null) setSheetState(() => selectedTime = picked);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.clock, color: AppTheme.primaryDark, size: 20),
                        const SizedBox(width: 10),
                        Text('${ctx.t('খাওয়ার সময়', 'Time')}: $timeStr', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Text(ctx.t('পরিবর্তন', 'Change'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: instrCtrl,
                  decoration: InputDecoration(labelText: ctx.t('নির্দেশনা (ঐচ্ছিক)', 'Instructions (Optional)')),
                ),
                const SizedBox(height: 18),
                AppButton(
                  text: ctx.t('ওষুধ সেভ করুন', 'Save Medicine'),
                  isLoading: saving,
                  onPressed: saving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          setSheetState(() => saving = true);
                          final payload = {
                            'name': name,
                            'dosage': dosageCtrl.text.trim(),
                            'instructions': instrCtrl.text.trim(),
                            'schedule_times': [timeStr],
                            'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
                          };
                          final res = await ApiClient.post('/medicines', payload);
                          if (!ctx.mounted) return;
                          final isBn = ctx.isBn;
                          if (res.statusCode == 200 || res.statusCode == 201) {
                            final body = jsonDecode(res.body);
                            // Alarm IDs are 200000 + schedule id everywhere else in the app
                            // (home sync, FCM sync, cancel); using the medicine id here made
                            // alarms of different medicines overwrite each other.
                            final created = (body['created_schedules'] as List?) ?? const [];
                            for (final s in created) {
                              final schedId = int.tryParse('${s['schedule_id'] ?? 0}') ?? 0;
                              if (schedId <= 0) continue;
                              await NotificationService().scheduleMedicineReminder(
                                id: 200000 + schedId,
                                medicineName: name,
                                dosage: dosageCtrl.text.trim(),
                                hour: selectedTime.hour,
                                minute: selectedTime.minute,
                                isBn: isBn,
                              );
                            }
                            if (ctx.mounted) Navigator.pop(ctx, true);
                          } else if (ApiClient.isOffline(res)) {
                            await OfflineCacheService.queuePendingMedicine(payload);
                            await NotificationService().scheduleMedicineReminder(
                              // Offline-only alarms live in their own range (300000+) so the
                              // stale-alarm cleanup for real schedules never cancels them.
                              id: 300000 + (DateTime.now().millisecondsSinceEpoch % 50000),
                              medicineName: name,
                              dosage: dosageCtrl.text.trim(),
                              hour: selectedTime.hour,
                              minute: selectedTime.minute,
                              isBn: isBn,
                            );
                            if (ctx.mounted) Navigator.pop(ctx, false);
                          } else {
                            setSheetState(() => saving = false);
                            String msg = ctx.t('ওষুধ সেভ করা যায়নি। আবার চেষ্টা করুন।', 'Could not save the medicine. Please try again.');
                            try {
                              final err = jsonDecode(res.body)['error'];
                              if (err is String && err.isNotEmpty) msg = err;
                            } catch (_) {}
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppTheme.dangerSOS));
                            }
                          }
                        },
                ),
              ],
            ),
          );
        },
      ),
    );

    if (!mounted) return;
    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('নতুন ওষুধ যোগ ও অ্যালার্ম সেট হয়েছে।', 'Medicine saved & alarm set.'))),
      );
      _loadLogs();
    } else if (saved == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('অফলাইনে সংরক্ষিত হয়েছে — নেট এলে সার্ভারে যুক্ত হবে।', 'Saved offline — will sync when online.'))),
      );
      _loadLogs();
    }
  }

  Future<void> _editMedicine(Map log) async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('অফলাইনে এডিট করা যাবে না।', 'Cannot edit while offline.'))),
      );
      return;
    }
    final medId = log['medicine_id'];
    if (medId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('সার্ভার আপডেটের জন্য রিফ্রেশ করুন।', 'Please refresh first.'))),
      );
      return;
    }

    final nameCtrl = TextEditingController(text: log['medicine_name']?.toString() ?? '');
    final dosageCtrl = TextEditingController(text: log['dosage']?.toString() ?? '');
    final instrCtrl = TextEditingController(text: log['instructions']?.toString() ?? '');
    final parsedRecord = NotificationService.parseTimeOfDay(log['time_of_day']?.toString());
    TimeOfDay selectedTime = parsedRecord != null
        ? TimeOfDay(hour: parsedRecord.hour, minute: parsedRecord.minute)
        : const TimeOfDay(hour: 9, minute: 0);
    bool saving = false;

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            final timeStr = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}';
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Iconsax.edit_2, color: AppTheme.primaryDark),
                      const SizedBox(width: 10),
                      Text(
                        context.t('ওষুধ সম্পাদনা করুন', 'Edit Medicine'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: context.t('ওষুধের নাম', 'Medicine Name'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dosageCtrl,
                    decoration: InputDecoration(
                      labelText: context.t('ডোজ / পরিমাণ', 'Dosage'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(context: ctx, initialTime: selectedTime);
                      if (picked != null) {
                        setSheetState(() => selectedTime = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.clock, color: AppTheme.primaryDark, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            '${context.t('খাওয়ার সময়', 'Time')}: $timeStr',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                          ),
                          const Spacer(),
                          Text(
                            context.t('পরিবর্তন', 'Change'),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instrCtrl,
                    decoration: InputDecoration(
                      labelText: context.t('নির্দেশনা (ঐচ্ছিক)', 'Instructions (Optional)'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    text: context.t('আপডেট সংরক্ষণ করুন', 'Save Changes'),
                    isLoading: saving,
                    type: AppButtonType.primary,
                    onPressed: saving
                        ? null
                        : () async {
                            final name = nameCtrl.text.trim();
                            if (name.isEmpty) return;
                            setSheetState(() => saving = true);
                            final res = await ApiClient.patch('/medicines/$medId', {
                              'name': name,
                              'dosage': dosageCtrl.text.trim(),
                              'instructions': instrCtrl.text.trim(),
                              'time_of_day': timeStr,
                              'schedule_id': log['schedule_id'],
                              'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
                            });
                            if (!ctx.mounted) return;
                            final isBn = ctx.isBn;
                            if (res.statusCode == 200) {
                              final schedId = int.tryParse('${log['schedule_id'] ?? 0}') ?? 0;
                              if (schedId > 0) {
                                await NotificationService().scheduleMedicineReminder(
                                  id: 200000 + schedId,
                                  medicineName: name,
                                  dosage: dosageCtrl.text.trim(),
                                  hour: selectedTime.hour,
                                  minute: selectedTime.minute,
                                  isBn: isBn,
                                );
                              }
                              if (ctx.mounted) Navigator.pop(ctx, true);
                            } else {
                              setSheetState(() => saving = false);
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(ctx.t('আপডেট ব্যর্থ হয়েছে।', 'Failed to update.'))),
                              );
                            }
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('ওষুধের তথ্য আপডেট হয়েছে।', 'Medicine updated.'))),
      );
      _loadLogs();
    }
  }

  Future<void> _deleteMedicine(Map log) async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('অফলাইনে ডিলিট করা যাবে না।', 'Cannot delete while offline.'))),
      );
      return;
    }
    final medId = log['medicine_id'];
    if (medId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.t('ওষুধ মুছে ফেলুন', 'Delete Medicine')),
        content: Text(
          context.t(
            'আপনি কি "${log['medicine_name'] ?? ''}" ওষুধটি তালিকা থেকে মুছে ফেলতে চান?',
            'Delete "${log['medicine_name'] ?? ''}" from your schedule?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.t('না', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.dangerSOS),
            child: Text(context.t('হ্যাঁ, মুছুন', 'Delete')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final res = await ApiClient.delete('/medicines/$medId');
    if (!mounted) return;
    if (res.statusCode == 200) {
      final schedId = int.tryParse('${log['schedule_id'] ?? 0}') ?? 0;
      if (schedId > 0) {
        await NotificationService().cancelNotification(200000 + schedId);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('ওষুধটি মুছে ফেলা হয়েছে।', 'Medicine deleted.'))),
      );
      _loadLogs();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('মুছে ফেলা যায়নি।', 'Failed to delete medicine.'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(context.t('আজকের ওষুধের তালিকা', "Today's Medicines"), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Iconsax.add_circle, color: AppTheme.primaryDark, size: 25),
            tooltip: context.t('নতুন ওষুধ যোগ করুন', 'Add Medicine'),
            onPressed: _addMedicine,
          ),
        ],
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
                        final isPendingSync = log['is_pending_sync'] == true;
                        final isPending = !isPendingSync && log['status'] == 'Pending';
                        final isMissed = !isPendingSync && log['status'] == 'Missed';
                        final isTaken = log['status'] == 'Taken' || log['status'] == 'Taken Late';
                        final isSkipped = log['status'] == 'Skipped';

                        Color statusColor = const Color(0xFFD97706);
                        String statusText = context.t('বাকি আছে', 'Pending');
                        if (isPendingSync) {
                          statusColor = const Color(0xFF0284C7);
                          statusText = context.t('সিঙ্ক অপেক্ষমাণ', 'Pending Sync');
                        } else if (isTaken) {
                          statusColor = const Color(0xFF059669);
                          statusText = log['status'] == 'Taken Late'
                              ? context.t('দেরিতে খাওয়া', 'Taken late')
                              : context.t('খাওয়া হয়েছে', 'Taken');
                        } else if (isSkipped) {
                          statusColor = const Color(0xFF64748B);
                          statusText = context.t('বাদ দেওয়া হয়েছে', 'Skipped');
                        } else if (isMissed) {
                          statusColor = const Color(0xFFDC2626);
                          statusText = context.t('মিস হয়েছে', 'Missed');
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
                                color: Colors.black.withValues(alpha: 0.03),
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
                                      color: statusColor.withValues(alpha: 0.12),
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
                                          log['medicine_name'] ?? context.t('ওষুধের নাম', 'Medicine Name'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${context.t("ডোজ", "Dose")}: ${log['dosage'] ?? ''}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                        ),
                                        // Time on its own line so it is never cut off by the status chip.
                                        Text(
                                          '${context.t("সময়", "Time")}: ${log['time_of_day'] ?? ''}',
                                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.12),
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
                                  if (!isPendingSync)
                                    PopupMenuButton<String>(
                                    tooltip: context.t('এডিট / ডিলিট', 'Edit / Delete'),
                                    icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 22),
                                    onSelected: (action) {
                                      if (action == 'edit') {
                                        _editMedicine(Map<String, dynamic>.from(log as Map));
                                      } else if (action == 'delete') {
                                        _deleteMedicine(Map<String, dynamic>.from(log as Map));
                                      }
                                    },
                                    itemBuilder: (ctx) => [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            const Icon(Iconsax.edit_2, size: 18, color: AppTheme.primaryDark),
                                            const SizedBox(width: 10),
                                            Text(context.t('এডিট করুন', 'Edit')),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            const Icon(Iconsax.trash, size: 18, color: AppTheme.dangerSOS),
                                            const SizedBox(width: 10),
                                            Text(
                                              context.t('ডিলিট করুন', 'Delete'),
                                              style: const TextStyle(color: AppTheme.dangerSOS),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (isPending) ...[
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: AppButton(
                                        text: context.t('খেয়েছি', 'Taken'),
                                        icon: const Icon(Iconsax.tick_circle, size: 18, color: Colors.white),
                                        type: AppButtonType.primary,
                                        onPressed: () => _confirm(log['id'], 'Taken'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: AppButton(
                                        text: context.t('বাদ দিন', 'Skip'),
                                        icon: const Icon(Iconsax.close_circle, size: 18, color: Color(0xFF64748B)),
                                        type: AppButtonType.secondary,
                                        onPressed: () => _confirm(log['id'], 'Skipped'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              if (isMissed) ...[
                                const SizedBox(height: 16),
                                AppButton(
                                  text: context.t('দেরিতে খেয়েছি', 'Took it late'),
                                  icon: const Icon(Iconsax.tick_circle, size: 18, color: Colors.white),
                                  type: AppButtonType.primary,
                                  onPressed: () => _confirm(log['id'], 'Taken Late'),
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
