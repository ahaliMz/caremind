import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../locale_state.dart';

class CaregiverElderlyDetailScreen extends StatefulWidget {
  final int? elderlyId;
  const CaregiverElderlyDetailScreen({super.key, this.elderlyId});

  @override
  State<CaregiverElderlyDetailScreen> createState() => _CaregiverElderlyDetailScreenState();
}

class _CaregiverElderlyDetailScreenState extends State<CaregiverElderlyDetailScreen> {
  bool _loading = true;
  bool _hasElderly = false;
  Map<String, dynamic>? _elderlyData;
  String? _familyCode;
  String? _careSpaceName;

  @override
  void initState() {
    super.initState();
    _fetchElderlyProfile();
  }

  Future<void> _fetchElderlyProfile() async {
    setState(() => _loading = true);
    try {
      final endpoint = widget.elderlyId != null
          ? '/care-spaces/current/elderly?elderly_id=${widget.elderlyId}'
          : '/care-spaces/current/elderly';
      final res = await ApiClient.get(endpoint);
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        setState(() {
          _hasElderly = data['has_elderly'] == true;
          _familyCode = data['family_code'];
          _careSpaceName = data['care_space_name'];
          if (_hasElderly) {
            _elderlyData = data['elderly'];
          }
        });
      }
    } catch (_) {
      // Keep state as is on error
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[\s\-]'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t('কল করা সম্ভব হয়নি: $phoneNumber', 'Could not launch dialer: $phoneNumber')),
            backgroundColor: AppTheme.dangerSOS,
          ),
        );
      }
    }
  }

  Future<void> _editMedicalProfile() async {
    final eld = _elderlyData;
    if (eld == null) return;
    final bloodCtrl = TextEditingController(text: eld['blood_group']?.toString() ?? '');
    final allergyCtrl = TextEditingController(text: eld['allergies']?.toString() ?? '');
    final condCtrl = TextEditingController(text: eld['chronic_conditions']?.toString() ?? '');
    final emgNameCtrl = TextEditingController(text: eld['emergency_contact_name']?.toString() ?? '');
    final emgPhoneCtrl = TextEditingController(text: eld['emergency_contact_phone']?.toString() ?? '');
    final docNameCtrl = TextEditingController(text: eld['primary_doctor_name']?.toString() ?? '');
    final docPhoneCtrl = TextEditingController(text: eld['primary_doctor_phone']?.toString() ?? '');
    final notesCtrl = TextEditingController(text: eld['medical_notes']?.toString() ?? '');
    bool saving = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ctx.t('মেডিকেল প্রোফাইল সম্পাদনা', 'Edit Medical Profile'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                ),
                const SizedBox(height: 14),
                TextField(controller: bloodCtrl, decoration: InputDecoration(labelText: ctx.t('রক্তের গ্রুপ', 'Blood Group'))),
                const SizedBox(height: 10),
                TextField(controller: allergyCtrl, decoration: InputDecoration(labelText: ctx.t('অ্যালার্জি', 'Allergies'))),
                const SizedBox(height: 10),
                TextField(controller: condCtrl, decoration: InputDecoration(labelText: ctx.t('দীর্ঘস্থায়ী রোগ', 'Chronic Conditions'))),
                const SizedBox(height: 10),
                TextField(controller: emgNameCtrl, decoration: InputDecoration(labelText: ctx.t('জরুরি যোগাযোগের নাম', 'Emergency Contact Name'))),
                const SizedBox(height: 10),
                TextField(controller: emgPhoneCtrl, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: ctx.t('জরুরি ফোন নম্বর', 'Emergency Phone'))),
                const SizedBox(height: 10),
                TextField(controller: docNameCtrl, decoration: InputDecoration(labelText: ctx.t('প্রাথমিক চিকিৎসকের নাম', 'Primary Doctor Name'))),
                const SizedBox(height: 10),
                TextField(controller: docPhoneCtrl, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: ctx.t('চিকিৎসকের ফোন নম্বর', 'Doctor Phone'))),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: ctx.t('চিকিৎসা নোট', 'Medical Notes'))),
                const SizedBox(height: 16),
                AppButton(
                  text: ctx.t('সংরক্ষণ করুন', 'Save Changes'),
                  isLoading: saving,
                  onPressed: saving
                      ? null
                      : () async {
                          setSheetState(() => saving = true);
                          final res = await ApiClient.patch('/care-spaces/current/elderly', {
                            'elderly_id': eld['id'],
                            'blood_group': bloodCtrl.text.trim(),
                            'allergies': allergyCtrl.text.trim(),
                            'chronic_conditions': condCtrl.text.trim(),
                            'emergency_contact_name': emgNameCtrl.text.trim(),
                            'emergency_contact_phone': emgPhoneCtrl.text.trim(),
                            'primary_doctor_name': docNameCtrl.text.trim(),
                            'primary_doctor_phone': docPhoneCtrl.text.trim(),
                            'medical_notes': notesCtrl.text.trim(),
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

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t('মেডিকেল তথ্য আপডেট হয়েছে।', 'Medical profile updated.'))),
      );
      _fetchElderlyProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('বয়োজ্যেষ্ঠের প্রোফাইল', 'Elderly Profile'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          const LanguageToggle(),
          if (_hasElderly)
            IconButton(
              icon: const Icon(Iconsax.edit_2, color: AppTheme.primaryDark),
              tooltip: context.t('মেডিকেল তথ্য এডিট', 'Edit Medical Details'),
              onPressed: _editMedicalProfile,
            ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 600,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _fetchElderlyProfile,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20.0),
                    child: _hasElderly ? _buildElderlyProfileView(context) : _buildEmptyStateView(context),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyStateView(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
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
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFDE68A), width: 2),
                ),
                child: const Icon(Iconsax.user_search, size: 36, color: Color(0xFFD97706)),
              ),
              const SizedBox(height: 20),
              Text(
                context.t('কোনো বয়োজ্যেষ্ঠ সদস্য যুক্ত হননি', 'No Elderly Member Connected Yet'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 8),
              Text(
                context.t(
                  'আপনার কেয়ার স্পেসে কোনো প্রবীণ সদস্য এখনো যুক্ত হননি। নিচে দেওয়া ফ্যামিলি কোড ব্যবহার করে যেকোনো বয়োজ্যেষ্ঠ সদস্য সরাসরি আপনার সাথে যুক্ত হতে পারবেন।',
                  'No elderly member has joined this Care Space yet. Use the Family Connect Code below so an elderly member can link directly to your care space upon sign-up.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B), height: 1.5),
              ),
              const SizedBox(height: 24),
              if (_familyCode != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Iconsax.key, color: AppTheme.primary, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t('ফ্যামিলি কানেক্ট কোড', 'Family Connect Code'),
                              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                            ),
                            Text(
                              _familyCode!,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryDark,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _familyCode!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.t('কোড কপি করা হয়েছে!', 'Code copied to clipboard!')),
                              backgroundColor: AppTheme.primary,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: const Icon(Iconsax.copy, size: 16),
                        label: Text(context.t('কপি', 'Copy')),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          textStyle: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildElderlyProfileView(BuildContext context) {
    final fullName = _elderlyData?['full_name'] ?? context.t('বয়োজ্যেষ্ঠ সদস্য', 'Elderly Member');
    final ageVal = _elderlyData?['age'];
    final ageLabel = ageVal != null ? context.t('$ageVal বছর', '$ageVal years') : context.t('বয়স সংরক্ষিত নয়', 'Age not set');
    final careLevel = _elderlyData?['care_level'] ?? 'Needs Reminder';
    final medicalNotes = _elderlyData?['medical_notes'] ?? context.t('স্মৃতিভ্রম', 'Memory Loss');
    final elderlyPhone = _elderlyData?['phone'] as String?;
    final caregivers = (_elderlyData?['caregivers'] as List?) ?? [];

    String careLevelText = context.t('নিয়মিত রিমাইন্ডার প্রয়োজন', 'Regular Reminders Needed');
    if (careLevel == 'Independent') {
      careLevelText = context.t('স্বাভাবিক ও স্বাধীন', 'Independent');
    } else if (careLevel == 'Full Monitor') {
      careLevelText = context.t('সার্বক্ষণিক নজরদারি প্রয়োজন', 'Full Monitor Needed');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Profile Header Card
        Container(
          padding: const EdgeInsets.all(24),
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
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Iconsax.user, size: 44, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                fullName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              Text(
                context.t('$ageLabel • কেয়ার স্পেস: ${_careSpaceName ?? "পরিবার"}', '$ageLabel • Space: ${_careSpaceName ?? "Family"}'),
                style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Iconsax.shield_tick, size: 16, color: Color(0xFFD97706)),
                    const SizedBox(width: 6),
                    Text(
                      '${context.t("কেয়ার লেভেল:", "Care Level:")} $careLevelText',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFFB45309)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Medical Summary Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.health, color: AppTheme.primary, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    context.t('চিকিৎসা ও স্বাস্থ্য পরিস্থিতি', 'Medical & Health Condition'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildInfoRow(
                context.t('প্রধান অবস্থা:', 'Condition:'),
                medicalNotes,
              ),
              if ((_elderlyData?['blood_group'] ?? '').toString().isNotEmpty) ...[
                const Divider(height: 20),
                _buildInfoRow(
                  context.t('রক্তের গ্রুপ:', 'Blood Group:'),
                  _elderlyData!['blood_group'].toString(),
                ),
              ],
              if ((_elderlyData?['allergies'] ?? '').toString().isNotEmpty) ...[
                const Divider(height: 20),
                _buildInfoRow(
                  context.t('অ্যালার্জি:', 'Allergies:'),
                  _elderlyData!['allergies'].toString(),
                ),
              ],
              if ((_elderlyData?['chronic_conditions'] ?? '').toString().isNotEmpty) ...[
                const Divider(height: 20),
                _buildInfoRow(
                  context.t('দীর্ঘমেয়াদী রোগ:', 'Chronic Conditions:'),
                  _elderlyData!['chronic_conditions'].toString(),
                ),
              ],
              const Divider(height: 20),
              _buildInfoRow(
                context.t('ইমেইল ঠিকানা:', 'Email:'),
                _elderlyData?['email'] ?? 'N/A',
              ),
              if (elderlyPhone != null && elderlyPhone.isNotEmpty) ...[
                const Divider(height: 20),
                _buildInfoRow(
                  context.t('ফোন নম্বর:', 'Phone:'),
                  elderlyPhone,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Emergency Contacts Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.call, color: AppTheme.dangerSOS, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    context.t('জরুরি যোগাযোগ', 'Emergency Contacts'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // If elderly has phone, show elderly call tile
              if (elderlyPhone != null && elderlyPhone.isNotEmpty) ...[
                _buildContactTile(
                  context,
                  name: context.isBn ? '$fullName - বয়োজ্যেষ্ঠ' : '$fullName - Elderly',
                  phone: elderlyPhone,
                  icon: Iconsax.user,
                  color: const Color(0xFF0284C7),
                ),
                const SizedBox(height: 10),
              ],
              // Caregiver emergency tiles
              ...caregivers
                  .where((cg) => (cg['phone'] ?? '').toString().trim().isNotEmpty)
                  .map((cg) {
                final cgName = cg['name'] ?? context.t('সেবাকারী', 'Caregiver');
                final cgPhone = cg['phone'].toString().trim();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildContactTile(
                    context,
                    name: context.isBn ? '$cgName - সেবাকারী' : '$cgName - Caregiver',
                    phone: cgPhone,
                    icon: Iconsax.heart,
                    color: AppTheme.primary,
                  ),
                );
              }),
              _buildContactTile(
                context,
                name: context.t('জাতীয় জরুরি সেবা', 'National Emergency Line'),
                phone: '999',
                icon: Iconsax.hospital,
                color: AppTheme.dangerSOS,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String title, String val) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            title,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: Text(
            val,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
          ),
        ),
      ],
    );
  }

  Widget _buildContactTile(
    BuildContext context, {
    required String name,
    required String phone,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                const SizedBox(height: 2),
                Text(phone, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _makePhoneCall(context, phone),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Iconsax.call, color: color, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
