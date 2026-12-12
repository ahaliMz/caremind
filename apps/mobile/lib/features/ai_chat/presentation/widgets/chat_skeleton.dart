import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/chat_message.dart';
import '../state/chat_state.dart';
import 'message_bubble.dart';

/// Placeholder while the conversation loads, built from the real bubbles so it
/// matches their layout at any text size. Hidden from screen readers; static
/// when animations are turned off.
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key, required this.scope});

  final ChatScope scope;

  // Placeholder words with spaces, so the bones wrap like real sentences.
  static String _words(int count) => List.filled(count, 'xxxxxx').join(' ');

  static final _samples = [
    ChatMessage(id: 's1', author: ChatAuthor.user, text: _words(4)),
    ChatMessage(id: 's2', author: ChatAuthor.assistant, text: _words(18)),
    ChatMessage(id: 's3', author: ChatAuthor.user, text: _words(6)),
    ChatMessage(id: 's4', author: ChatAuthor.assistant, text: _words(10)),
  ];

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: reduceMotion ? const SolidColorEffect() : const ShimmerEffect(),
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            for (final m in _samples)
              m.isUser
                  ? UserBubble(scope: scope, message: m)
                  : AssistantBubble(scope: scope, message: m),
          ],
        ),
      ),
    );
  }
}
