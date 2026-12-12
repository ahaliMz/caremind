import 'package:flutter/widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
