import 'package:flutter/material.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';
import 'dart:convert';

class CaregiverMedicineManagerScreen extends StatefulWidget {
  const CaregiverMedicineManagerScreen({super.key});

  @override
  State<CaregiverMedicineManagerScreen> createState() => _CaregiverMedicineManagerScreenState();
}

class _CaregiverMedicineManagerScreenState extends State<CaregiverMedicineManagerScreen> {
  List _medicines = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.get('/medicines');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _medicines = jsonDecode(res.body);
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showAddMedicineDialog() {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController(
      text: context.t('১টি ট্যাবলেট (খাওয়ার পরে)', '1 tablet (after meal)'),
    );
    final elderlyIdCtrl = TextEditingController(text: '1');
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.medication_rounded, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(
                context.t('নতুন ওষুধ যোগ করুন', 'Add New Medicine'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('রোগী (Elderly ID):', 'Patient (Elderly ID):'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: elderlyIdCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: '1',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.t('ওষুধের নাম (Medicine Name):', 'Medicine Name:'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    hintText: context.t('যেমন: Napa Extra, Seclo 20mg', 'e.g. Napa Extra, Seclo 20mg'),
                    prefixIcon: const Icon(Icons.healing_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.t('ডোজ ও নির্দেশিকা (Dosage & Instructions):', 'Dosage & Instructions:'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: dosageCtrl,
                  decoration: InputDecoration(
                    hintText: context.t('যেমন: ১টি সকালে, ১টি রাতে', 'e.g. 1 in morning, 1 at night'),
                    prefixIcon: const Icon(Icons.schedule_rounded, size: 20),
                  ),
                ),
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
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      setDialogState(() => isSaving = true);
                      final res = await ApiClient.post('/medicines', {
                        'elderly_id': int.tryParse(elderlyIdCtrl.text.trim()) ?? 1,
                        'name': nameCtrl.text.trim(),
                        'dosage': dosageCtrl.text.trim(),
                      });
                      if (res.statusCode == 200 && mounted) {
                        Navigator.pop(ctx);
                        _loadMedicines();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.t('ওষুধ সফলভাবে যুক্ত করা হয়েছে', 'Medicine added successfully'),
                            ),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      } else {
                        setDialogState(() => isSaving = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(context.t('সংরক্ষণ করুন', 'Save')),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('ওষুধ ব্যবস্থাপনা (Medicine Manager)', 'Medicine Manager'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: _loadMedicines,
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 680,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadMedicines,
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
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2FE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.medication_rounded, size: 54, color: Color(0xFF0284C7)),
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
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: _showAddMedicineDialog,
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0284C7)),
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(context.t('ওষুধ যোগ করুন', 'Add Medicine')),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: _medicines.length,
                          itemBuilder: (ctx, index) {
                            final m = _medicines[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F2FE),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.medication_rounded, color: Color(0xFF0284C7), size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m['name'] ?? context.t('ওষুধের নাম', 'Medicine Name'),
                                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          m['dosage'] ?? context.t('ডোজ উল্লেখ নেই', 'No dosage specified'),
                                          style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      context.t('সক্রিয়', 'Active'),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF059669)),
                                    ),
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
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          context.t('নতুন ওষুধ', 'New Medicine'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
