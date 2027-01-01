import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/my_profile.dart';
import 'choice_pills.dart';
import 'profile_section.dart';

/// The text inputs of an elderly person's health details.
class HealthControllers {
  HealthControllers(ElderlyHealth h)
    : notes = TextEditingController(text: h.medicalNotes),
      allergies = TextEditingController(text: h.allergies),
      chronic = TextEditingController(text: h.chronicConditions),
      emergencyName = TextEditingController(text: h.emergencyContactName),
      emergencyPhone = TextEditingController(text: h.emergencyContactPhone),
      doctorName = TextEditingController(text: h.primaryDoctorName),
      doctorPhone = TextEditingController(text: h.primaryDoctorPhone);

  final TextEditingController notes;
  final TextEditingController allergies;
  final TextEditingController chronic;
  final TextEditingController emergencyName;
  final TextEditingController emergencyPhone;
  final TextEditingController doctorName;
  final TextEditingController doctorPhone;

  ElderlyHealth read({required CareLevel careLevel, required String blood}) =>
      ElderlyHealth(
        careLevel: careLevel,
        bloodGroup: blood,
        medicalNotes: notes.text,
        allergies: allergies.text,
        chronicConditions: chronic.text,
        emergencyContactName: emergencyName.text,
        emergencyContactPhone: emergencyPhone.text,
        primaryDoctorName: doctorName.text,
        primaryDoctorPhone: doctorPhone.text,
      );

  void dispose() {
    for (final c in [
      notes,
      allergies,
      chronic,
      emergencyName,
      emergencyPhone,
      doctorName,
      doctorPhone,
    ]) {
      c.dispose();
    }
  }
}

/// Care level, medical notes and the people to call in an emergency.
class HealthSection extends StatelessWidget {
  const HealthSection({
    super.key,
    required this.controllers,
    required this.careLevel,
    required this.bloodGroup,
    required this.onCareLevel,
    required this.onBloodGroup,
  });

  final HealthControllers controllers;
  final CareLevel careLevel;
  final String bloodGroup;
  final ValueChanged<CareLevel> onCareLevel;
  final ValueChanged<String> onBloodGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = controllers;
    final contacts = [
      (c.emergencyName, l10n.medicalEmergencyName, TextInputType.name),
      (c.emergencyPhone, l10n.medicalEmergencyPhone, TextInputType.phone),
      (c.doctorName, l10n.medicalDoctorName, TextInputType.name),
      (c.doctorPhone, l10n.medicalDoctorPhone, TextInputType.phone),
    ];
    return ProfileSection(
      title: l10n.profileHealthSection,
      icon: Iconsax.heart,
      children: [
        ChoicePills<CareLevel>(
          label: l10n.profileCareLevel,
          selected: careLevel,
          onSelected: onCareLevel,
          options: [
            (CareLevel.reminders, l10n.careLevelReminders),
            (CareLevel.independent, l10n.careLevelIndependent),
            (CareLevel.fullMonitor, l10n.careLevelFull),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: c.notes,
          label: l10n.medicalNotes,
          hint: l10n.profileNotesHint,
          minLines: 2,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
        ),
        const SizedBox(height: AppSpacing.md),
        ChoicePills<String>(
          label: l10n.elderlyBloodGroup,
          selected: bloodGroup,
          onSelected: onBloodGroup,
          options: [for (final g in bloodGroups) (g, g)],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(controller: c.allergies, label: l10n.elderlyAllergies),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: c.chronic, label: l10n.elderlyChronic),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.profileContactsSection,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final (controller, label, type) in contacts) ...[
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: controller,
            label: label,
            keyboardType: type,
          ),
        ],
      ],
    );
  }
}
