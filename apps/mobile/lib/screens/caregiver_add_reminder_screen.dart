import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';

import '../api_client.dart';
import '../services/notification_service.dart';

class CaregiverAddReminderScreen extends StatefulWidget {
  const CaregiverAddReminderScreen({super.key});

  @override
  State<CaregiverAddReminderScreen> createState() => _CaregiverAddReminderScreenState();
}

class _CaregiverAddReminderScreenState extends State<CaregiverAddReminderScreen> {
  final _titleCtrl = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 30);
  String _repeat = 'daily';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl.text = 'রক্তচাপ পরিমাপ করা';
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

  void _saveReminder() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    setState(() => _saving = true);
    final timeStr = '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    try {
      await ApiClient.post('/care-spaces/current/reminders', {
        'title': title,
        'time_of_day': timeStr,
        'repeat_type': _repeat,
      });

      // Schedule local notification for exact reminder time
      NotificationService().scheduleMedicineReminder(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        medicineName: 'স্বাস্থ্য রিমাইন্ডার: $title',
        dosage: _repeat == 'daily' ? 'দৈনিক শিডিউল' : 'একবার',
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t('রিমাইন্ডার সফলভাবে শিডিউল ও সেভ করা হয়েছে!', 'Reminder scheduled & saved successfully!'),
            ),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context, true);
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('নতুন রিমাইন্ডার যোগ করুন', 'Add New Reminder'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [
          LanguageToggle(),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 540,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Main Form Card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t('রিমাইন্ডার বিষয় (Reminder Title):', 'Reminder Title:'),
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
                        context.t('সময় নির্ধারণ (Time of Day):', 'Time of Day:'),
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
                        context.t('পুনরাবৃত্তি (Frequency):', 'Frequency:'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _repeat,
                        items: [
                          DropdownMenuItem(
                            value: 'daily',
                            child: Text(context.t('প্রতিদিন (Daily)', 'Daily')),
                          ),
                          DropdownMenuItem(
                            value: 'weekly',
                            child: Text(context.t('সপ্তাহে নির্দিষ্ট দিন (Weekly)', 'Weekly')),
                          ),
                          DropdownMenuItem(
                            value: 'once',
                            child: Text(context.t('শুধুমাত্র একবার (Once)', 'Once only')),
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

                const SizedBox(height: 24),

                // Quick Suggestion Chips
                Text(
                  context.t('নমুনা রিমাইন্ডার তালিকা (Quick Suggestions):', 'Quick Suggestions:'),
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

                const SizedBox(height: 32),

                // Save Button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _saveReminder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD97706),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Iconsax.tick_circle, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                context.t('রিমাইন্ডার সংরক্ষণ করুন', 'Save Reminder'),
                                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
