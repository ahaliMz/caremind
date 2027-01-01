import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/care_space.dart';
import '../../domain/care_space_repository.dart';
import '../state/care_space_providers.dart';
import '../state/medical_editor.dart';

/// Edit an elderly person's medical card
/// (`/caregiver/more/elderly/:elderlyId/edit`).
class MedicalDetailsSheet extends ConsumerWidget {
  const MedicalDetailsSheet({super.key, required this.elderlyId});

  final int elderlyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final person = ref
        .watch(elderlyListProvider)
        .valueOrNull
        ?.value
        .where((e) => e.id == elderlyId)
        .firstOrNull;
    return AppSheetContent(
      title: l10n.medicalEditTitle,
      children: [
        if (person == null)
          AppEmptyView(
            icon: Iconsax.user_remove,
            message: l10n.elderlyNoneTitle,
          )
        else
          _MedicalForm(person: person),
      ],
    );
  }
}

class _MedicalForm extends ConsumerStatefulWidget {
  const _MedicalForm({required this.person});

  final ElderlyMember person;

  @override
  ConsumerState<_MedicalForm> createState() => _MedicalFormState();
}

class _MedicalFormState extends ConsumerState<_MedicalForm> {
  late final MedicalDetails _start = MedicalDetails.of(widget.person);
  late final _blood = TextEditingController(text: _start.bloodGroup);
  late final _allergies = TextEditingController(text: _start.allergies);
  late final _chronic = TextEditingController(text: _start.chronicConditions);
  late final _emergencyName = TextEditingController(
    text: _start.emergencyContactName,
  );
  late final _emergencyPhone = TextEditingController(
    text: _start.emergencyContactPhone,
  );
  late final _doctorName = TextEditingController(
    text: _start.primaryDoctorName,
  );
  late final _doctorPhone = TextEditingController(
    text: _start.primaryDoctorPhone,
  );
  late final _notes = TextEditingController(text: _start.medicalNotes);

  @override
  void dispose() {
    for (final c in [
      _blood,
      _allergies,
      _chronic,
      _emergencyName,
      _emergencyPhone,
      _doctorName,
      _doctorPhone,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = context.l10n;
    final saved = await ref
        .read(medicalEditorProvider.notifier)
        .save(
          widget.person.id,
          MedicalDetails(
            bloodGroup: _blood.text,
            allergies: _allergies.text,
            chronicConditions: _chronic.text,
            emergencyContactName: _emergencyName.text,
            emergencyContactPhone: _emergencyPhone.text,
            primaryDoctorName: _doctorName.text,
            primaryDoctorPhone: _doctorPhone.text,
            medicalNotes: _notes.text,
          ),
        );
    if (!saved || !mounted) return;
    showAppSnackBar(context, l10n.medicalSaved);
    popOrGo(context, AppPaths.caregiverElderlyProfile(widget.person.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(medicalEditorProvider);
    final failure = state.failure;
    final fields = [
      (_blood, l10n.elderlyBloodGroup, TextInputType.text),
      (_allergies, l10n.elderlyAllergies, TextInputType.text),
      (_chronic, l10n.elderlyChronic, TextInputType.text),
      (_emergencyName, l10n.medicalEmergencyName, TextInputType.name),
      (_emergencyPhone, l10n.medicalEmergencyPhone, TextInputType.phone),
      (_doctorName, l10n.medicalDoctorName, TextInputType.name),
      (_doctorPhone, l10n.medicalDoctorPhone, TextInputType.phone),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (controller, label, type) in fields) ...[
          AppTextField(
            controller: controller,
            label: label,
            keyboardType: type,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppTextField(
          controller: _notes,
          label: l10n.medicalNotes,
          minLines: 2,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
        ),
        if (failure != null) ...[
          const SizedBox(height: AppSpacing.md),
          AppInlineMessage(message: failureMessage(l10n, failure)),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppFilledButton(
          label: l10n.medicineSaveChanges,
          icon: Iconsax.tick_circle,
          isLoading: state.saving,
          onPressed: _save,
        ),
      ],
    );
  }
}
