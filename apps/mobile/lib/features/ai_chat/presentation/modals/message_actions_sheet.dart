import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';
import '../state/voice_controller.dart';

/// Options for one message: read aloud, copy, ask again.
class MessageActionsSheet extends ConsumerWidget {
  const MessageActionsSheet({
    super.key,
    required this.scope,
    required this.messageId,
  });

  final ChatScope scope;
  final String messageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final message = ref.watch(
      chatControllerProvider(scope).select((s) => s.messageById(messageId)),
    );
    final loading = ref.watch(
      chatControllerProvider(
        scope,
      ).select((s) => s.history == HistoryStatus.loading),
    );
    final languageCode = Localizations.localeOf(context).languageCode;
    if (message == null && loading) {
      return AppSheetContent(
        title: l10n.chatMessageOptions,
        children: const [
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
        ],
      );
    }
    if (message == null) {
      // Opened from a link to a message that is no longer in the conversation.
      return AppSheetContent(
        title: l10n.chatMessageOptions,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(l10n.chatMessageMissing, textAlign: TextAlign.center),
          ),
          _Option(
            icon: Icons.close_rounded,
            label: l10n.close,
            onTap: () => context.pop(),
          ),
        ],
      );
    }
    return AppSheetContent(
      title: l10n.chatMessageOptions,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            message.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        _Option(
          icon: Icons.volume_up_outlined,
          label: l10n.chatReadAloud,
          onTap: () {
            ref
                .read(voiceControllerProvider(scope).notifier)
                .toggleSpeak(message, languageCode: languageCode);
            context.pop();
          },
        ),
        _Option(
          icon: Icons.copy_rounded,
          label: l10n.chatMessageCopy,
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: message.text));
            if (!context.mounted) return;
            showAppSnackBar(context, l10n.chatMessageCopied);
            context.pop();
          },
        ),
        if (message.isUser)
          _Option(
            icon: Icons.replay_rounded,
            label: l10n.chatMessageAskAgain,
            onTap: () {
              ref
                  .read(chatControllerProvider(scope).notifier)
                  .send(message.text, languageCode: languageCode);
              context.pop();
            },
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: AppSizes.minTouchTarget,
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }
}
