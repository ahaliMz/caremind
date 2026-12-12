import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

/// Page transition for every pushed screen (CLAUDE.md 9D-B.1).
///
/// The new page slides in from a third of the width while fading in; the page
/// below drifts a sixth of the width the other way while fading out. Back uses
/// the shorter reverse duration with the flipped curve, so it moves at once.
class SlideFadePageTransitionsBuilder extends PageTransitionsBuilder {
  const SlideFadePageTransitionsBuilder();

  static const double _incomingOffset = 1 / 3;
  static const double _outgoingOffset = 1 / 6;

  @override
  Duration get transitionDuration => AppMotion.pageTransition;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageTransitionReverse;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return _SlideFadeTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

class _SlideFadeTransition extends StatefulWidget {
  const _SlideFadeTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  State<_SlideFadeTransition> createState() => _SlideFadeTransitionState();
}

class _SlideFadeTransitionState extends State<_SlideFadeTransition> {
  late CurvedAnimation _primary;
  late CurvedAnimation _secondary;

  @override
  void initState() {
    super.initState();
    _primary = _curve(widget.animation);
    _secondary = _curve(widget.secondaryAnimation);
  }

  @override
  void didUpdateWidget(_SlideFadeTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _primary.dispose();
      _primary = _curve(widget.animation);
    }
    if (oldWidget.secondaryAnimation != widget.secondaryAnimation) {
      _secondary.dispose();
      _secondary = _curve(widget.secondaryAnimation);
    }
  }

  static CurvedAnimation _curve(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: AppMotion.curve,
    reverseCurve: AppMotion.curve.flipped,
  );

  @override
  void dispose() {
    _primary.dispose();
    _secondary.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final direction = isRtl ? -1.0 : 1.0;
    // The same widget tree at every animation value (9D-C.2): only the values change.
    return FadeTransition(
      opacity: _primary,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(
            SlideFadePageTransitionsBuilder._incomingOffset * direction,
            0,
          ),
          end: Offset.zero,
        ).animate(_primary),
        // Opaque behind the outgoing fade, so the page below fades into the
        // background colour instead of showing black.
        child: ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: FadeTransition(
            opacity: ReverseAnimation(_secondary),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset.zero,
                end: Offset(
                  -SlideFadePageTransitionsBuilder._outgoingOffset * direction,
                  0,
                ),
              ).animate(_secondary),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
