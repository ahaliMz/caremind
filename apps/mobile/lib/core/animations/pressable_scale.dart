import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Press feedback for tappable cards (CLAUDE.md 9D-B.4): the child shrinks to
/// [AppMotion.pressedScale] while pressed and springs back.
///
/// It listens with a raw [Listener], so it never competes with the child's own
/// InkWell or button, and it lets go as soon as the pointer moves past the touch
/// slop (a scroll never leaves a card shrunk).
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  Offset? _downAt;
  DateTime? _downTime;
  Timer? _release;

  void _down(PointerDownEvent event) {
    _release?.cancel();
    _downAt = event.position;
    _downTime = DateTime.now();
    setState(() => _pressed = true);
  }

  void _move(PointerMoveEvent event) {
    final start = _downAt;
    if (start != null && (event.position - start).distance > kTouchSlop) {
      _up(immediate: true);
    }
  }

  void _up({bool immediate = false}) {
    _downAt = null;
    if (!_pressed) return;
    final heldFor = DateTime.now().difference(_downTime ?? DateTime.now());
    final remaining = AppMotion.pressedMinHold - heldFor;
    if (immediate || remaining <= Duration.zero) {
      setState(() => _pressed = false);
      return;
    }
    // Keep quick taps visible for the minimum hold time.
    _release = Timer(remaining, () {
      if (mounted) setState(() => _pressed = false);
    });
  }

  @override
  void dispose() {
    _release?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (_) => _up(),
      onPointerCancel: (_) => _up(immediate: true),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? AppMotion.pressedScale : 1,
        duration: reduceMotion ? Duration.zero : AppMotion.pressedRelease,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}
