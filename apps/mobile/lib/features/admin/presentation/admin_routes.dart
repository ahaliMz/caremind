import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import '../../auth/presentation/modals/sign_out_dialog.dart';
import '../../profile/presentation/profile_routes.dart';
import 'modals/admin_drawer.dart';
import 'modals/template_edit_dialog.dart';
import 'pages/admin_page.dart';

/// The admin panel: `/admin` opens the users tab. The menu and the profile
/// are mounted under every tab (one builder each, CLAUDE.md 9C-C.5).
List<RouteBase> adminRoutes() {
  List<RouteBase> shared(AdminTab tab) => [
    profileRoute(showBottomNav: false),
    appDrawerRoute(
      path: 'menu',
      builder: (_, _) => AdminDrawer(tab: tab),
      routes: [
        appDialogRoute(
          path: 'sign-out',
          builder: (_, _) => const SignOutDialog(),
        ),
      ],
    ),
  ];

  return appTabRoutes(
    path: AppPaths.adminHome,
    showBottomNav: false,
    builder: (_, _, tabIndex) => AdminPage(tab: AdminTab.values[tabIndex]),
    tabs: [
      // Same order as AdminTab.values.
      AppTab(AdminTab.users.segment, routes: shared(AdminTab.users)),
      AppTab(AdminTab.audit.segment, routes: shared(AdminTab.audit)),
      AppTab(
        AdminTab.templates.segment,
        routes: [
          ...shared(AdminTab.templates),
          appDialogRoute(
            path: ':templateId/edit',
            builder: (_, s) => TemplateEditDialog(
              templateId:
                  int.tryParse(s.pathParameters['templateId'] ?? '') ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
}
