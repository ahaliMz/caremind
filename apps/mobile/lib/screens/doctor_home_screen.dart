import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api_client.dart';
import '../auth_state.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _overview;

  @override
  void initState() {
    super.initState();
    _fetchOverview();
  }

  Future<void> _fetchOverview() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiClient.get('/doctor/overview');
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _overview = jsonDecode(res.body);
          _loading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _error = context.t('ডাটা লোড করতে ব্যর্থ হয়েছে (${res.statusCode})', 'Failed to load data (${res.statusCode})');
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = context.t('সার্ভার কানেকশন এরর: $e', 'Server connection error: $e');
          _loading = false;
        });
      }
    }
  }

  void _downloadReportPdf() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.t('ক্লিনিক্যাল Adherence PDF রিপোর্ট তৈরি হচ্ছে...', 'Generating clinical adherence PDF report...'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    try {
      final res = await ApiClient.get('/reports/adherence.pdf');
      if (res.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t('PDF রিপোর্ট সফলভাবে জেনারেট হয়েছে (HTTP 200)', 'PDF report generated successfully (HTTP 200)'),
            ),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (_) {}
  }

  void _showAddNoteDialog() {
    final noteCtrl = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: AppTheme.primary, size: 26),
              const SizedBox(width: 8),
              Text(
                context.t('ক্লিনিক্যাল নোট লিখুন', 'Write Clinical Note'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ],
          ),
          content: TextField(
            controller: noteCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: context.t('রোগীর অবস্থা ও প্রেসক্রিপশন সংক্রান্ত নোট...', 'Notes on patient condition, symptoms or prescriptions...'),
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
                      if (noteCtrl.text.trim().isEmpty) return;
                      setDialogState(() => isSaving = true);
                      final careSpaceId = _overview?['care_space']?['id'] ?? 1;
                      final elderlyId = _overview?['elderly']?['id'] ?? 1;

                      final res = await ApiClient.post('/doctor/notes', {
                        'care_space_id': careSpaceId,
                        'elderly_id': elderlyId,
                        'note_text': noteCtrl.text.trim(),
                      });

                      if (res.statusCode == 200 && mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.t('নোট সফলভাবে সংরক্ষিত হয়েছে', 'Note saved successfully'),
                            ),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                        _fetchOverview();
                      } else {
                        setDialogState(() => isSaving = false);
                      }
                    },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              child: isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(context.t('সংরক্ষণ করুন', 'Save')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();
    final doctorName = auth.user?['first_name'] ?? (context.isBn ? 'চিকিৎসক' : 'Doctor');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('ডক্টরস ক্লিনিক্যাল ভিউ (Doctor Portal)', 'Doctor Clinical Portal'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            Text(
              context.t('ডাঃ $doctorName', 'Dr. $doctorName'),
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFDC2626)),
            tooltip: context.t('Adherence রিপোর্ট PDF', 'Adherence Report PDF'),
            onPressed: _downloadReportPdf,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: context.t('রিফ্রেশ', 'Refresh'),
            onPressed: _fetchOverview,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFF64748B)),
            tooltip: context.t('লগআউট', 'Logout'),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _fetchOverview,
                        child: Text(context.t('পুনরায় চেষ্টা করুন', 'Retry')),
                      ),
                    ],
                  ),
                )
              : SafeArea(
                  child: AppShell(
                    maxWidth: 720,
                    child: RefreshIndicator(
                      onRefresh: _fetchOverview,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Patient Card
                            _buildPatientCard(),
                            const SizedBox(height: 18),

                            // 7-Day Adherence & Clinical Metrics
                            _buildMetricsSection(),
                            const SizedBox(height: 22),

                            // Prescribed Medicines
                            _buildMedicinesSection(),
                            const SizedBox(height: 22),

                            // Clinical Notes
                            _buildNotesSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildPatientCard() {
    final elderly = _overview?['elderly'];
    final space = _overview?['care_space'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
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
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_rounded, color: AppTheme.primaryDark, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      elderly != null
                          ? '${elderly['first_name'] ?? ''} ${elderly['last_name'] ?? ''}'
                          : context.t('রহিম উদ্দিন (রোগী)', 'Rahim Uddin (Patient)'),
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.t(
                        'পরিবার: ${space?['name'] ?? 'Care Space'} • কেয়ার লেভেল: ${elderly?['care_level'] ?? 'Needs Reminder'}',
                        'Family: ${space?['name'] ?? 'Care Space'} • Care Level: ${elderly?['care_level'] ?? 'Needs Reminder'}',
                      ),
                      style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  context.t('নিয়মিত পর্যবেক্ষণে', 'Under Regular Care'),
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                ),
              ),
            ],
          ),
          if (elderly?['medical_notes'] != null) ...[
            const Divider(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.medical_information_outlined, size: 18, color: Color(0xFF0284C7)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${context.t('মেডিকেল নোট:', 'Medical Notes:')} ${elderly['medical_notes']}',
                    style: const TextStyle(fontSize: 13.5, color: Color(0xFF334155), fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildMetricsSection() {
    final metrics = _overview?['metrics'] ?? {};
    final adherence = metrics['adherence_percent'] ?? 100;
    final totalDoses = metrics['total_doses'] ?? 0;
    final takenDoses = metrics['taken_doses'] ?? 0;
    final lateDoses = metrics['late_doses'] ?? 0;
    final confusionCount = metrics['confusion_count_7d'] ?? 0;
    final lastSos = metrics['last_sos'];

    final bool isGood = adherence >= 80;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('ক্লিনিক্যাল রিপোর্ট (গত ৭ দিন)', 'Clinical Report (Past 7 Days)'),
          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isGood ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isGood ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$adherence%',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isGood ? const Color(0xFF065F46) : const Color(0xFF92400E),
                          ),
                        ),
                        Icon(
                          isGood ? Icons.thumb_up_alt_rounded : Icons.info_outline_rounded,
                          color: isGood ? const Color(0xFF059669) : const Color(0xFFD97706),
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.t('মেডিসিন অ্যাডহেরেন্স', 'Medicine Adherence'),
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                    ),
                    Text(
                      context.t('$takenDoses / $totalDoses ডোজ সম্পন্ন', '$takenDoses / $totalDoses doses taken'),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: confusionCount > 0 ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: confusionCount > 0 ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$confusionCount',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: confusionCount > 0 ? const Color(0xFF991B1B) : const Color(0xFF15803D),
                          ),
                        ),
                        Icon(
                          confusionCount > 0 ? Icons.psychology_alt_rounded : Icons.check_circle_rounded,
                          color: confusionCount > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.t('কনফিউশন অ্যালার্ট', 'Confusion Alerts'),
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                    ),
                    Text(
                      lateDoses > 0
                          ? context.t('$lateDoses ডোজ দেরিতে', '$lateDoses doses late')
                          : context.t('সময়মতো গৃহীত', 'All on time'),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (lastSos != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppTheme.dangerSOS, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.t(
                      'সর্বশেষ SOS: স্ট্যাটাস ${lastSos['status'] ?? 'Active'} (${lastSos['created_at']?.toString().split('T')[0] ?? ''})',
                      'Latest SOS: Status ${lastSos['status'] ?? 'Active'} (${lastSos['created_at']?.toString().split('T')[0] ?? ''})',
                    ),
                    style: const TextStyle(color: Color(0xFF991B1B), fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMedicinesSection() {
    final medicines = _overview?['medicines'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('চলতি প্রেসক্রিপশন ও ওষুধ তালিকা', 'Active Prescriptions & Medicines'),
          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 10),
        if (medicines.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              context.t('কোনো সক্রিয় ওষুধ তালিকাভুক্ত নেই।', 'No active medicines listed.'),
              style: const TextStyle(color: Color(0xFF94A3B8)),
            ),
          )
        else
          ...medicines.map((m) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.medication_rounded, color: Color(0xFF0284C7), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF0F172A))),
                          const SizedBox(height: 2),
                          Text(
                            '${m['dosage'] ?? ''} • ${m['instructions'] ?? context.t('নিয়মিত সেব্য', 'Take regularly')}',
                            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  Widget _buildNotesSection() {
    final notes = _overview?['notes'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t('ডক্টরস ক্লিনিক্যাল নোটস', "Doctor's Clinical Notes"),
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
            ),
            ElevatedButton.icon(
              onPressed: _showAddNoteDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                context.t('নোট লিখুন', 'Add Note'),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (notes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              context.t('কোনো পূর্ববর্তী ক্লিনিক্যাল নোট নেই।', 'No prior clinical notes recorded.'),
              style: const TextStyle(color: Color(0xFF94A3B8)),
            ),
          )
        else
          ...notes.map((n) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.medical_services_outlined, size: 16, color: AppTheme.primary),
                            const SizedBox(width: 6),
                            Text(
                              '${context.t('ডাঃ', 'Dr.')} ${n['first_name'] ?? ''} ${n['last_name'] ?? ''}',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                        Text(
                          n['created_at']?.toString().split('T')[0] ?? '',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      n['note_text'] ?? '',
                      style: const TextStyle(fontSize: 14.5, color: Color(0xFF334155), height: 1.4),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
