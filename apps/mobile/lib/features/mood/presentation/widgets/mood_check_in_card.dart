import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../services/offline_ai_assistant.dart';
import '../../domain/mood.dart';
import '../state/mood_card_controller.dart';
import 'mood_visuals.dart';

/// "আজ মনটা কেমন?" on the elderly person's home screen: one tap a day.
class MoodCheckInCard extends ConsumerWidget {
  const MoodCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(moodCardControllerProvider.select((s) => s.phase));
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget content = switch (phase) {
      MoodCardPhase.loading => const _LoadingView(key: ValueKey('loading')),
      MoodCardPhase.loadFailed => const _LoadFailedView(
        key: ValueKey('failed'),
      ),
      MoodCardPhase.asking => const _AskingView(key: ValueKey('asking')),
      MoodCardPhase.answered => const _AnsweredView(key: ValueKey('answered')),
    };
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        // The card grows or shrinks smoothly between question and answer (9D-B.6).
        child: AnimatedSize(
          duration: reduceMotion ? Duration.zero : AppMotion.reveal,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : AppMotion.fadeThroughIncomingFade,
            child: content,
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: reduceMotion ? const SolidColorEffect() : const ShimmerEffect(),
        child: const _AskingView(preview: true),
      ),
    );
  }
}

class _LoadFailedView extends ConsumerWidget {
  const _LoadFailedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Text(l10n.moodLoadFailed, style: Theme.of(context).textTheme.bodyLarge),
        TextButton.icon(
          onPressed: ref.read(moodCardControllerProvider.notifier).load,
          icon: const Icon(Icons.refresh_rounded, size: AppSizes.iconSm),
          label: Text(l10n.retry),
          style: TextButton.styleFrom(
            minimumSize: const Size(
              AppSizes.minTouchTarget,
              AppSizes.minTouchTarget,
            ),
          ),
        ),
      ],
    );
  }
}

/// The question and the three answers.
class _AskingView extends ConsumerWidget {
  const _AskingView({super.key, this.preview = false});

  /// Drawn under the loading skeleton: shape only, not tappable.
  final bool preview;

  static const double _minOptionWidth = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(moodCardControllerProvider);
    final error = state.submitError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.moodQuestion, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.moodQuestionHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final perRow = (constraints.maxWidth - 2 * AppSpacing.sm) / 3;
            // Three in a row when they fit; otherwise one per row (narrow screen, big text).
            final width = perRow >= _minOptionWidth
                ? perRow
                : constraints.maxWidth;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final mood in Mood.values)
                  SizedBox(
                    width: width,
                    child: _MoodOption(
                      mood: mood,
                      loading: state.submitting == mood,
                      enabled: !preview && state.submitting == null,
                    ),
                  ),
              ],
            );
          },
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${l10n.moodSaveFailed} ${failureMessage(l10n, error)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

class _MoodOption extends ConsumerWidget {
  const _MoodOption({
    required this.mood,
    required this.loading,
    required this.enabled,
  });

  final Mood mood;
  final bool loading;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = mood.color(context);
    final label = mood.label(context.l10n);
    return PressableScale(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: color.withValues(alpha: 0.08),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: color, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: enabled
                ? () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(moodCardControllerProvider.notifier)
                        .checkIn(
                          mood,
                          languageCode: Localizations.localeOf(
                            context,
                          ).languageCode,
                        );
                  }
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The loader takes the emoji's place; the label keeps the size stable.
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Visibility(
                          visible: !loading,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Text(
                            mood.emoji,
                            style: theme.textTheme.headlineMedium,
                          ),
                        ),
                        if (loading) const CircularProgressIndicator.adaptive(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// After answering: the assistant's reply (just now), and today's mood with "Change".
class _AnsweredView extends ConsumerWidget {
  const _AnsweredView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(moodCardControllerProvider);
    final result = state.result;
    final mood = state.today?.mood;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (result != null) ...[
          Text(result.reply, style: theme.textTheme.bodyLarge),
          for (final contact in result.contacts.take(2))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: FilledButton.icon(
                onPressed: () => OfflineAiAssistant.dialPhone(contact.phone),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
                ),
                icon: const Icon(Icons.call_rounded, size: AppSizes.iconSm),
                label: Text(
                  l10n.moodCall(contact.name),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          // Feeling low: the calm space is one tap away.
          if (result.mood == Mood.low)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: OutlinedButton.icon(
                onPressed: () => context.push(AppPaths.elderlyCalm),
                icon: const Icon(Icons.spa_rounded, size: AppSizes.iconSm),
                label: Text(l10n.calmOpenBreathing),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          children: [
            MoodFace(mood: mood, size: AppSizes.iconLg),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                mood == null
                    ? l10n.moodTodayNotYet
                    : l10n.moodToday(mood.label(l10n)),
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: ref.read(moodCardControllerProvider.notifier).change,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AppSizes.minTouchTarget,
                  AppSizes.minTouchTarget,
                ),
              ),
              child: Text(l10n.moodChange),
            ),
          ],
        ),
      ],
    );
  }
}
