import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_motion.dart';

/// What a section is showing. The cross-fade is keyed by this, never by the
/// data, so a refresh that keeps the data does not animate (9D-B.6).
enum ViewState {
  loading,
  content,
  error;

  /// Content as soon as there is a value (also while refreshing or after a
  /// failed refresh), so loaded data never flashes back to a skeleton.
  static ViewState of(AsyncValue<Object?> value) => value.hasValue
      ? content
      : value.hasError
      ? error
      : loading;
}

/// Cross-fades a section between skeleton, content, empty and error
/// (CLAUDE.md 9D-B.6). Reduced motion swaps at once.
class AppStateSwitcher extends StatelessWidget {
  const AppStateSwitcher({super.key, required this.state, required this.child});

  /// Which state [child] shows; a change of state plays the cross-fade.
  final Object state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : AppMotion.fadeThroughIncomingFade,
      reverseDuration: reduceMotion
          ? Duration.zero
          : AppMotion.fadeThroughOutgoingFade,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve.flipped,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        alignment: AlignmentDirectional.topCenter,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey<Object>(state), child: child),
    );
  }
}

/// A section that grows open (or closes) instead of pushing the page in one
/// jump, for example when its first data arrives (9D-B.6).
class AppSizeReveal extends StatelessWidget {
  const AppSizeReveal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSize(
      duration: reduceMotion ? Duration.zero : AppMotion.reveal,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}
