import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_memory_image.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../memory_paths.dart';
import '../state/memories_providers.dart';

/// "Delete this memory?" (`.../:memoryId/delete`).
class DeleteMemoryDialog extends ConsumerWidget {
  const DeleteMemoryDialog({
    super.key,
    required this.owner,
    required this.memoryId,
  });

  final MemoryOwner owner;
  final int memoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final memory = ref.watch(memoryProvider(memoryId)).valueOrNull;
    final state = ref.watch(memoryEditorProvider(owner));
    final failure = state.failure;
    return AppDialogContent(
      icon: Iconsax.trash,
      title: l10n.memoryDeleteTitle,
      body: Text(
        memory == null
            ? l10n.memoryNotFound
            : failure != null
            ? failureMessage(l10n, failure)
            : l10n.memoryDeleteBody,
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: state.submitting
              ? null
              : () => popOrGo(context, owner.list),
        ),
        if (memory != null)
          AppFilledButton(
            label: l10n.medicineDelete,
            destructive: true,
            isLoading: state.submitting,
            onPressed: () async {
              final deleted = await ref
                  .read(memoryEditorProvider(owner).notifier)
                  .delete(memoryId);
              if (!deleted || !context.mounted) return;
              showAppSnackBar(context, l10n.memoryDeleted);
              popOrGo(context, owner.list);
            },
          ),
      ],
    );
  }
}

/// A memory's photo, full size (`.../:memoryId/photo`).
class MemoryPhotoViewDialog extends ConsumerWidget {
  const MemoryPhotoViewDialog({super.key, required this.memoryId});

  final int memoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final photo = ref.watch(memoryProvider(memoryId)).valueOrNull?.photo;
    return AppDialogContent(
      title: l10n.chatPhotoTitle,
      body: photo == null
          ? Text(l10n.chatPhotoMissing)
          : InteractiveViewer(
              child: AppMemoryImage(base64Data: photo, fit: BoxFit.contain),
            ),
      actions: [
        AppTextButton(label: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}
