import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// First appearance of a piece of content (CLAUDE.md 9D-B.3): it fades in, rises
/// [AppMotion.revealOffsetY] and grows from [AppMotion.revealStartScale].
///
/// Every reveal mounted in the same frame takes the next stagger slot, so a
/// group of items appears as one wave. Pass `animate: false` for content that
/// was already shown once (for example a chat bubble scrolled back into view),
/// so motion only marks something new.
class StaggeredReveal extends StatefulWidget {
  const StaggeredReveal({
    super.key,
    required this.child,
    this.animate = true,
    this.index,
  });

  final Widget child;
  final bool animate;

  /// Forces a stagger slot instead of taking the next free one.
  final int? index;

  @override
  State<StaggeredReveal> createState() => _StaggeredRevealState();
}

class _StaggeredRevealState extends State<StaggeredReveal>
    with SingleTickerProviderStateMixin {
  // Slot counter shared by every reveal mounted during the same frame.
  static Duration? _slotFrame;
  static int _slotCount = 0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.reveal,
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    if (!widget.animate) {
      _controller.value = 1;
      return;
    }
    final slot = widget.index ?? _takeSlot();
    final wait =
        AppMotion.revealStagger * slot.clamp(0, AppMotion.revealMaxSteps - 1);
    if (wait == Duration.zero) {
      _controller.forward();
    } else {
      _delay = Timer(wait, () {
        if (mounted) _controller.forward();
      });
    }
  }

  static int _takeSlot() {
    final frame = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    if (_slotFrame != frame) {
      _slotFrame = frame;
      _slotCount = 0;
    }
    return _slotCount++;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: show the final state at once (9D-C.1).
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _delay?.cancel();
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Same tree at every value, including the end (9D-C.2).
    return AnimatedBuilder(
      animation: _curved,
      child: widget.child,
      builder: (context, child) {
        final t = _curved.value;
        final scale =
            AppMotion.revealStartScale + (1 - AppMotion.revealStartScale) * t;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, AppMotion.revealOffsetY * (1 - t)),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}
