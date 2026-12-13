import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_route.dart';
import 'modals/medical_details_sheet.dart';
import 'pages/elderly_profile_page.dart';
import 'pages/members_page.dart';

int _id(GoRouterState state) =>
    int.tryParse(state.pathParameters['elderlyId'] ?? '') ?? 0;

/// `members` and `elderly/:elderlyId` (with its edit sheet) under the
/// caregiver's More tab.
List<RouteBase> careSpaceRoutes() => [
  appRoute(path: 'members', builder: (_, _) => const MembersPage()),
  appRoute(
    path: 'elderly/:elderlyId',
    builder: (_, s) => ElderlyProfilePage(elderlyId: _id(s)),
    routes: [
      appSheetRoute(
        path: 'edit',
        builder: (_, s) => MedicalDetailsSheet(elderlyId: _id(s)),
      ),
    ],
  ),
];
