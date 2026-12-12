import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'modal_pages.dart';
import 'navigator_keys.dart';

/// Registers a screen route (CLAUDE.md 9B-B).
///
/// `showBottomNav: true` keeps the screen inside its tab's stack; `false` opens it
/// on the root navigator above the shell, so tab state stays alive underneath.
GoRoute appRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  String? name,
  bool showBottomNav = true,
  bool fullscreenDialog = false,
  GoRouterRedirect? redirect,
  List<RouteBase> routes = const [],
}) {
  assert(
    !fullscreenDialog || !showBottomNav,
    'A full-screen dialog always hides the nav bar.',
  );
  assert(
    showBottomNav ||
        routes.every(
          (r) => r is GoRoute && r.parentNavigatorKey == rootNavigatorKey,
        ),
    'Children of a showBottomNav: false route must also use the root navigator.',
  );
  return GoRoute(
    path: path,
    name: name,
    parentNavigatorKey: showBottomNav ? null : rootNavigatorKey,
    redirect: redirect,
    pageBuilder: (context, state) => MaterialPage<Object?>(
      key: state.pageKey,
      fullscreenDialog: fullscreenDialog,
      child: builder(context, state),
    ),
    routes: routes,
  );
}

/// One in-page tab: its path segment and the routes drilled into from it.
class AppTab {
  const AppTab(this.segment, {this.routes = const []});

  final String segment;
  final List<RouteBase> routes;
}

/// In-page tabs with one path per tab (CLAUDE.md 9C-D). `tabs.first` is the
/// default tab. Switch tabs with `context.replace`, so the host page is reused
/// (no transition, no back entry).
List<RouteBase> appTabRoutes({
  required String path,
  required List<AppTab> tabs,
  required Widget Function(
    BuildContext context,
    GoRouterState state,
    int tabIndex,
  )
  builder,
  bool showBottomNav = true,
}) {
  return [
    // The bare host path opens the default tab and keeps any query parameters.
    GoRoute(
      path: path,
      parentNavigatorKey: showBottomNav ? null : rootNavigatorKey,
      redirect: (context, state) => state.uri
          .replace(path: '${state.uri.path}/${tabs.first.segment}')
          .toString(),
    ),
    for (final (index, tab) in tabs.indexed)
      appRoute(
        path: '$path/${tab.segment}',
        showBottomNav: showBottomNav,
        builder: (context, state) => builder(context, state, index),
        routes: tab.routes,
      ),
  ];
}

/// A dialog route on the root navigator (CLAUDE.md 9C-E). Never call showDialog.
GoRoute appDialogRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  bool barrierDismissible = true,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => DialogPage<Object?>(
      key: state.pageKey,
      barrierDismissible: barrierDismissible,
      child: builder(context, state),
    ),
    routes: routes,
  );
}

/// A modal bottom sheet route on the root navigator. Never call showModalBottomSheet.
GoRoute appSheetRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  bool isDismissible = true,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => BottomSheetPage<Object?>(
      key: state.pageKey,
      isDismissible: isDismissible,
      child: builder(context, state),
    ),
    routes: routes,
  );
}

/// Close or back: pop when there is a page beneath, otherwise go to [fallback].
void popOrGo(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
