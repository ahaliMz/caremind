import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// A dialog presented as a route: Cupertino dialog route on iOS/macOS, Material elsewhere.
class DialogPage<T> extends Page<T> {
  const DialogPage({
    required this.child,
    this.barrierDismissible = true,
    super.key,
  });

  final Widget child;
  final bool barrierDismissible;

  @override
  Route<T> createRoute(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isApple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    late final ModalRoute<T> route;
    // Read the child from the current page so `replace` updates the content (9C-E.10).
    Widget currentChild(BuildContext _) =>
        (route.settings as DialogPage<T>).child;
    route = isApple
        ? CupertinoDialogRoute<T>(
            context: context,
            settings: this,
            barrierDismissible: barrierDismissible,
            builder: currentChild,
          )
        : DialogRoute<T>(
            context: context,
            settings: this,
            barrierDismissible: barrierDismissible,
            builder: currentChild,
          );
    return route;
  }
}

/// A modal bottom sheet presented as a route.
class BottomSheetPage<T> extends Page<T> {
  const BottomSheetPage({
    required this.child,
    this.isDismissible = true,
    super.key,
  });

  final Widget child;
  final bool isDismissible;

  @override
  Route<T> createRoute(BuildContext context) {
    late final ModalBottomSheetRoute<T> route;
    route = ModalBottomSheetRoute<T>(
      settings: this,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      builder: (_) => (route.settings as BottomSheetPage<T>).child,
    );
    return route;
  }
}

/// A drawer presented as a route, sliding in from the start (or end) edge.
/// RTL-aware; closes on back, scrim tap and a swipe toward its edge.
class DrawerPage<T> extends Page<T> {
  const DrawerPage({required this.child, this.fromEnd = false, super.key});

  /// The drawer content (built on `Drawer`).
  final Widget child;
  final bool fromEnd;

  @override
  Route<T> createRoute(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final fromLeft = fromEnd == isRtl;
    final theme = Theme.of(context);
    late final RawDialogRoute<T> route;
    route = RawDialogRoute<T>(
      settings: this,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor:
          theme.drawerTheme.scrimColor ??
          theme.colorScheme.scrim.withValues(alpha: AppOpacity.scrim),
      transitionDuration: AppMotion.drawer,
      pageBuilder: (context, _, _) => Align(
        alignment: fromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: _SwipeToClose(
          towardLeft: fromLeft,
          child: (route.settings as DrawerPage<T>).child,
        ),
      ),
      transitionBuilder: (context, animation, _, page) {
        final reduceMotion =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        if (reduceMotion) return page;
        return SlideTransition(
          position:
              Tween<Offset>(
                begin: Offset(fromLeft ? -1 : 1, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: AppMotion.curve,
                  reverseCurve: AppMotion.curve.flipped,
                ),
              ),
          child: page,
        );
      },
    );
    return route;
  }
}

/// Closes the drawer when it is flung toward its own edge.
class _SwipeToClose extends StatelessWidget {
  const _SwipeToClose({required this.towardLeft, required this.child});

  final bool towardLeft;
  final Widget child;

  static const _minFlingVelocity = 300.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        final closing = towardLeft
            ? v < -_minFlingVelocity
            : v > _minFlingVelocity;
        if (closing) Navigator.of(context).maybePop();
      },
      child: child,
    );
  }
}
