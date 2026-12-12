import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';
import '../services/notification_service.dart';

class CaregiverMedicineManagerScreen extends StatefulWidget {
  final bool isTab;
  final int? initialElderlyId;

  const CaregiverMedicineManagerScreen({
    super.key,
    this.isTab = false,
    this.initialElderlyId,
  });

  @override
  State<CaregiverMedicineManagerScreen> createState() => _CaregiverMedicineManagerScreenState();
}

class _CaregiverMedicineManagerScreenState extends State<CaregiverMedicineManagerScreen> {
  List _medicines = [];
  List _elderlyList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.get('/medicines'),
        ApiClient.get('/care-spaces/current/elderly-list'),
      ]);
      if (!mounted) return;
      setState(() {
        if (results[0].statusCode == 200) {
          _medicines = jsonDecode(results[0].body);
        }
        if (results[1].statusCode == 200) {
          _elderlyList = jsonDecode(results[1].body);
        }
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatTimeStr(BuildContext context, String raw) {
    final parsed = NotificationService.parseTimeOfDay(raw);
    if (parsed == null) return raw;
    return TimeOfDay(hour: parsed.hour, minute: parsed.minute).format(context);
  }

  Future<void> _deleteMedicine(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(context.t('ওষুধ মুছে ফেলবেন?', 'Delete Medicine?'), style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(context.t('এই ওষুধটি তালিকা ও শিডিউল থেকে মুছে ফেলা হবে।', 'This medicine and its schedules will be removed.')),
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
    if (confirm != true) return;

    final res = await ApiClient.delete('/medicines/$id');
    if (res.statusCode == 200 && mounted) {
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('ওষুধ মুছে ফেলা হয়েছে', 'Medicine removed')),
          backgroundColor: AppTheme.primary,
        ),
      );
    }
  }

  Future<void> _editMedicine(Map m) async {
    final medId = m['id'] is int ? m['id'] as int : int.tryParse('${m['id']}') ?? 0;
    if (medId <= 0) return;

    final schedules = (m['schedules'] as List?) ?? [];
    final firstSched = schedules.isNotEmpty ? schedules.first as Map : null;
    final parsedRec = firstSched != null
        ? NotificationService.parseTimeOfDay(firstSched['time_of_day']?.toString())
        : null;

    final nameCtrl = TextEditingController(text: m['name']?.toString() ?? '');
    final dosageCtrl = TextEditingController(text: m['dosage']?.toString() ?? '');
    final instrCtrl = TextEditingController(text: m['instructions']?.toString() ?? '');
    TimeOfDay selectedTime = parsedRec != null
        ? TimeOfDay(hour: parsedRec.hour, minute: parsedRec.minute)
        : const TimeOfDay(hour: 9, minute: 0);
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
                      ctx.t('ওষুধ সম্পাদনা করুন', 'Edit Medicine'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: ctx.t('ওষুধের নাম', 'Medicine Name')),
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
                        Text(
                          '${ctx.t('খাওয়ার সময়', 'Time')}: $timeStr',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                        ),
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
                  text: ctx.t('আপডেট সংরক্ষণ করুন', 'Save Changes'),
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
                            if (firstSched != null && firstSched['id'] != null) 'schedule_id': firstSched['id'],
                            'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
                          });
                          if (!ctx.mounted) return;
                          if (res.statusCode == 200) {
                            Navigator.pop(ctx, true);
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
      ),
    );

    if (updated == true && mounted) {
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('ওষুধের তথ্য আপডেট হয়েছে', 'Medicine updated')), backgroundColor: AppTheme.primary),
      );
    }
  }

  void _showAddMedicineDialog() {
    if (_elderlyList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('প্রথমে কেয়ার স্পেসে একজন বয়োজ্যেষ্ঠ সদস্য যুক্ত করুন', 'Please connect an elderly member to your Care Space first')),
          backgroundColor: AppTheme.amber,
        ),
      );
      return;
    }

    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController(
      text: context.t('১টি ট্যাবলেট (খাওয়ার পরে)', '1 tablet (after meal)'),
    );
    // With several elderly members the caregiver must choose who the medicine is for;
    // nothing is preselected, so a dose can never land on the wrong person by default.
    int? selectedElderlyId = _elderlyList.length == 1 ? _elderlyList.first['id'] as int : null;
    final List<TimeOfDay> selectedTimes = [const TimeOfDay(hour: 9, minute: 0)];
    bool isSaving = false;
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Iconsax.health, color: AppTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.t('নতুন ওষুধ যোগ করুন', 'Add New Medicine'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('রোগী নির্বাচন করুন:', 'Select Patient:'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int?>(
                  initialValue: selectedElderlyId,
                  hint: Text(context.t('কার জন্য? বেছে নিন', 'Who is this for? Choose')),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Iconsax.user, size: 20),
                  ),
                  items: _elderlyList.map((e) {
                    final fullName = '${e['first_name'] ?? ''} ${e['last_name'] ?? ''}'.trim();
                    return DropdownMenuItem<int?>(
                      value: e['id'] as int,
                      child: Text(fullName.isNotEmpty ? fullName : 'Elderly #${e['id']}'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedElderlyId = val);
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  context.t('ওষুধের নাম:', 'Medicine Name:'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    hintText: context.t('যেমন: Napa Extra, Seclo 20mg', 'e.g. Napa Extra, Seclo 20mg'),
                    prefixIcon: const Icon(Iconsax.health, size: 20),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.t('ডোজ ও নির্দেশিকা:', 'Dosage & Instructions:'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: dosageCtrl,
                  decoration: InputDecoration(
                    hintText: context.t('যেমন: ১টি সকালে, ১টি রাতে', 'e.g. 1 in morning, 1 at night'),
                    prefixIcon: const Icon(Iconsax.note_text, size: 20),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.t('খাওয়ার সময়সূচি:', 'Schedule Times:'),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: const TimeOfDay(hour: 21, minute: 0),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            if (!selectedTimes.any((t) => t.hour == picked.hour && t.minute == picked.minute)) {
                              selectedTimes.add(picked);
                            }
                          });
                        }
                      },
                      icon: const Icon(Iconsax.add_circle, size: 16, color: AppTheme.primary),
                      label: Text(context.t('সময় যোগ', 'Add Time'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: selectedTimes.map((t) {
                    return Chip(
                      backgroundColor: AppTheme.primaryLight,
                      side: const BorderSide(color: AppTheme.primary),
                      label: Text(
                        t.format(context),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryDark),
                      ),
                      deleteIcon: selectedTimes.length > 1 ? const Icon(Icons.close, size: 15, color: AppTheme.primaryDark) : null,
                      onDeleted: selectedTimes.length > 1
                          ? () => setDialogState(() => selectedTimes.remove(t))
                          : null,
                    );
                  }).toList(),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 8),
                  Text(dialogError!, style: const TextStyle(color: AppTheme.dangerSOS, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                context.t('বাতিল', 'Cancel'),
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            AppButton(
              text: context.t('সংরক্ষণ করুন', 'Save'),
              isLoading: isSaving,
              isFullWidth: false,
              minHeight: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) {
                        setDialogState(() => dialogError = context.t('ওষুধের নাম লিখুন', 'Enter medicine name'));
                        return;
                      }
                      if (selectedElderlyId == null) {
                        setDialogState(() => dialogError = context.t('ওষুধটি কার জন্য, আগে বেছে নিন', 'Choose who this medicine is for'));
                        return;
                      }
                      setDialogState(() {
                        isSaving = true;
                        dialogError = null;
                      });
                      final scheduleStrs = selectedTimes
                          .map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
                          .toList();
                      final res = await ApiClient.post('/medicines', {
                        'elderly_id': selectedElderlyId,
                        'name': nameCtrl.text.trim(),
                        'dosage': dosageCtrl.text.trim(),
                        'schedule_times': scheduleStrs,
                        'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
                      });
                      if (!ctx.mounted) return;
                      if (res.statusCode == 200) {
                        Navigator.pop(ctx);
                        if (mounted) {
                          _loadData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.t('ওষুধ ও সময়সূচি সফলভাবে যুক্ত করা হয়েছে', 'Medicine & schedule saved successfully'),
                              ),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      } else {
                        setDialogState(() {
                          isSaving = false;
                          dialogError = context.t('সংরক্ষণ করতে সমস্যা হয়েছে', 'Failed to save medicine');
                        });
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: widget.isTab
          ? null
          : AppBar(
              title: Text(
                context.t('ওষুধ ব্যবস্থাপনা', 'Medicine Manager'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: [
                const LanguageToggle(),
                IconButton(
                  icon: const Icon(Iconsax.refresh),
                  tooltip: context.t('রিফ্রেশ', 'Refresh'),
                  onPressed: _loadData,
                ),
              ],
            ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 680,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: _medicines.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE0F2FE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Iconsax.health, size: 48, color: Color(0xFF0284C7)),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  context.t('কোনো ওষুধ তালিকাভুক্ত নেই', 'No medicines listed'),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  context.t(
                                    'নতুন প্রেসক্রিপশনের ওষুধ যোগ করতে নিচের বাটনে চাপ দিন।',
                                    'Tap the button below to add prescribed medicines.',
                                  ),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
                          itemCount: _medicines.length,
                          itemBuilder: (ctx, index) {
                            final m = _medicines[index];
                            final schedules = (m['schedules'] as List?) ?? [];
                            final elderlyName = '${m['elderly_first_name'] ?? ''} ${m['elderly_last_name'] ?? ''}'.trim();
                            final medId = m['id'] is int ? m['id'] as int : int.tryParse('${m['id']}') ?? 0;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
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
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F2FE),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Iconsax.health, color: Color(0xFF0284C7), size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m['name'] ?? context.t('ওষুধের নাম', 'Medicine Name'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          m['dosage'] ?? context.t('ডোজ উল্লেখ নেই', 'No dosage specified'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                                        ),
                                        if (elderlyName.isNotEmpty || schedules.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: [
                                              if (elderlyName.isNotEmpty)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFEEF2FF),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    elderlyName,
                                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF4F46E5)),
                                                  ),
                                                ),
                                              ...schedules.map((s) => Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme.primaryLight,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      _formatTimeStr(context, s['time_of_day']?.toString() ?? ''),
                                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryDark),
                                                    ),
                                                  )),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Iconsax.edit_2, size: 19, color: AppTheme.primaryDark),
                                    tooltip: context.t('সম্পাদনা করুন', 'Edit'),
                                    onPressed: medId > 0 ? () => _editMedicine(Map<String, dynamic>.from(m as Map)) : null,
                                  ),
                                  IconButton(
                                    icon: const Icon(Iconsax.trash, size: 19, color: AppTheme.dangerSOS),
                                    tooltip: context.t('মুছে ফেলুন', 'Delete'),
                                    onPressed: medId > 0 ? () => _deleteMedicine(medId) : null,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMedicineDialog,
        backgroundColor: const Color(0xFF0284C7),
        icon: const Icon(Iconsax.add, color: Colors.white),
        label: Text(
          context.t('নতুন ওষুধ', 'New Medicine'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
