import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import '../domain/alert.dart';
import 'modals/alert_detail_sheet.dart';
import 'modals/reset_code_dialog.dart';
import 'modals/sos_alarm_dialog.dart';
import 'pages/alerts_page.dart';

int _id(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '') ?? 0;

/// `alerts` under the caregiver's home tab, with the dialog or sheet each
/// alert notification opens (Decision Record mapping).
GoRoute alertsRoute() => appRoute(
  path: 'alerts',
  builder: (_, _) => const AlertsPage(),
  routes: [
    appDialogRoute(
      path: 'sos/:alertId',
      barrierDismissible: false,
      builder: (_, s) => SosAlarmDialog(alertId: _id(s, 'alertId')),
    ),
    appSheetRoute(
      path: 'missed/:logId',
      builder: (_, s) =>
          AlertDetailSheet(kind: AlertKind.missedDose, id: _id(s, 'logId')),
    ),
    appSheetRoute(
      path: 'confusion/:eventId',
      builder: (_, s) =>
          AlertDetailSheet(kind: AlertKind.confusion, id: _id(s, 'eventId')),
    ),
    appDialogRoute(
      path: 'reset-code',
      builder: (_, s) => ResetCodeDialog(
        code: s.uri.queryParameters['code'] ?? '',
        name: s.uri.queryParameters['name'] ?? '',
      ),
    ),
  ],
);
