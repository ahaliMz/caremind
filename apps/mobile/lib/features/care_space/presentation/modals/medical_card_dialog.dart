import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_medical_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../domain/care_space.dart';
import '../pages/elderly_profile_page.dart';
import '../state/care_space_providers.dart';

/// A caregiver's view of an elderly person's medical card:
/// `/caregiver/home/medical-card/:elderlyId`.
class MedicalCardDialog extends ConsumerWidget {
  const MedicalCardDialog({super.key, required this.elderlyId});

  final int elderlyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final people = ref.watch(elderlyListProvider);
    final ElderlyMember? person = people.valueOrNull?.value
        .where((e) => e.id == elderlyId)
        .firstOrNull;
    return AppDialogContent(
      icon: Iconsax.health5,
      title: l10n.medicalCardTitle,
      body: AppStateSwitcher(
        state: ViewState.of(people),
        child: switch (people) {
          _ when person != null => AppMedicalCard(
            card: MedicalCardData(
              name: person.fullName,
              age: person.age,
              careLevel: person.careLevel.isEmpty
                  ? ''
                  : ElderlyProfilePage.careLevelLabel(l10n, person.careLevel),
              bloodGroup: person.bloodGroup,
              allergies: person.allergies,
              chronicConditions: person.chronicConditions,
              medicalNotes: person.medicalNotes,
              emergencyContactName: person.emergencyContactName,
              emergencyContactPhone: person.emergencyContactPhone,
              primaryDoctorName: person.primaryDoctorName,
              primaryDoctorPhone: person.primaryDoctorPhone,
            ),
          ),
          AsyncValue(:final error?) => Text(
            failureMessage(l10n, Failure.from(error)),
          ),
          AsyncValue(hasValue: true) => Text(l10n.alertsNotFound),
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
        AppTextButton(label: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}
