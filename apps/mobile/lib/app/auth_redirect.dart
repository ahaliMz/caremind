import '../core/navigation/app_paths.dart';

/// The one place that decides where a signed-out, loading or signed-in person
/// may be (CLAUDE.md 9B-D). Screens never check login state themselves.
String? authRedirect({
  required bool isLoading,
  required bool isAuthenticated,
  required String? role,
  required Uri location,
}) {
  final path = location.path;
  final atSplash = path == AppPaths.splash;
  // The sign-in page, its tabs and its dialogs are open to signed-out people.
  final atLogin =
      path == AppPaths.login || path.startsWith('${AppPaths.login}/');

  // Session still being restored: wait on the splash, remembering where to go.
  if (isLoading) {
    return atSplash ? null : AppPaths.splashFrom(location.toString());
  }

  final pending = (atSplash || atLogin)
      ? location.queryParameters['from']
      : location.toString();

  if (!isAuthenticated) {
    return atLogin ? null : AppPaths.loginFrom(pending);
  }

  final home = AppPaths.homeFor(role);
  final area = AppPaths.areaFor(role);
  // A role without an app home (for example an unknown role) stays on the login screen.
  if (home == null || area == null) {
    return atLogin ? null : AppPaths.login;
  }

  if (atSplash || atLogin) {
    return _allowed(pending, area) ? pending : home;
  }

  // Each role only reaches its own part of the app.
  return _allowed(location.toString(), area) ? null : home;
}

bool _allowed(String? location, String area) =>
    AppPaths.isInternal(location) &&
    (location == area ||
        location!.startsWith('$area/') ||
        location.startsWith('$area?'));
