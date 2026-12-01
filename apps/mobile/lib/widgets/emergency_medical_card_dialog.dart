import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../locale_state.dart';

class EmergencyMedicalCardDialog extends StatelessWidget {
  final Map<dynamic, dynamic> elderlyData;

  const EmergencyMedicalCardDialog({
    super.key,
    required this.elderlyData,
  });

  static void show(BuildContext context, Map<dynamic, dynamic> elderlyData) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => EmergencyMedicalCardDialog(elderlyData: elderlyData),
    );
  }

  void _callPhone(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = elderlyData['first_name'] ?? '';
    final lastName = elderlyData['last_name'] ?? '';
    final fullName = elderlyData['full_name'] ?? '$firstName $lastName'.trim();
    final age = elderlyData['age'] != null ? '${elderlyData['age']}' : null;
    final bloodGroup = elderlyData['blood_group']?.toString().trim();
    final allergies = elderlyData['allergies']?.toString().trim();
    final chronicConditions = elderlyData['chronic_conditions']?.toString().trim();
    final emergencyContactName = elderlyData['emergency_contact_name']?.toString().trim();
    final emergencyContactPhone = elderlyData['emergency_contact_phone']?.toString().trim();
    final doctorName = elderlyData['primary_doctor_name']?.toString().trim();
    final doctorPhone = elderlyData['primary_doctor_phone']?.toString().trim();
    final medicalNotes = elderlyData['medical_notes']?.toString().trim();
    final careLevel = elderlyData['care_level']?.toString() ?? 'Needs Reminder';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Red/Teal Emergency Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.medical_services_rounded, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                context.t('জরুরি মেডিকেল কার্ড (ICE)', 'Emergency Medical ID (ICE)'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.t('ইন কেস অব ইমার্জেন্সি (জরুরি মুহূর্তে অ্যাক্সেসযোগ্য)', 'In Case of Emergency (Immediate Access)'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Patient Basic Info & Blood Group Banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppTheme.primaryLight,
                            child: Text(
                              fullName.isNotEmpty ? fullName[0].toUpperCase() : 'P',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fullName.isNotEmpty ? fullName : context.t('প্রবীণ সদস্য', 'Elderly Member'),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${age != null ? "$age ${context.t('বছর', 'years')} • " : ""}$careLevel',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (bloodGroup != null && bloodGroup.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFCA5A5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.water_drop_rounded, color: Color(0xFFDC2626), size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    bloodGroup,
                                    style: const TextStyle(
                                      color: Color(0xFFB91C1C),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Allergies Warning
                    if (allergies != null && allergies.isNotEmpty) ...[
                      _buildClinicalSection(
                        context,
                        title: context.t('অ্যালার্জি ও ড্রাগ রিয়্যাকশন', 'Allergies & Drug Precautions'),
                        icon: Iconsax.warning_2,
                        iconColor: const Color(0xFFD97706),
                        bgColor: const Color(0xFFFFFBEB),
                        borderColor: const Color(0xFFFDE68A),
                        textColor: const Color(0xFF92400E),
                        content: allergies,
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Chronic Conditions
                    if (chronicConditions != null && chronicConditions.isNotEmpty) ...[
                      _buildClinicalSection(
                        context,
                        title: context.t('বিদ্যমান শারীরিক কন্ডিশন', 'Chronic Conditions'),
                        icon: Icons.health_and_safety_outlined,
                        iconColor: const Color(0xFF0284C7),
                        bgColor: const Color(0xFFF0F9FF),
                        borderColor: const Color(0xFFBAE6FD),
                        textColor: const Color(0xFF0369A1),
                        content: chronicConditions,
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Medical Notes
                    if (medicalNotes != null && medicalNotes.isNotEmpty) ...[
                      _buildClinicalSection(
                        context,
                        title: context.t('চিকিৎসা নোট ও বিশেষ যত্ন', 'Clinical Care Notes'),
                        icon: Iconsax.document_text,
                        iconColor: const Color(0xFF0D9488),
                        bgColor: const Color(0xFFF0FDFA),
                        borderColor: const Color(0xFF99F6E4),
                        textColor: const Color(0xFF0F766E),
                        content: medicalNotes,
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Emergency Contacts Section
                    Text(
                      context.t('জরুরি যোগাযোগ (Immediate Contacts)', 'Emergency Contacts'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Family Emergency Contact
                    if (emergencyContactPhone != null && emergencyContactPhone.isNotEmpty)
                      _buildContactTile(
                        context,
                        title: emergencyContactName?.isNotEmpty == true ? emergencyContactName! : context.t('পারিবারিক যোগাযোগ', 'Family Contact'),
                        subtitle: emergencyContactPhone,
                        icon: Icons.family_restroom_rounded,
                        color: const Color(0xFFDC2626),
                        onCall: () => _callPhone(emergencyContactPhone),
                      ),

                    // Doctor Contact
                    if (doctorPhone != null && doctorPhone.isNotEmpty)
                      _buildContactTile(
                        context,
                        title: doctorName?.isNotEmpty == true ? 'Dr. $doctorName' : context.t('পারিবারিক চিকিৎসক', 'Primary Doctor'),
                        subtitle: doctorPhone,
                        icon: Icons.medical_information_rounded,
                        color: const Color(0xFF0284C7),
                        onCall: () => _callPhone(doctorPhone),
                      ),

                    if ((emergencyContactPhone == null || emergencyContactPhone.isEmpty) &&
                        (doctorPhone == null || doctorPhone.isEmpty))
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          context.t('কোনো জরুরি ফোন নম্বর যোগ করা হয়নি। প্রোফাইল থেকে সেট করুন।', 'No emergency contact configured. Set from Profile.'),
                          style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClinicalSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onCall,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: onCall,
            icon: const Icon(Icons.phone, size: 14, color: Colors.white),
            label: Text(
              context.t('কল', 'Call'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(60, 34),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}
