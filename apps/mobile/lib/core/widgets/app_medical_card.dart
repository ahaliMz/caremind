import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../utils/phone_dialer.dart';
import 'app_buttons.dart';
import 'app_inline_message.dart';

/// What the emergency medical card shows. Empty strings are left out.
class MedicalCardData {
  const MedicalCardData({
    required this.name,
    this.age,
    this.careLevel = '',
    this.bloodGroup = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.medicalNotes = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.primaryDoctorName = '',
    this.primaryDoctorPhone = '',
  });

  final String name;
  final int? age;

  /// Already in the reader's language.
  final String careLevel;
  final String bloodGroup;
  final String allergies;
  final String chronicConditions;
  final String medicalNotes;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String primaryDoctorName;
  final String primaryDoctorPhone;
}

/// The emergency medical card (ICE): blood group, allergies, conditions, notes
/// and the people to call. Shared by the caregiver's and the elderly person's
/// medical-card dialogs.
class AppMedicalCard extends StatelessWidget {
  const AppMedicalCard({super.key, required this.card});

  final MedicalCardData card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = card;
    final name = p.name.isEmpty ? l10n.alertsUnknownPerson : p.name;
    final facts = [
      if (p.age case final age?) l10n.medicalCardYears(age),
      if (p.careLevel.isNotEmpty) p.careLevel,
    ].join(' • ');
    final hasContact =
        p.emergencyContactPhone.isNotEmpty || p.primaryDoctorPhone.isNotEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.medicalCardSubtitle, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleLarge),
                  if (facts.isNotEmpty)
                    Text(facts, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            if (p.bloodGroup.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                label: l10n.medicalCardBloodGroup(p.bloodGroup),
                excludeSemantics: true,
                child: Chip(
                  avatar: Icon(Icons.water_drop_rounded, color: scheme.error),
                  label: Text(p.bloodGroup),
                ),
              ),
            ],
          ],
        ),
        for (final (title, text, icon) in [
          (l10n.medicalCardAllergies, p.allergies, Icons.warning_amber_rounded),
          (
            l10n.medicalCardConditions,
            p.chronicConditions,
            Icons.health_and_safety_outlined,
          ),
          (l10n.medicalCardNotes, p.medicalNotes, Icons.description_outlined),
        ])
          if (text.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _ClinicalSection(title: title, text: text, icon: icon),
          ],
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.medicalCardContacts, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        if (p.emergencyContactPhone.isNotEmpty)
          _ContactRow(
            name: p.emergencyContactName.isEmpty
                ? l10n.medicalCardFamilyContact
                : p.emergencyContactName,
            phone: p.emergencyContactPhone,
            icon: Icons.family_restroom_rounded,
          ),
        if (p.primaryDoctorPhone.isNotEmpty)
          _ContactRow(
            name: p.primaryDoctorName.isEmpty
                ? l10n.medicalCardDoctor
                : l10n.medicalCardDoctorName(p.primaryDoctorName),
            phone: p.primaryDoctorPhone,
            icon: Icons.medical_information_rounded,
          ),
        if (!hasContact)
          AppInlineMessage(
            tone: AppMessageTone.info,
            message: l10n.medicalCardNoContacts,
          ),
      ],
    );
  }
}

class _ClinicalSection extends StatelessWidget {
  const _ClinicalSection({
    required this.title,
    required this.text,
    required this.icon,
  });

  final String title;
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: AppOpacity.tint),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: AppOpacity.outline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSizes.iconSm, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(text, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.name,
    required this.phone,
    required this.icon,
  });

  final String name;
  final String phone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                Text(phone, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppOutlinedButton(
            label: context.l10n.alertsCall,
            icon: Icons.call_outlined,
            onPressed: () => dialPhone(phone),
          ),
        ],
      ),
    );
  }
}
