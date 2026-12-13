import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import 'modals/switch_space_dialog.dart';
import 'pages/profile_page.dart';

/// The person's own profile, mounted under each role's area. Only elderly
/// people can switch care space, so only their mount has that dialog.
GoRoute profileRoute({
  required bool showBottomNav,
  bool canSwitchSpace = false,
}) => appRoute(
  path: 'profile',
  showBottomNav: showBottomNav,
  builder: (_, _) => const ProfilePage(),
  routes: [
    if (canSwitchSpace)
      appDialogRoute(
        path: 'switch-space',
        builder: (_, _) => const SwitchSpaceDialog(),
      ),
  ],
);
