import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme/app_spacing.dart';

/// Loading placeholder built from the real layout (CLAUDE.md 8): hidden from
/// screen readers and static when animations are turned off.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, required this.child});

  /// The real widget, filled with sample data of a realistic length.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExcludeSemantics(
      child: Skeletonizer(
        effect: reduceMotion ? const SolidColorEffect() : const ShimmerEffect(),
        child: child,
      ),
    );
  }
}

/// Loading placeholder for a sheet or dialog that loads before showing a form
/// or details: flexible shapes (label lines and field-sized bars) instead of
/// fixed boxes mimicking text. Hidden from screen readers, static when
/// animations are off.
class AppFormSkeleton extends StatelessWidget {
  const AppFormSkeleton({super.key, this.fields = 3, this.button = true});

  final int fields;
  final bool button;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Skeletonizer.zone(
        effect: reduceMotion ? const SolidColorEffect() : const ShimmerEffect(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < fields; i++) ...[
              Bone.text(words: 2, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              const Bone(
                height: AppSizes.minTouchTarget,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (button)
              const Bone.button(
                height: AppSizes.minTouchTarget,
                uniRadius: AppRadius.pill,
              ),
          ],
        ),
      ),
    );
  }
}

/// Loading placeholder for an image or other box of a known shape.
class AppBoxSkeleton extends StatelessWidget {
  const AppBoxSkeleton({super.key, required this.aspectRatio});

  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExcludeSemantics(
      child: Skeletonizer.zone(
        effect: reduceMotion ? const SolidColorEffect() : const ShimmerEffect(),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: const Bone(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
          ),
        ),
      ),
    );
  }
}
