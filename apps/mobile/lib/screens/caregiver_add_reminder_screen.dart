import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';
import '../api_client.dart';
import '../services/notification_service.dart';

/// Dropdown value for a reminder that rings for every elderly member (sent without elderly_id).
const int _kEveryone = -1;

class CaregiverAddReminderScreen extends StatefulWidget {
  final int? initialElderlyId;
  final List? elderlyList;

  const CaregiverAddReminderScreen({
    super.key,
    this.initialElderlyId,
    this.elderlyList,
  });

  @override
  State<CaregiverAddReminderScreen> createState() => _CaregiverAddReminderScreenState();
}

class _CaregiverAddReminderScreenState extends State<CaregiverAddReminderScreen> {
  final _titleCtrl = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 30);
  String _repeat = 'daily';
  bool _saving = false;
  bool _loadingReminders = true;
  bool _hasChanges = false;
  List _reminders = [];
  List _elderlyList = [];
  // null = not chosen yet, _kEveryone = every elderly member.
  int? _selectedElderlyId;

  @override
  void initState() {
    super.initState();
    if (widget.elderlyList != null) {
      _elderlyList = widget.elderlyList!;
      _selectOnlyElderly();
    }
    _loadInitialData();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _editReminder(Map rem) async {
    final remId = rem['id'] is int ? rem['id'] as int : int.tryParse('${rem['id']}') ?? 0;
    if (remId <= 0) return;

    final titleCtrl = TextEditingController(text: rem['title']?.toString() ?? '');
    final parsed = NotificationService.parseTimeOfDay(rem['time_of_day']?.toString());
    TimeOfDay selectedTime = parsed != null
        ? TimeOfDay(hour: parsed.hour, minute: parsed.minute)
        : const TimeOfDay(hour: 9, minute: 0);
    String repeatVal = rem['repeat_type']?.toString() ?? 'daily';
    if (!['daily', 'weekly', 'once'].contains(repeatVal)) repeatVal = 'daily';
    bool saving = false;

    final updated = await showModalBottomSheet<bool>(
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
                    const Icon(Iconsax.edit_2, color: AppTheme.primaryDark),
                    const SizedBox(width: 10),
                    Text(
                      ctx.t('রিমাইন্ডার সম্পাদনা করুন', 'Edit Reminder'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(labelText: ctx.t('রিমাইন্ডারের শিরোনাম', 'Reminder Title')),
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
                  text: ctx.t('আপডেট সংরক্ষণ করুন', 'Save Changes'),
                  isLoading: saving,
                  onPressed: saving
                      ? null
                      : () async {
                          final cleanTitle = titleCtrl.text.trim();
                          if (cleanTitle.isEmpty) return;
                          setSheetState(() => saving = true);
                          final res = await ApiClient.patch('/care-spaces/current/reminders/$remId', {
                            'title': cleanTitle,
                            'time_of_day': timeStr,
                            'repeat_type': repeatVal,
                          });
                          if (!ctx.mounted) return;
                          if (res.statusCode == 200) {
                            Navigator.pop(ctx, true);
                          } else {
                            setSheetState(() => saving = false);
                          }
                        },
                ),
              ],
            ),
          );
        },
      ),
    );

    if (updated == true && mounted) {
      _hasChanges = true;
      _loadInitialData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('রিমাইন্ডার আপডেট হয়েছে', 'Reminder updated')), backgroundColor: AppTheme.primary),
      );
    }
  }

  /// One elderly member: the reminder is for them. Several: the caregiver must choose.
  void _selectOnlyElderly() {
    if (_elderlyList.length == 1 && _selectedElderlyId == null) {
      _selectedElderlyId = _elderlyList.first['id'] as int?;
    }
  }

  Future<void> _loadInitialData() async {
    setState(() => _loadingReminders = true);
    try {
      final futures = <Future>[
        ApiClient.get('/care-spaces/current/reminders'),
        if (widget.elderlyList == null) ApiClient.get('/care-spaces/current/elderly-list'),
      ];
      final results = await Future.wait(futures);
      if (!mounted) return;

      final remRes = results[0];
      if (remRes.statusCode == 200) {
        _reminders = jsonDecode(remRes.body);
      }
      if (widget.elderlyList == null && results.length > 1) {
        final eldRes = results[1];
        if (eldRes.statusCode == 200) {
          _elderlyList = jsonDecode(eldRes.body);
          _selectOnlyElderly();
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingReminders = false);
    }
  }

  Future<void> _loadReminders() async {
    try {
      final res = await ApiClient.get('/care-spaces/current/reminders');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _reminders = jsonDecode(res.body);
        });
      }
    } catch (_) {}
  }

  void _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (t != null) {
      setState(() => _selectedTime = t);
    }
  }

  String _formatReminderTime(BuildContext context, String? rawTime) {
    final parsed = NotificationService.parseTimeOfDay(rawTime);
    if (parsed == null) return rawTime ?? '';
    return TimeOfDay(hour: parsed.hour, minute: parsed.minute).format(context);
  }

  String _getRepeatLabel(BuildContext context, String? repeatType) {
    switch (repeatType) {
      case 'weekly':
        return context.t('সাপ্তাহিক', 'Weekly');
      case 'once':
        return context.t('একবার', 'Once');
      default:
        return context.t('প্রতিদিন', 'Daily');
    }
  }

  Future<void> _deleteReminder(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(context.t('রিমাইন্ডার মুছে ফেলবেন?', 'Delete Reminder?'), style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(context.t('আপনি কি নিশ্চিতভাবে এই রিমাইন্ডারটি বন্ধ করতে চান?', 'Are you sure you want to remove this reminder?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.t('বাতিল', 'Cancel'), style: const TextStyle(color: Color(0xFF64748B))),
          ),
          AppButton(
            text: context.t('মুছুন', 'Delete'),
            type: AppButtonType.danger,
            isFullWidth: false,
            minHeight: 38,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final res = await ApiClient.delete('/care-spaces/current/reminders/$id');
      if (res.statusCode == 200 && mounted) {
        _hasChanges = true;
        await _loadReminders();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.t('রিমাইন্ডার মুছে ফেলা হয়েছে', 'Reminder removed')),
              backgroundColor: AppTheme.primary,
            ),
          );
        }
      }
    } catch (_) {}
  }

  void _saveReminder() async {
    final title = _titleCtrl.text.trim();
    if (_elderlyList.length > 1 && _selectedElderlyId == null) {
      // A caregiver of several people must say who the reminder is for.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('রিমাইন্ডারটি কার জন্য, আগে বেছে নিন', 'Choose who this reminder is for')),
          backgroundColor: AppTheme.amber,
        ),
      );
      return;
    }
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('অনুগ্রহ করে রিমাইন্ডারের বিষয় লিখুন', 'Please enter a reminder title')),
          backgroundColor: AppTheme.amber,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final timeStr = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    final tzOffsetMinutes = DateTime.now().timeZoneOffset.inMinutes;

    try {
      final res = await ApiClient.post('/care-spaces/current/reminders', {
        'title': title,
        'time_of_day': timeStr,
        'repeat_type': _repeat,
        if (_selectedElderlyId != null && _selectedElderlyId != _kEveryone) 'elderly_id': _selectedElderlyId,
        'tz_offset_minutes': tzOffsetMinutes,
      });

      if ((res.statusCode == 200 || res.statusCode == 201) && mounted) {
        _titleCtrl.clear();
        _hasChanges = true;
        await _loadReminders();

        if (mounted) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.t('রিমাইন্ডার সফলভাবে শিডিউল ও সেভ করা হয়েছে!', 'Reminder scheduled & saved successfully!'),
              ),
              backgroundColor: AppTheme.success,
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.t('সংরক্ষণ ব্যর্থ হয়েছে। আবার চেষ্টা করুন।', 'Failed to save reminder. Please try again.')),
              backgroundColor: AppTheme.dangerSOS,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quickReminders = [
      {'bn': 'রক্তচাপ পরিমাপ করা', 'en': 'Check blood pressure'},
      {'bn': 'ইনসুলিন ও ব্লাড সুগার টেস্ট', 'en': 'Insulin & blood sugar test'},
      {'bn': 'বিকেলের হালকা হাঁটাহাঁটি', 'en': 'Afternoon light walk'},
      {'bn': 'পর্যাপ্ত পানি পান করা', 'en': 'Drink enough water'},
      {'bn': 'নিয়মিত স্বাস্থ্য পরীক্ষা', 'en': 'Regular health checkup'},
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.pop(context, _hasChanges);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context, _hasChanges),
          ),
          title: Text(
            context.t('স্বাস্থ্য রিমাইন্ডার ও অ্যালার্ম', 'Health Reminders'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            const LanguageToggle(),
            IconButton(
              icon: const Icon(Iconsax.refresh),
              tooltip: context.t('রিফ্রেশ', 'Refresh'),
              onPressed: _loadInitialData,
            ),
          ],
        ),
        body: SafeArea(
          child: AppShell(
            maxWidth: 560,
            child: RefreshIndicator(
              onRefresh: _loadInitialData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Saved Reminders Section (Fetched from Server)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCCFBF1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Iconsax.notification_bing, color: AppTheme.primaryDark, size: 18),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.t('সংরক্ষিত রিমাইন্ডারসমূহ', 'Saved Reminders'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Text(
                            '${_reminders.length} ${context.t("টি সক্রিয়", "Active")}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_loadingReminders)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_reminders.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Iconsax.clock, color: Color(0xFF94A3B8), size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.t(
                                  'এখনো কোনো রিমাইন্ডার সংরক্ষিত নেই। নিচের ফর্ম থেকে নতুন রিমাইন্ডার যোগ করুন।',
                                  'No reminders saved yet. Add one using the form below.',
                                ),
                                style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._reminders.map((rem) {
                        final id = rem['id'] is int ? rem['id'] as int : int.tryParse('${rem['id']}') ?? 0;
                        final elderlyName = '${rem['elderly_first_name'] ?? ''} ${rem['elderly_last_name'] ?? ''}'.trim();
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Iconsax.clock, color: Color(0xFFD97706), size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rem['title'] ?? '',
                                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primaryLight,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            _formatReminderTime(context, rem['time_of_day']?.toString()),
                                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.primaryDark),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            _getRepeatLabel(context, rem['repeat_type']?.toString()),
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                                          ),
                                        ),
                                        if (elderlyName.isNotEmpty)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEEF2FF),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              elderlyName,
                                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF4F46E5)),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.edit_2, color: AppTheme.primaryDark, size: 19),
                                tooltip: context.t('সম্পাদনা করুন', 'Edit'),
                                onPressed: () => _editReminder(Map<String, dynamic>.from(rem as Map)),
                              ),
                              IconButton(
                                icon: const Icon(Iconsax.trash, color: AppTheme.dangerSOS, size: 20),
                                tooltip: context.t('মুছে ফেলুন', 'Delete'),
                                onPressed: () => _deleteReminder(id),
                              ),
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 24),

                    // 2. Add New Reminder Section
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Iconsax.add_circle, color: Color(0xFFD97706), size: 18),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.t('নতুন রিমাইন্ডার যোগ করুন', 'Add New Reminder'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Main Form Card
                    Container(
                      padding: const EdgeInsets.all(22),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_elderlyList.isNotEmpty) ...[
                            Text(
                              context.t('কার জন্য রিমাইন্ডার:', 'Reminder For:'),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<int?>(
                              initialValue: _elderlyList.any((e) => e['id'] == _selectedElderlyId) || _selectedElderlyId == _kEveryone
                                  ? _selectedElderlyId
                                  : null,
                              hint: Text(context.t('কার জন্য? বেছে নিন', 'Who is this for? Choose')),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Iconsax.user, size: 20),
                              ),
                              items: [
                                DropdownMenuItem<int?>(
                                  value: _kEveryone,
                                  child: Text(context.t('সব বয়োজ্যেষ্ঠ (সবার জন্য)', 'All Elderly Members')),
                                ),
                                ..._elderlyList.map((e) => DropdownMenuItem<int?>(
                                      value: e['id'] as int?,
                                      child: Text('${e['first_name'] ?? ''} ${e['last_name'] ?? ''}'.trim()),
                                    )),
                              ],
                              onChanged: (val) => setState(() => _selectedElderlyId = val),
                            ),
                            const SizedBox(height: 18),
                          ],

                          Text(
                            context.t('রিমাইন্ডার বিষয়:', 'Reminder Title:'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _titleCtrl,
                            decoration: InputDecoration(
                              hintText: context.t('কী বিষয়ে মনে করিয়ে দিতে হবে?', 'What needs to be reminded?'),
                              prefixIcon: const Icon(Iconsax.notification, size: 20),
                            ),
                          ),
                          const SizedBox(height: 18),

                          Text(
                            context.t('সময় নির্ধারণ:', 'Time of Day:'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _pickTime,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Iconsax.clock, color: Color(0xFFD97706), size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    _selectedTime.format(context),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                  ),
                                  const Spacer(),
                                  Text(
                                    context.t('পরিবর্তন করুন', 'Change'),
                                    style: const TextStyle(fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Iconsax.arrow_right_3, size: 14, color: AppTheme.primary),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          Text(
                            context.t('পুনরাবৃত্তি:', 'Frequency:'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _repeat,
                            items: [
                              DropdownMenuItem(
                                value: 'daily',
                                child: Text(context.t('প্রতিদিন', 'Daily')),
                              ),
                              DropdownMenuItem(
                                value: 'weekly',
                                child: Text(context.t('সাপ্তাহিক', 'Weekly')),
                              ),
                              DropdownMenuItem(
                                value: 'once',
                                child: Text(context.t('শুধুমাত্র একবার', 'Once only')),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _repeat = val);
                            },
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Iconsax.repeat, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Quick Suggestion Chips
                    Text(
                      context.t('নমুনা রিমাইন্ডার তালিকা:', 'Quick Suggestions:'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: quickReminders.map((r) {
                        final label = context.isBn ? r['bn']! : r['en']!;
                        return InkWell(
                          onTap: () => setState(() => _titleCtrl.text = label),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Iconsax.tick_circle, size: 15, color: Color(0xFFD97706)),
                                const SizedBox(width: 6),
                                Text(
                                  label,
                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // Save Button
                    AppButton(
                      text: context.t('রিমাইন্ডার সংরক্ষণ করুন', 'Save Reminder'),
                      icon: const Icon(Iconsax.tick_circle, color: Colors.white, size: 20),
                      isLoading: _saving,
                      type: AppButtonType.warning,
                      onPressed: _saving ? null : _saveReminder,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
