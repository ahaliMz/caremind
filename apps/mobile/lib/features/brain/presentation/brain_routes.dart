import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import 'pages/brain_page.dart';

/// /elderly/brain: full screen (the elderly app has no bottom navigation).
GoRoute brainRoute() => appRoute(
  path: 'brain',
  showBottomNav: false,
  builder: (_, _) => const BrainPage(),
);
