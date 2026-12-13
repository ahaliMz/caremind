import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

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

  /// Wraps each child of a `Column`, `Row` or box `ListView` in a reveal, so
  /// they appear as one wave. Spacing, dividers and flex children stay as
  /// they are (wrapping a `Flexible` would break its parent data).
  static List<Widget> wrapAll(List<Widget> children) => [
    for (final child in children)
      if (child is SizedBox ||
          child is Spacer ||
          child is Divider ||
          child is Flexible)
        child
      else
        // The child's key moves up too, so rows keep their identity when a
        // list changes.
        StaggeredReveal(key: child.key, child: child),
  ];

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

  /// The stagger wait is the first part of the same animation (no timer), so
  /// the reveal is one running animation from the first frame.
  CurvedAnimation? _curved;
  Animation<double> get _progress => _curved ?? _controller;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_started) {
      // Reduced motion turned on later: show the final state at once (9D-C.1).
      if (reduceMotion) _controller.value = 1;
      return;
    }
    _started = true;
    // Only content that is new animates: not reduced motion, not rows built
    // later by scrolling or load-more (see [RevealScope]).
    if (!widget.animate || reduceMotion || !RevealScope.isOpen(context)) {
      _controller.value = 1;
      return;
    }
    final slot = widget.index ?? _takeSlot();
    final wait =
        AppMotion.revealStagger * slot.clamp(0, AppMotion.revealMaxSteps - 1);
    final total = AppMotion.reveal + wait;
    _controller.duration = total;
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        wait.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.curve,
      ),
    );
    _controller.forward();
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
  void dispose() {
    _curved?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Same tree at every value, including the end (9D-C.2).
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final t = _progress.value;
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

/// Marks where content first appears (a loaded list or page body). Reveals
/// mounted during its first frame animate; reveals mounted later (rows
/// scrolled into view, load-more items) appear at once (9D-B.3, 9D-C.3).
class RevealScope extends StatefulWidget {
  const RevealScope({super.key, required this.child});

  final Widget child;

  /// False once the nearest scope has shown its first frame. True without a
  /// scope, so a lone reveal always animates.
  static bool isOpen(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_RevealWindow>()?.state._open ??
      true;

  @override
  State<RevealScope> createState() => _RevealScopeState();
}

class _RevealScopeState extends State<RevealScope> {
  bool _open = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open = false);
  }

  @override
  Widget build(BuildContext context) =>
      _RevealWindow(state: this, child: widget.child);
}

class _RevealWindow extends InheritedWidget {
  const _RevealWindow({required this.state, required super.child});

  final _RevealScopeState state;

  // The window only matters when a reveal is created; nothing rebuilds.
  @override
  bool updateShouldNotify(_RevealWindow oldWidget) => false;
}
