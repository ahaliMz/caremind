import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
