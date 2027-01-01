import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../state/medicine_editor.dart';

/// "Delete this medicine?": the caller resolves which medicine (from the
/// caregiver's list or from a dose of today) and where to go afterwards.
class DeleteMedicineDialog extends ConsumerWidget {
  const DeleteMedicineDialog({
    super.key,
    required this.owner,
    required this.medicineId,
    required this.name,
    required this.parentPath,
    this.scheduleIds = const [],
  });

  final MedicineOwner owner;

  /// Null when the medicine is no longer there.
  final int? medicineId;
  final String name;
  final String parentPath;
  final List<int> scheduleIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(medicineEditorProvider(owner));
    final id = medicineId;
    return AppDialogContent(
      icon: Iconsax.trash,
      title: l10n.medicineDeleteTitle,
      body: Text(
        id == null
            ? l10n.medicineNotFound
            : state.failure != null
            ? failureMessage(l10n, state.failure!) // Checked just above.
            : l10n.medicineDeleteBody(name),
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: state.submitting
              ? null
              : () => popOrGo(context, parentPath),
        ),
        if (id != null)
          AppFilledButton(
            label: l10n.medicineDelete,
            destructive: true,
            isLoading: state.submitting,
            onPressed: () async {
              final deleted = await ref
                  .read(medicineEditorProvider(owner).notifier)
                  .delete(id, scheduleIds: scheduleIds);
              if (!deleted || !context.mounted) return;
              showAppSnackBar(context, l10n.medicineDeleted);
              popOrGo(context, parentPath);
            },
          ),
      ],
    );
  }
}
