import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/fade_through_switcher.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_bar_title.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../domain/brain_exercise.dart';
import '../state/brain_controller.dart';
import '../widgets/brain_texts.dart';

/// Brain exercises: five easy questions, one at a time, with no clock and no
/// "wrong" message. Made on the phone, so they work without internet.
class BrainPage extends ConsumerWidget {
  const BrainPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(brainControllerProvider);
    final controller = ref.read(brainControllerProvider.notifier);
    final question = state.question;
    return Scaffold(
      appBar: AppBar(title: AppBarTitle(context.l10n.brainTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.chatMaxWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              FadeThroughSwitcher(
                // Start, each question, then the end.
                index: state.questions.isEmpty
                    ? 0
                    : state.finished
                    ? state.questions.length + 1
                    : state.index + 1,
                child: question != null
                    ? _QuestionView(state: state, question: question)
                    : state.finished
                    ? _DoneView(
                        count: state.questions.length,
                        onAgain: controller.start,
                      )
                    : _StartView(onStart: controller.start),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartView extends StatelessWidget {
  const _StartView({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.extension_rounded,
          size: AppSizes.avatarLg,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.brainIntro,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xl),
        AppFilledButton(
          label: l10n.brainStart,
          icon: Icons.play_arrow_rounded,
          onPressed: onStart,
        ),
      ],
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.count, required this.onAgain});

  final int count;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.emoji_events_rounded,
          size: AppSizes.avatarLg,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.brainDone(count),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppFilledButton(
          label: l10n.brainAgain,
          icon: Icons.replay_rounded,
          onPressed: onAgain,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextButton(
          label: l10n.brainHome,
          icon: Icons.home_rounded,
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppPaths.elderlyHome),
        ),
      ],
    );
  }
}

class _QuestionView extends ConsumerWidget {
  const _QuestionView({required this.state, required this.question});

  final BrainState state;
  final BrainQuestion question;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = ref.read(brainControllerProvider.notifier);
    final question = this.question;
    final looking = state.looking;
    final feedback = state.solved
        ? l10n.brainRight
        : state.tried.isNotEmpty
        ? l10n.brainTryAgain
        : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.brainProgress(state.index + 1, state.questions.length),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(
            looking ? l10n.brainLook : question.ask(l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (looking && question is RememberQuestion) ...[
          for (final picture in question.shown) ...[
            _Choice(
              label: picture.label(l10n),
              emoji: picture.emoji,
              mark: _Mark.none,
              onTap: null,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppFilledButton(
            label: l10n.brainLooked,
            icon: Icons.check_rounded,
            onPressed: controller.hidePictures,
          ),
        ] else ...[
          for (final choice in question.choices) ...[
            _Choice(
              label: question.choiceLabel(l10n, choice),
              emoji: choice is BrainPicture ? choice.emoji : null,
              mark: state.solved && question.isRight(choice)
                  ? _Mark.right
                  : state.tried.contains(choice)
                  ? _Mark.tried
                  : _Mark.none,
              onTap: state.solved || state.tried.contains(choice)
                  ? null
                  : () {
                      controller.choose(choice)
                          ? HapticFeedback.lightImpact()
                          : HapticFeedback.selectionClick();
                    },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          // Said to screen readers as it changes.
          Semantics(
            liveRegion: true,
            child: Text(
              feedback,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppFilledButton(
            label: state.isLast ? l10n.brainFinish : l10n.brainNext,
            icon: Icons.arrow_forward_rounded,
            onPressed: state.solved ? controller.next : null,
          ),
        ],
      ],
    );
  }
}

enum _Mark { none, right, tried }

/// A large answer to tap. Right and tried are shown by an icon, not by colour
/// alone.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.emoji,
    required this.mark,
    required this.onTap,
  });

  final String label;
  final String? emoji;
  final _Mark mark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final right = mark == _Mark.right;
    final faded = mark == _Mark.tried;
    final emoji = this.emoji;
    return Semantics(
      button: onTap != null,
      selected: right,
      child: Material(
        color: right ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: right ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.avatarLg),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  if (emoji != null) ...[
                    ExcludeSemantics(
                      child: Text(emoji, style: theme.textTheme.displaySmall),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: right
                            ? scheme.onPrimaryContainer
                            : faded
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                  if (right)
                    Icon(Icons.check_circle_rounded, color: scheme.primary)
                  else if (faded)
                    Icon(Icons.remove_rounded, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
