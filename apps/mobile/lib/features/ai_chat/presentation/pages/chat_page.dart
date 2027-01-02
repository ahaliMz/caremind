import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/chat_message.dart';
import '../chat_destinations.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';
import '../state/voice_controller.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_skeleton.dart';
import '../widgets/chat_thread.dart';
import '../widgets/chat_welcome.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The assistant chat: text and voice, full screen (no bottom navigation).
class ChatPage extends ConsumerWidget {
  const ChatPage({super.key, required this.scope, this.start});

  final ChatScope scope;

  /// Sent once when the chat opens (for example from the reminiscence card).
  final ChatStart? start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    // A new answer: read it aloud (and listen again in conversation mode); an
    // "open …" answer opens its screen, but only while this page is on top.
    ref.listen<ChatMessage?>(
      chatControllerProvider(
        scope,
      ).select((s) => s.messages.isEmpty ? null : s.messages.last),
      (previous, next) {
        if (next == null ||
            next.isUser ||
            previous?.id == next.id ||
            !next.id.startsWith('l')) {
          return;
        }
        final languageCode = Localizations.localeOf(context).languageCode;
        ref
            .read(voiceControllerProvider(scope).notifier)
            .onAssistantReply(next, languageCode: languageCode);
        final destination = next.destination;
        final path = destination == null
            ? null
            : destinationPath(destination, scope);
        if (path != null && (ModalRoute.of(context)?.isCurrent ?? false)) {
          context.push(path);
        }
      },
    );
    ref.listen<VoiceNotice?>(
      voiceControllerProvider(scope).select((v) => v.notice),
      (previous, next) {
        if (next == null) return;
        showAppSnackBar(
          context,
          next == VoiceNotice.micPermissionDenied
              ? l10n.chatMicPermission
              : l10n.chatSpeechUnavailable,
        );
        ref.read(voiceControllerProvider(scope).notifier).clearNotice();
      },
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: _ChatTitle(scope: scope),
        actions: [
          _ReadAloudButton(scope: scope),
          IconButton(
            tooltip: l10n.chatSearchTooltip,
            icon: const Icon(Iconsax.search_normal),
            onPressed: () => context.push(
              AppPaths.chatSearch(scope.owner, elderlyId: scope.elderlyId),
            ),
          ),
          _NewChatButton(scope: scope),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.chatMaxWidth),
            child: Column(
              children: [
                if (start case final opening?)
                  _AutoStart(scope: scope, start: opening),
                Expanded(child: _ChatBody(scope: scope)),
                ChatComposer(
                  scope: scope,
                  keyboardOpen: MediaQuery.viewInsetsOf(context).bottom > 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sends the opening line (or starts the microphone) once, then drops `?start=` from the location so going
/// back to this chat (or rebuilding it) never sends it again.
class _AutoStart extends ConsumerStatefulWidget {
  const _AutoStart({required this.scope, required this.start});

  final ChatScope scope;
  final ChatStart start;

  @override
  ConsumerState<_AutoStart> createState() => _AutoStartState();
}

class _AutoStartState extends ConsumerState<_AutoStart> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      final l10n = context.l10n;
      final languageCode = Localizations.localeOf(context).languageCode;
      final text = switch (widget.start) {
        ChatStart.reminisce => l10n.chatPromptReminisce,
        ChatStart.askGlasses => l10n.chatPromptGlasses,
        ChatStart.askMedicines => l10n.chatPromptTodayMedicine,
        ChatStart.askHowAreYou => l10n.chatPromptHowAreYou,
        ChatStart.listen || ChatStart.checkIn => null,
      };
      if (widget.start == ChatStart.checkIn) {
        ref
            .read(chatControllerProvider(widget.scope).notifier)
            .showProactivePrompt(
              text: l10n.chatCheckInGreeting,
              replies: [
                l10n.chatCheckInTaken,
                l10n.chatCheckInMoodGood,
                l10n.chatCheckInLater,
              ],
            );
      } else if (text == null) {
        ref
            .read(voiceControllerProvider(widget.scope).notifier)
            .startListening(languageCode: languageCode);
      } else {
        ref
            .read(chatControllerProvider(widget.scope).notifier)
            .send(text, languageCode: languageCode);
      }
      context.replace(
        AppPaths.chat(widget.scope.owner, elderlyId: widget.scope.elderlyId),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Skeleton, error, welcome or conversation, cross-faded by state (9D-B.6).
class _ChatBody extends ConsumerWidget {
  const _ChatBody({required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(
      chatControllerProvider(scope).select((s) => s.history),
    );
    final empty = ref.watch(
      chatControllerProvider(
        scope,
      ).select((s) => s.messages.isEmpty && !s.isSending),
    );
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget child = switch ((history, empty)) {
      (HistoryStatus.loading, true) => ChatSkeleton(
        key: const ValueKey('skeleton'),
        scope: scope,
      ),
      (HistoryStatus.failed, true) => AppErrorView(
        key: const ValueKey('error'),
        message: context.l10n.chatHistoryFailed,
        onRetry: ref.read(chatControllerProvider(scope).notifier).retryHistory,
      ),
      (_, true) => ChatWelcome(key: const ValueKey('welcome'), scope: scope),
      _ => ChatThread(key: const ValueKey('thread'), scope: scope),
    };
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : AppMotion.fadeThroughIncomingFade,
      switchInCurve: AppMotion.curve,
      child: child,
    );
  }
}

class _ChatTitle extends ConsumerWidget {
  const _ChatTitle({required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connected = ref.watch(
      chatControllerProvider(scope).select((s) => s.connected),
    );
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppBarTitle(
      l10n.chatTitle,
      trailing: Semantics(
        label: connected ? l10n.chatStatusReady : l10n.chatStatusConnecting,
        child: Container(
          width: AppSizes.statusDot,
          height: AppSizes.statusDot,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: connected ? scheme.primary : scheme.outline,
          ),
        ),
      ),
    );
  }
}

class _ReadAloudButton extends ConsumerWidget {
  const _ReadAloudButton({required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(
      voiceControllerProvider(scope).select((v) => v.readAloud),
    );
    final l10n = context.l10n;
    return IconButton(
      tooltip: on ? l10n.chatReadAloudOn : l10n.chatReadAloudOff,
      isSelected: on,
      icon: const Icon(Iconsax.volume_cross),
      selectedIcon: Icon(
        Iconsax.volume_high,
        color: Theme.of(context).colorScheme.primary,
      ),
      onPressed: () =>
          ref.read(voiceControllerProvider(scope).notifier).setReadAloud(!on),
    );
  }
}

class _NewChatButton extends ConsumerWidget {
  const _NewChatButton({required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasMessages = ref.watch(
      chatControllerProvider(scope).select((s) => s.messages.isNotEmpty),
    );
    if (!hasMessages) return const SizedBox.shrink();
    return IconButton(
      tooltip: context.l10n.chatNewTooltip,
      icon: const Icon(Iconsax.edit_2),
      onPressed: () => context.push(
        AppPaths.chatNew(scope.owner, elderlyId: scope.elderlyId),
      ),
    );
  }
}
