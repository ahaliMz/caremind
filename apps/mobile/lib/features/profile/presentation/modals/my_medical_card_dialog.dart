import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_medical_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../domain/my_profile.dart';
import '../state/profile_providers.dart';

/// The elderly person's own emergency medical card (`/elderly/medical-card`),
/// to show a doctor or a stranger helping them.
class MyMedicalCardDialog extends ConsumerWidget {
  const MyMedicalCardDialog({super.key});

  static String careLevelLabel(AppLocalizations l10n, CareLevel level) =>
      switch (level) {
        CareLevel.independent => l10n.careLevelIndependent,
        CareLevel.reminders => l10n.careLevelReminders,
        CareLevel.fullMonitor => l10n.careLevelFull,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(myProfileProvider);
    return AppDialogContent(
      icon: Iconsax.health5,
      title: l10n.medicalCardTitle,
      body: AppStateSwitcher(
        state: ViewState.of(profile),
        child: switch (profile) {
          AsyncValue(valueOrNull: final value?) => AppMedicalCard(
            card: _card(l10n, value),
          ),
          AsyncValue(:final error?) => Text(
            failureMessage(l10n, Failure.from(error)),
          ),
          _ => const AppSkeleton(
            child: AppMedicalCard(
              card: MedicalCardData(
                name: 'Xxxxx Xxxxxxx',
                careLevel: 'Xxxxxxx xxxxxxxxx',
                bloodGroup: 'X+',
                allergies: 'Xxxxxxxx',
              ),
            ),
          ),
        },
      ),
      actions: [
        AppTextButton(
          label: l10n.close,
          onPressed: () => popOrGo(context, AppPaths.elderlyHome),
        ),
      ],
    );
  }

  static MedicalCardData _card(AppLocalizations l10n, MyProfile p) {
    final h = p.health ?? const ElderlyHealth();
    return MedicalCardData(
      name: '${p.firstName} ${p.lastName}'.trim(),
      careLevel: careLevelLabel(l10n, h.careLevel),
      bloodGroup: h.bloodGroup,
      allergies: h.allergies,
      chronicConditions: h.chronicConditions,
      medicalNotes: h.medicalNotes,
      emergencyContactName: h.emergencyContactName,
      emergencyContactPhone: h.emergencyContactPhone,
      primaryDoctorName: h.primaryDoctorName,
      primaryDoctorPhone: h.primaryDoctorPhone,
    );
  }
}
