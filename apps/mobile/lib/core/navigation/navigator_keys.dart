import 'package:flutter/widgets.dart';

/// The app's root navigator. go_router uses it, and services without a
/// BuildContext (alarm and notification handlers) reach the navigator through it.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
