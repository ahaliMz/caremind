import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import 'modals/forgot_password_dialog.dart';
import 'pages/auth_page.dart';

/// `/login` (redirects to its first tab), `/login/sign-in`, `/login/sign-up`,
/// and `/login/sign-in/forgot-password`. All full screen: signed-out people
/// have no bottom navigation.
List<RouteBase> authRoutes() => appTabRoutes(
  path: AppPaths.login,
  showBottomNav: false,
  builder: (context, state, tabIndex) => AuthPage(
    tab: AuthTab.values[tabIndex],
    from: state.uri.queryParameters['from'],
  ),
  tabs: [
    // Same order as AuthTab.values.
    AppTab(
      AuthTab.signIn.segment,
      routes: [
        appDialogRoute(
          path: 'forgot-password',
          builder: (context, state) => ForgotPasswordDialog(
            step: ResetStep.fromQuery(state.uri.queryParameters['step']),
          ),
        ),
      ],
    ),
    AppTab(AuthTab.signUp.segment),
  ],
);
