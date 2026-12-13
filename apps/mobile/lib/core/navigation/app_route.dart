import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_time_picker_dialog.dart';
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
  LocalKey Function(GoRouterState state)? pageKey,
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
      key: pageKey?.call(state) ?? state.pageKey,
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
        // One page for all tabs of a host: `replace` between tabs then updates
        // that page instead of swapping it, so the host keeps its state and no
        // transition plays (9C-D.2). go_router would give each tab its own key.
        pageKey: (state) =>
            ValueKey<String>('tabs:${_hostLocation(state.matchedLocation)}'),
        builder: (context, state) => builder(context, state, index),
        routes: tab.routes,
      ),
  ];
}

/// The host part of a tab location: `/a/42/reviews` -> `/a/42`.
String _hostLocation(String matchedLocation) {
  final cut = matchedLocation.lastIndexOf('/');
  return cut <= 0 ? matchedLocation : matchedLocation.substring(0, cut);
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

/// A drawer route on the root navigator (CLAUDE.md 9C-E.7), mounted under the
/// screen that shows the menu button. Never use `Scaffold.drawer`.
GoRoute appDrawerRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  bool fromEnd = false,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => DrawerPage<Object?>(
      key: state.pageKey,
      fromEnd: fromEnd,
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

/// `time` under a form: a time picker that returns the chosen `TimeOfDay`.
/// Not in the deep-link allow-list: it only serves an open form (9C-E.5).
GoRoute timePickerRoute() => appDialogRoute(
  path: 'time',
  builder: (_, state) => AppTimePickerDialog(
    initial: AppTimePickerDialog.parse(state.uri.queryParameters['at']),
  ),
);
