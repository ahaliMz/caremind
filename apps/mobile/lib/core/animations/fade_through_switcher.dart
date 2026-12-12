import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

/// Material fade-through between in-page panes (CLAUDE.md 9D-B.2): the old
/// pane fades out quickly, the new one waits a moment, fades in and grows from
/// 96 %. The old pane is removed once faded, so the height follows the new one.
class FadeThroughSwitcher extends StatelessWidget {
  const FadeThroughSwitcher({
    super.key,
    required this.index,
    required this.child,
  });

  /// Which pane is shown; a change of index plays the transition.
  final int index;
  final Widget child;

  static Duration get _incomingTotal =>
      AppMotion.fadeThroughIncomingDelay + AppMotion.fadeThroughIncomingScale;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : _incomingTotal,
      reverseDuration: reduceMotion
          ? Duration.zero
          : AppMotion.fadeThroughOutgoingFade,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) =>
          FadeThroughTransition(animation: animation, child: child),
      child: KeyedSubtree(key: ValueKey<int>(index), child: child),
    );
  }
}

/// One side of a fade-through. Running forward it is the incoming pane; in
/// reverse it is the outgoing pane, which only fades. The widget tree is the
/// same at every value (9D-C.2), so the pane's state survives the end.
class FadeThroughTransition extends StatelessWidget {
  const FadeThroughTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  static final double _delayFraction =
      AppMotion.fadeThroughIncomingDelay.inMicroseconds /
      (AppMotion.fadeThroughIncomingDelay + AppMotion.fadeThroughIncomingScale)
          .inMicroseconds;

  static final double _fadeEndFraction =
      (AppMotion.fadeThroughIncomingDelay + AppMotion.fadeThroughIncomingFade)
          .inMicroseconds /
      (AppMotion.fadeThroughIncomingDelay + AppMotion.fadeThroughIncomingScale)
          .inMicroseconds;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value;
        final outgoing = animation.status == AnimationStatus.reverse;
        final double opacity;
        final double scale;
        if (outgoing) {
          opacity = t;
          scale = 1;
        } else {
          final fade = Interval(
            _delayFraction,
            _fadeEndFraction,
            curve: AppMotion.curve,
          ).transform(t);
          final grow = Interval(
            _delayFraction,
            1,
            curve: AppMotion.curve,
          ).transform(t);
          opacity = fade;
          scale =
              AppMotion.fadeThroughStartScale +
              (1 - AppMotion.fadeThroughStartScale) * grow;
        }
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}
