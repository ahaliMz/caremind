import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../widgets/memory_image_view.dart';
import '../../data/chat_repository_impl.dart';

/// A saved memory's photo, loaded by id (works when opened from a link too).
final memoryPhotoProvider = FutureProvider.autoDispose.family<String?, int>(
  (ref, memoryId) => ref.watch(chatRepositoryProvider).memoryPhoto(memoryId),
);

class MemoryPhotoDialog extends StatelessWidget {
  const MemoryPhotoDialog({super.key, required this.memoryId});

  /// Null when the link's id is not a number: nothing to load.
  final int? memoryId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = memoryId;
    return AppDialogContent(
      title: l10n.chatPhotoTitle,
      body: id == null ? Text(l10n.chatPhotoMissing) : _PhotoBody(memoryId: id),
      actions: [
        AppTextButton(label: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}

class _PhotoBody extends ConsumerWidget {
  const _PhotoBody({required this.memoryId});

  final int memoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ref
        .watch(memoryPhotoProvider(memoryId))
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
          error: (error, _) {
            final failure = Failure.from(error);
            return Text(
              failure is NotFoundFailure
                  ? l10n.chatPhotoMissing
                  : failureMessage(l10n, failure),
            );
          },
          data: (base64) => base64 == null
              ? Text(l10n.chatPhotoMissing)
              : InteractiveViewer(
                  child: MemoryImageView(
                    base64Data: base64,
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
        );
  }
}
