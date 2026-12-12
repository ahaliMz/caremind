import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import 'pages/caregiver_mood_page.dart';

/// The caregiver's mood page under the caregiver home: /caregiver/mood/week and
/// /caregiver/mood/month (the bare /caregiver/mood opens the week). Full screen
/// until the caregiver tab shell is migrated.
List<RouteBase> caregiverMoodRoutes() => appTabRoutes(
  path: 'mood',
  showBottomNav: false,
  tabs: [for (final range in MoodRange.values) AppTab(range.segment)],
  builder: (_, state, tabIndex) => CaregiverMoodPage(
    elderlyId: int.tryParse(
      state.uri.queryParameters[AppPaths.elderlyParam] ?? '',
    ),
    range: MoodRange.values[tabIndex],
  ),
);
