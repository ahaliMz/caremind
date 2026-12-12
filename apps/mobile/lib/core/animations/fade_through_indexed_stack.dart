import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import 'fade_through_switcher.dart';

/// The tab shell's container (CLAUDE.md 9D-B.2): every tab stays mounted
/// (its stack, scroll position and input survive) and the newly selected tab
/// fades through in. Each child keeps the same wrapper at every animation
/// value, so switching never remounts a tab.
class FadeThroughIndexedStack extends StatefulWidget {
  const FadeThroughIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<FadeThroughIndexedStack> createState() =>
      _FadeThroughIndexedStackState();
}

class _FadeThroughIndexedStackState extends State<FadeThroughIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration:
        AppMotion.fadeThroughIncomingDelay + AppMotion.fadeThroughIncomingScale,
    value: 1,
  );

  @override
  void didUpdateWidget(FadeThroughIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, child) in widget.children.indexed)
          Offstage(
            offstage: i != widget.index,
            child: TickerMode(
              enabled: i == widget.index,
              child: FadeThroughTransition(
                animation: i == widget.index
                    ? _controller
                    : kAlwaysCompleteAnimation,
                child: child,
              ),
            ),
          ),
      ],
    );
  }
}
