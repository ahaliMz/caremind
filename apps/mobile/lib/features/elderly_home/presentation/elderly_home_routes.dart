import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import '../../auth/presentation/modals/sign_out_dialog.dart';
import 'modals/elderly_drawer.dart';
import 'pages/elderly_home_page.dart';

/// The elderly home (`/elderly`, no bottom navigation) with its drawer.
/// [routes] are the screens opened from it (medicines, reminders, chat, …).
GoRoute elderlyHomeRoute({List<RouteBase> routes = const []}) => appRoute(
  path: AppPaths.elderlyHome,
  showBottomNav: false,
  builder: (_, _) => const ElderlyHomePage(),
  routes: [
    appDrawerRoute(
      path: 'menu',
      builder: (_, _) => const ElderlyDrawer(),
      routes: [
        appDialogRoute(
          path: 'sign-out',
          builder: (_, _) => const SignOutDialog(),
        ),
      ],
    ),
    ...routes,
  ],
);
