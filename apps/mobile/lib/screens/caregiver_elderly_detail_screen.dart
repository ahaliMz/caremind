import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';

class CaregiverElderlyDetailScreen extends StatelessWidget {
  const CaregiverElderlyDetailScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          context.t('বয়োজ্যেষ্ঠের প্রোফাইল (Elderly Profile)', 'Elderly Profile'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [
          LanguageToggle(),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 600,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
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
                        color: Colors.black.withOpacity(0.03),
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
                              color: const Color(0xFF0D9488).withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.person_rounded, size: 48, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.t('রহিম উদ্দিন (Rahim Uddin)', 'Rahim Uddin'),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.t('বয়স: ৭২ বছর • রক্তের গ্রুপ: O+', 'Age: 72 years • Blood Group: O+'),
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
                            const Icon(Icons.shield_outlined, size: 16, color: Color(0xFFD97706)),
                            const SizedBox(width: 6),
                            Text(
                              context.t(
                                'কেয়ার লেভেল: নিয়মিত রিমাইন্ডার প্রয়োজন',
                                'Care Level: Regular Reminders Needed',
                              ),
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
                          const Icon(Icons.health_and_safety_rounded, color: AppTheme.primary, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            context.t('চিকিৎসা ও স্বাস্থ্য পরিস্থিতি', 'Medical & Health Condition'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildInfoRow(
                        context.t('প্রধান সমস্যা:', 'Primary Condition:'),
                        context.t('হালকা স্মৃতিভ্রম (Mild Cognitive Impairment)', 'Mild Cognitive Impairment'),
                      ),
                      const Divider(height: 20),
                      _buildInfoRow(
                        context.t('অন্যান্য অবস্থা:', 'Other Conditions:'),
                        context.t('উচ্চ রক্তচাপ (Hypertension)', 'Hypertension'),
                      ),
                      const Divider(height: 20),
                      _buildInfoRow(
                        context.t('রক্তের গ্রুপ:', 'Blood Group:'),
                        'B+ (Positive)',
                      ),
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
                          const Icon(Icons.phone_in_talk_rounded, color: AppTheme.dangerSOS, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            context.t('জরুরি যোগাযোগ (Emergency Contacts)', 'Emergency Contacts'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildContactTile(
                        context,
                        name: context.t('নিরা হক (সেবাকারী / Caregiver)', 'Nira Haque (Caregiver)'),
                        phone: '+880 1712-345678',
                        icon: Icons.person_rounded,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(height: 10),
                      _buildContactTile(
                        context,
                        name: context.t('জাতীয় জরুরি সেবা (National Emergency)', 'National Emergency Line'),
                        phone: '999',
                        icon: Icons.emergency_rounded,
                        color: AppTheme.dangerSOS,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
                child: Icon(Icons.call_rounded, color: color, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
