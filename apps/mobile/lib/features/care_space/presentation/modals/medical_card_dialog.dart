import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../domain/care_space.dart';
import '../state/care_space_providers.dart';
import '../widgets/medical_card_content.dart';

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
      icon: Icons.medical_services_rounded,
      title: l10n.medicalCardTitle,
      body: switch (people) {
        _ when person != null => MedicalCardContent(person: person),
        AsyncValue(:final error?) => Text(
          failureMessage(l10n, Failure.from(error)),
        ),
        AsyncValue(hasValue: true) => Text(l10n.alertsNotFound),
        _ => const Center(child: CircularProgressIndicator.adaptive()),
      },
      actions: [
        AppTextButton(label: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}
