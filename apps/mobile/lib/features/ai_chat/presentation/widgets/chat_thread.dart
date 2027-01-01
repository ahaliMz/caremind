import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/chat_message.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';
import 'message_bubble.dart';
import 'typing_indicator.dart';

/// The conversation, newest at the bottom. Scrolling up loads earlier messages.
class ChatThread extends ConsumerStatefulWidget {
  const ChatThread({super.key, required this.scope});

  final ChatScope scope;

  @override
  ConsumerState<ChatThread> createState() => _ChatThreadState();
}

class _ChatThreadState extends ConsumerState<ChatThread> {
  /// How close to the oldest message (in logical pixels) earlier ones start loading.
  static const double _loadEarlierDistance = 400;

  final _scroll = ScrollController();

  // Reveal bookkeeping: motion only marks something new (9D-C.3).
  final Set<String> _shown = {};
  bool _firstWaveStarted = false;
  bool _firstWaveOpen = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadEarlier);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadEarlier() {
    if (!_scroll.hasClients) return;
    // After a failure, loading again waits for the retry button (no retry loop offline).
    final state = ref.read(chatControllerProvider(widget.scope));
    if (state.earlierError != null || state.history != HistoryStatus.ready) {
      return;
    }
    final position = _scroll.position;
    // Not laid out yet (for example while a search page covers the chat).
    if (!position.hasContentDimensions) {
      return;
    }
    if (position.pixels >= position.maxScrollExtent - _loadEarlierDistance) {
      ref.read(chatControllerProvider(widget.scope).notifier).loadEarlier();
    }
  }

  /// History shown when the chat opens appears as one wave; earlier pages and
  /// messages scrolled back into view appear at once; new messages reveal.
  bool _shouldReveal(ChatMessage message) {
    if (!_shown.add(message.id)) return false;
    if (message.id.startsWith('l')) return true;
    return _firstWaveOpen;
  }

  @override
  Widget build(BuildContext context) {
    final scope = widget.scope;
    final state = ref.watch(chatControllerProvider(scope));

    if (!_firstWaveStarted && state.history != HistoryStatus.loading) {
      _firstWaveStarted = true;
      _firstWaveOpen = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _firstWaveOpen = false,
      );
    }

    // A message the person just sent: bring the newest end into view.
    ref.listen<int>(
      chatControllerProvider(scope).select((s) => s.messages.length),
      (previous, next) {
        final messages = ref.read(chatControllerProvider(scope)).messages;
        if (next > (previous ?? 0) &&
            messages.isNotEmpty &&
            messages.last.isUser &&
            _scroll.hasClients) {
          final reduceMotion =
              MediaQuery.maybeDisableAnimationsOf(context) ?? false;
          if (reduceMotion) {
            _scroll.jumpTo(0);
          } else {
            _scroll.animateTo(
              0,
              duration: AppMotion.scrollToEnd,
              curve: AppMotion.curve,
            );
          }
        }
      },
    );

    // A short conversation cannot be scrolled: load earlier pages without waiting for a scroll.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeLoadEarlier();
    });

    final messages = state.messages;
    final typing = state.isSending ? 1 : 0;
    final showFooter =
        state.hasMoreHistory ||
        state.isLoadingEarlier ||
        state.earlierError != null ||
        state.history == HistoryStatus.failed;
    final indexById = {
      for (var i = 0; i < messages.length; i++)
        messages[messages.length - 1 - i].id: i + typing,
    };

    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: typing + messages.length + (showFooter ? 1 : 0),
      findChildIndexCallback: (key) =>
          key is ValueKey<String> ? indexById[key.value] : null,
      itemBuilder: (context, index) {
        if (typing == 1 && index == 0) {
          return const TypingIndicator(key: ValueKey('typing'));
        }
        final i = index - typing;
        if (i >= messages.length) {
          return _EarlierFooter(key: const ValueKey('earlier'), scope: scope);
        }
        final message = messages[messages.length - 1 - i];
        final isNewest = i == 0 && !state.isSending;
        return StaggeredReveal(
          key: ValueKey(message.id),
          animate: _shouldReveal(message),
          child: message.isUser
              ? UserBubble(scope: scope, message: message)
              : AssistantBubble(
                  scope: scope,
                  message: message,
                  showSuggestions: isNewest,
                ),
        );
      },
    );
  }
}

/// Top of the list: loading earlier messages, or why they could not be loaded.
class _EarlierFooter extends ConsumerWidget {
  const _EarlierFooter({super.key, required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatControllerProvider(scope));
    final l10n = context.l10n;
    final controller = ref.read(chatControllerProvider(scope).notifier);
    if (state.isLoadingEarlier || state.history == HistoryStatus.loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    final error = state.earlierError;
    final failedFirstLoad = state.history == HistoryStatus.failed;
    if (error == null && !failedFirstLoad) {
      return const SizedBox(height: AppSpacing.xl);
    }
    final message = failedFirstLoad
        ? l10n.chatHistoryFailed
        : '${l10n.chatEarlierFailed} ${failureMessage(l10n, error!)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton.icon(
            onPressed: failedFirstLoad
                ? controller.retryHistory
                : controller.loadEarlier,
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
