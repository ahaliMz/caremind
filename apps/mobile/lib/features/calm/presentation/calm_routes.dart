import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import 'pages/calm_page.dart';

/// /elderly/calm: full screen (the elderly app has no bottom navigation).
GoRoute calmRoute() => appRoute(
  path: 'calm',
  showBottomNav: false,
  builder: (_, _) => const CalmPage(),
);
