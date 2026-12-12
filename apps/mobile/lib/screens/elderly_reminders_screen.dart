import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';
import '../services/notification_service.dart';
import '../services/offline_cache_service.dart';

class ElderlyRemindersScreen extends StatefulWidget {
  const ElderlyRemindersScreen({super.key});

  @override
  State<ElderlyRemindersScreen> createState() => _ElderlyRemindersScreenState();
}

class _ElderlyRemindersScreenState extends State<ElderlyRemindersScreen> {
  List _reminders = [];
  bool _loading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.get('/care-spaces/current/reminders');
      if (res.statusCode == 200 && mounted) {
        final List list = jsonDecode(res.body);
        await OfflineCacheService.cacheHealthReminders(list);
        final pending = await OfflineCacheService.getPendingReminders();
        final merged = [
          ...pending.map((p) => {
                ...?p is Map ? Map<String, dynamic>.from(p) : null,
                'is_pending_sync': true,
              }),
          ...list,
        ];
        setState(() {
          _reminders = merged;
          _isOffline = false;
          _loading = false;
        });
        return;
      }
    } catch (_) {}

    final cached = await OfflineCacheService.getCachedHealthReminders();
    final pending = await OfflineCacheService.getPendingReminders();
    if (mounted) {
      setState(() {
        _reminders = [
          ...pending.map((p) => {
                ...?p is Map ? Map<String, dynamic>.from(p) : null,
                'is_pending_sync': true,
              }),
          ...cached,
        ];
        _isOffline = true;
        _loading = false;
      });
    }
  }

  Future<void> _openForm({Map? existing}) async {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?['title']?.toString() ?? '');
    final parsed = NotificationService.parseTimeOfDay(existing?['time_of_day']?.toString());
    TimeOfDay selectedTime = parsed != null
        ? TimeOfDay(hour: parsed.hour, minute: parsed.minute)
        : const TimeOfDay(hour: 9, minute: 0);
    String repeatVal = existing?['repeat_type']?.toString() ?? 'daily';
    if (!['daily', 'weekly', 'once'].contains(repeatVal)) repeatVal = 'daily';
    bool saving = false;

    final result = await showModalBottomSheet<String>(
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
                Text(
                  isEdit ? ctx.t('রিমাইন্ডার সম্পাদনা', 'Edit Reminder') : ctx.t('নতুন রিমাইন্ডার যোগ করুন', 'Add Reminder'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: ctx.t('কাজের নাম (যেমন: বিকালের হাঁটা)', 'Reminder Title'),
                  ),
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
                        Text('${ctx.t('সময়', 'Time')}: $timeStr', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Text(ctx.t('পরিবর্তন', 'Change'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: repeatVal,
                  items: [
                    DropdownMenuItem(value: 'daily', child: Text(ctx.t('প্রতিদিন', 'Daily'))),
                    DropdownMenuItem(value: 'weekly', child: Text(ctx.t('সাপ্তাহিক', 'Weekly'))),
                    DropdownMenuItem(value: 'once', child: Text(ctx.t('একবার', 'Once'))),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheetState(() => repeatVal = v);
                  },
                  decoration: InputDecoration(labelText: ctx.t('পুনরাবৃত্তি', 'Repeat')),
                ),
                const SizedBox(height: 18),
                AppButton(
                  text: isEdit ? ctx.t('আপডেট সংরক্ষণ করুন', 'Save Changes') : ctx.t('রিমাইন্ডার সেট করুন', 'Set Reminder'),
                  isLoading: saving,
                  onPressed: saving
                      ? null
                      : () async {
                          final cleanTitle = titleCtrl.text.trim();
                          if (cleanTitle.isEmpty) return;
                          setSheetState(() => saving = true);
                          final isBn = ctx.isBn;
                          final payload = {
                            'title': cleanTitle,
                            'time_of_day': timeStr,
                            'repeat_type': repeatVal,
                            'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
                          };
                          if (isEdit) {
                            final remId = existing['id'];
                            final res = await ApiClient.patch('/care-spaces/current/reminders/$remId', payload);
                            if (!ctx.mounted) return;
                            if (res.statusCode == 200) {
                              final parsedId = int.tryParse('$remId') ?? 0;
                              if (parsedId > 0) {
                                await NotificationService().scheduleHealthReminder(
                                  reminderId: parsedId,
                                  title: cleanTitle,
                                  hour: selectedTime.hour,
                                  minute: selectedTime.minute,
                                  repeatType: repeatVal,
                                  isBn: isBn,
                                );
                              }
                              if (ctx.mounted) Navigator.pop(ctx, 'saved');
                            } else {
                              setSheetState(() => saving = false);
                            }
                          } else {
                            final res = await ApiClient.post('/care-spaces/current/reminders', payload);
                            if (!ctx.mounted) return;
                            if (res.statusCode == 200 || res.statusCode == 201) {
                              final data = jsonDecode(res.body);
                              final remId = int.tryParse('${data['id'] ?? 0}') ?? 0;
                              if (remId > 0) {
                                await NotificationService().scheduleHealthReminder(
                                  reminderId: remId,
                                  title: cleanTitle,
                                  hour: selectedTime.hour,
                                  minute: selectedTime.minute,
                                  repeatType: repeatVal,
                                  isBn: isBn,
                                );
                              }
                              if (ctx.mounted) Navigator.pop(ctx, 'saved');
                            } else if (!ApiClient.isOffline(res)) {
                              // The server answered but refused (e.g. invalid time): queueing
                              // it would retry a request that can never succeed.
                              setSheetState(() => saving = false);
                              String msg = ctx.t('রিমাইন্ডার সেভ করা যায়নি। আবার চেষ্টা করুন।', 'Could not save the reminder. Please try again.');
                              try {
                                final err = jsonDecode(res.body)['error'];
                                if (err is String && err.isNotEmpty) msg = err;
                              } catch (_) {}
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(msg)));
                              }
                            } else {
                              await OfflineCacheService.queuePendingReminder(payload);
                              await NotificationService().scheduleHealthReminder(
                                reminderId: 250000 + (DateTime.now().millisecondsSinceEpoch % 50000),
                                title: cleanTitle,
                                hour: selectedTime.hour,
                                minute: selectedTime.minute,
                                repeatType: repeatVal,
                                isBn: isBn,
                              );
                              if (ctx.mounted) Navigator.pop(ctx, 'offline');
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

    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result == 'offline'
              ? context.t('অফলাইনে সেভ হয়েছে — নেট এলে সার্ভারে যুক্ত হবে।', 'Saved offline — will sync when online.')
              : context.t('রিমাইন্ডার সংরক্ষিত হয়েছে।', 'Reminder saved.')),
        ),
      );
      _loadReminders();
    }
  }

  Future<void> _deleteReminder(Map rem) async {
    final remId = int.tryParse('${rem['id'] ?? 0}') ?? 0;
    if (remId <= 0) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.t('রিমাইন্ডার মুছবেন?', 'Delete Reminder?')),
        content: Text(ctx.t('আপনি কি "${rem['title'] ?? ''}" রিমাইন্ডারটি বন্ধ করতে চান?', 'Remove "${rem['title'] ?? ''}"?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.t('না', 'Cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.dangerSOS),
            child: Text(ctx.t('হ্যাঁ, মুছুন', 'Delete')),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final res = await ApiClient.delete('/care-spaces/current/reminders/$remId');
    if (res.statusCode == 200 && mounted) {
      await NotificationService().cancelNotification(100000 + remId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('রিমাইন্ডার মুছে ফেলা হয়েছে।', 'Reminder removed.'))),
      );
      _loadReminders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(context.t('স্বাস্থ্য রিমাইন্ডার', 'Health Reminders'), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.add_circle, color: AppTheme.primaryDark, size: 25),
            tooltip: context.t('নতুন রিমাইন্ডার', 'Add Reminder'),
            onPressed: () => _openForm(),
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 540,
          child: Column(
            children: [
              if (_isOffline)
                Container(
                  width: double.infinity,
                  color: const Color(0xFFFEF3C7),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Text(
                    context.t('অফলাইন মোড: সংরক্ষিত রিমাইন্ডার দেখানো হচ্ছে', 'Offline mode: showing cached reminders'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                  ),
                ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _reminders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Iconsax.alarm, size: 54, color: AppTheme.textSubtle),
                                const SizedBox(height: 12),
                                Text(
                                  context.t('কোনো সক্রিয় রিমাইন্ডার নেই', 'No active reminders'),
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textMuted),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadReminders,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(18),
                              itemCount: _reminders.length,
                              itemBuilder: (ctx, i) {
                                final rem = Map<String, dynamic>.from(_reminders[i] as Map);
                                final isPending = rem['is_pending_sync'] == true;
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: isPending ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Iconsax.alarm, color: Color(0xFFD97706), size: 22),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              rem['title']?.toString() ?? '',
                                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${rem['time_of_day'] ?? ''} • ${isPending ? context.t("সিঙ্ক অপেক্ষমাণ", "Pending Sync") : (rem['repeat_type'] ?? 'daily')}',
                                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.textMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isPending && !_isOffline) ...[
                                        IconButton(
                                          icon: const Icon(Iconsax.edit_2, color: AppTheme.primaryDark, size: 19),
                                          onPressed: () => _openForm(existing: rem),
                                        ),
                                        IconButton(
                                          icon: const Icon(Iconsax.trash, color: AppTheme.dangerSOS, size: 19),
                                          onPressed: () => _deleteReminder(rem),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
