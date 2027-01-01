import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../domain/calm.dart';
import '../state/breathing_controller.dart';

/// The guided breathing exercise.
class BreathingCard extends ConsumerWidget {
  const BreathingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(breathingControllerProvider);
    final controller = ref.read(breathingControllerProvider.notifier);
    final locale = Localizations.localeOf(context);
    final number = NumberFormat.decimalPattern(locale.toLanguageTag());
    final phase = state.phase;
    final phaseLabel = switch (phase) {
      BreathPhase.inhale => l10n.calmBreatheIn,
      BreathPhase.hold => l10n.calmHold,
      BreathPhase.exhale => l10n.calmBreatheOut,
      null => null,
    };

    void start() {
      HapticFeedback.selectionClick();
      controller.start(
        BreathingVoice(
          languageTag: locale.languageCode == 'bn' ? 'bn-BD' : 'en-US',
          inhale: l10n.calmBreatheIn,
          hold: l10n.calmHold,
          exhale: l10n.calmBreatheOut,
          done: l10n.calmDone,
        ),
      );
    }

    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.calmBreathingTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.calmBreathingHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _BreathingCircle(
              phase: phase,
              center: state.running
                  ? Text(
                      number.format(state.secondsLeft),
                      style: theme.textTheme.displayMedium,
                    )
                  : Icon(
                      Iconsax.wind,
                      size: AppSizes.avatarLg,
                      color: scheme.onPrimaryContainer,
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
            // The step is announced to screen readers as it changes.
            Semantics(
              liveRegion: true,
              child: Text(
                phaseLabel ?? (state.finished ? l10n.calmDone : ''),
                textAlign: TextAlign.center,
                style: phaseLabel != null
                    ? theme.textTheme.headlineSmall
                    : theme.textTheme.bodyLarge,
              ),
            ),
            if (state.running)
              Text(
                l10n.calmCycle(
                  number.format(state.cycle),
                  number.format(BreathingController.pattern.cycles),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            if (state.running)
              AppTextButton(
                label: l10n.calmStop,
                icon: Iconsax.stop,
                onPressed: controller.stop,
              )
            else
              AppFilledButton(
                label: state.finished ? l10n.calmAgain : l10n.calmStart,
                icon: Iconsax.play,
                onPressed: start,
              ),
            MergeSemantics(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: AppSizes.minTouchTarget,
                leading: const Icon(Iconsax.voice_square),
                title: Text(l10n.calmVoiceGuide),
                trailing: Switch.adaptive(
                  value: state.voice,
                  onChanged: controller.setVoice,
                ),
                onTap: () => controller.setVoice(!state.voice),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A circle that grows while breathing in, stays while holding and shrinks while
/// breathing out, in step with the exercise. Still (and the same size) when
/// animations are turned off: the countdown and the words carry the guidance.
class _BreathingCircle extends StatelessWidget {
  const _BreathingCircle({required this.phase, required this.center});

  final BreathPhase? phase;
  final Widget center;

  static const double _small = 0.55;
  static const double _full = 1.0;
  static const double _still = 0.8;
  static const double _maxDiameter = 220;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pattern = BreathingController.pattern;
    final (target, seconds) = switch (phase) {
      BreathPhase.inhale => (_full, pattern.inhale),
      BreathPhase.hold => (_full, pattern.hold),
      BreathPhase.exhale => (_small, pattern.exhale),
      null => (_small, 0),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = constraints.maxWidth < _maxDiameter
            ? constraints.maxWidth
            : _maxDiameter;
        return Center(
          child: SizedBox.square(
            dimension: diameter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: reduceMotion ? _still : target),
              duration: reduceMotion
                  ? Duration.zero
                  : (seconds == 0
                        ? AppMotion.reveal
                        : Duration(seconds: seconds)),
              curve: AppMotion.breathingCurve,
              child: center,
              builder: (context, scale, child) => Center(
                child: Container(
                  width: diameter * scale,
                  height: diameter * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: FittedBox(fit: BoxFit.scaleDown, child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
