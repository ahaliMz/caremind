import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import 'pages/adherence_report_page.dart';

/// `report` under the caregiver's home tab (nav bar visible); `?elderly=`
/// chooses the person.
GoRoute reportRoute() => appRoute(
  path: 'report',
  builder: (_, s) => AdherenceReportPage(
    elderlyId: int.tryParse(s.uri.queryParameters[AppPaths.elderlyParam] ?? ''),
  ),
);
