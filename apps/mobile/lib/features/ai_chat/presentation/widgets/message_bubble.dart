import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/local_digits.dart';
import '../../../../core/widgets/app_memory_image.dart';
import '../../domain/chat_message.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';
import '../state/voice_controller.dart';
import 'assistant_extras.dart';

/// The person's own message, on the end side.
class UserBubble extends ConsumerWidget {
  const UserBubble({super.key, required this.scope, required this.message});

  final ChatScope scope;
  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final failed = message.status == MessageStatus.failed;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSizes.bubbleSideGap,
        bottom: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: _BubbleSurface(
                  scope: scope,
                  message: message,
                  color: failed ? scheme.errorContainer : scheme.secondary,
                  isUser: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (message.photoBase64 != null &&
                          message.photoBase64!.isNotEmpty) ...[
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 220,
                            maxHeight: 160,
                          ),
                          child: AppMemoryImage(
                            base64Data: message.photoBase64!,
                          ),
                        ),
                        if (message.text.isNotEmpty)
                          const SizedBox(height: AppSpacing.xs),
                      ],
                      if (message.text.isNotEmpty)
                        Text(
                          message.text,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: failed
                                    ? scheme.onErrorContainer
                                    : scheme.onSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (failed) _RetryRow(scope: scope, message: message),
        ],
      ),
    );
  }
}

class _RetryRow extends ConsumerWidget {
  const _RetryRow({required this.scope, required this.message});

  final ChatScope scope;
  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.chatSendFailed,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
          TextButton.icon(
            onPressed: () => ref
                .read(chatControllerProvider(scope).notifier)
                .retrySend(
                  message.id,
                  languageCode: Localizations.localeOf(context).languageCode,
                ),
            icon: const Icon(Iconsax.refresh, size: AppSizes.iconSm),
            label: Text(l10n.retry),
            style: TextButton.styleFrom(
              minimumSize: const Size(
                AppSizes.minTouchTarget,
                AppSizes.minTouchTarget,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The assistant's answer, on the start side, with its action cards.
class AssistantBubble extends ConsumerWidget {
  const AssistantBubble({
    super.key,
    required this.scope,
    required this.message,
    this.showSuggestions = false,
  });

  final ChatScope scope;
  final ChatMessage message;

  /// Suggested replies are offered only under the newest answer.
  final bool showSuggestions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: AppSizes.bubbleSideGap,
        bottom: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BubbleSurface(
            scope: scope,
            message: message,
            color: scheme.surface,
            isUser: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          withLocalDigits(message.text),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    SpeakButton(scope: scope, message: message),
                  ],
                ),
                if (message.answeredOffline) OfflineBadge(),
                AssistantExtras(scope: scope, message: message),
              ],
            ),
          ),
          if (showSuggestions && message.suggestedReplies.isNotEmpty)
            SuggestedReplies(scope: scope, replies: message.suggestedReplies),
        ],
      ),
    );
  }
}

/// Bubble shape and colour; a long press opens the message's options.
class _BubbleSurface extends StatelessWidget {
  const _BubbleSurface({
    required this.scope,
    required this.message,
    required this.color,
    required this.isUser,
    required this.child,
  });

  final ChatScope scope;
  final ChatMessage message;
  final Color color;
  final bool isUser;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const big = Radius.circular(AppRadius.xl);
    const tail = Radius.circular(AppRadius.bubbleTail);
    final radius = BorderRadiusDirectional.only(
      topStart: isUser ? big : tail,
      topEnd: big,
      bottomStart: big,
      bottomEnd: isUser ? tail : big,
    );
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: isUser
            ? BorderSide.none
            : BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onLongPress: message.status == MessageStatus.sent
            ? () => context.push(
                AppPaths.chatMessage(
                  scope.owner,
                  message.id,
                  elderlyId: scope.elderlyId,
                ),
              )
            : null,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            isUser ? AppSpacing.md : AppSpacing.xs,
            isUser ? AppSpacing.lg : AppSpacing.xs,
            AppSpacing.md,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Read this message aloud, or stop reading it.
class SpeakButton extends ConsumerWidget {
  const SpeakButton({super.key, required this.scope, required this.message});

  final ChatScope scope;
  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speaking = ref.watch(
      voiceControllerProvider(
        scope,
      ).select((v) => v.speakingMessageId == message.id),
    );
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return IconButton(
      tooltip: speaking ? l10n.chatStopReading : l10n.chatReadAloud,
      onPressed: () => ref
          .read(voiceControllerProvider(scope).notifier)
          .toggleSpeak(
            message,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
      icon: Icon(
        speaking ? Iconsax.stop_circle : Iconsax.volume_high,
        color: speaking ? scheme.secondary : scheme.onSurfaceVariant,
      ),
    );
  }
}

class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.sm,
        end: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.cloud_cross,
            size: AppSizes.iconSm,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              context.l10n.chatOfflineAnswer,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
