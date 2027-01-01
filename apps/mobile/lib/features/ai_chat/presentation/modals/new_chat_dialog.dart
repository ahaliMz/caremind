import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';
import '../state/voice_controller.dart';

/// "Start a new chat?" Clears the conversation itself, so a link can open it
/// with nobody waiting for its result.
class NewChatDialog extends ConsumerStatefulWidget {
  const NewChatDialog({super.key, required this.scope});

  final ChatScope scope;

  @override
  ConsumerState<NewChatDialog> createState() => _NewChatDialogState();
}

class _NewChatDialogState extends ConsumerState<NewChatDialog> {
  bool _clearing = false;
  Failure? _failure;

  Future<void> _clear() async {
    setState(() {
      _clearing = true;
      _failure = null;
    });
    try {
      await ref
          .read(voiceControllerProvider(widget.scope).notifier)
          .setHandsFree(
            false,
            languageCode: Localizations.localeOf(context).languageCode,
          );
      await ref
          .read(chatControllerProvider(widget.scope).notifier)
          .clearConversation();
      if (mounted) context.pop(true);
    } on Failure catch (failure) {
      if (mounted) {
        setState(() {
          _clearing = false;
          _failure = failure;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _failure;
    return AppDialogContent(
      icon: Iconsax.edit_2,
      title: l10n.chatNewTitle,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.chatNewBody),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              '${l10n.chatNewFailed} ${failureMessage(l10n, failure)}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: _clearing ? null : () => context.pop(false),
        ),
        AppFilledButton(
          label: l10n.chatNewConfirm,
          destructive: true,
          isLoading: _clearing,
          onPressed: _clear,
        ),
      ],
    );
  }
}
