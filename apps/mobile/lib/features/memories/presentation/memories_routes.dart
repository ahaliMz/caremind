import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import '../domain/memory.dart';
import 'modals/memory_dialogs.dart';
import 'modals/memory_sheet.dart';
import 'pages/memory_bank_page.dart';
import 'pages/record_memory_page.dart';
import 'pages/timeline_page.dart';
import 'state/memories_providers.dart';

int _id(GoRouterState state) =>
    int.tryParse(state.pathParameters['memoryId'] ?? '') ?? 0;

List<RouteBase> _memoryModals(MemoryOwner owner) => [
  appSheetRoute(
    path: ':memoryId/edit',
    builder: (_, s) => MemorySheet(owner: owner, memoryId: _id(s)),
  ),
  appDialogRoute(
    path: ':memoryId/delete',
    builder: (_, s) => DeleteMemoryDialog(owner: owner, memoryId: _id(s)),
  ),
  appDialogRoute(
    path: ':memoryId/photo',
    builder: (_, s) => MemoryPhotoViewDialog(memoryId: _id(s)),
  ),
];

/// The caregiver's Memory tab root (`/caregiver/memories?category=`).
GoRoute caregiverMemoriesRoute() => appRoute(
  path: AppPaths.caregiverMemoriesRoot,
  builder: (_, s) => MemoryBankPage(
    category: MemoryCategory.fromSegment(s.uri.queryParameters['category']),
  ),
  routes: [
    appSheetRoute(
      path: 'new',
      builder: (_, _) => const MemorySheet(owner: MemoryOwner.caregiver),
    ),
    ..._memoryModals(MemoryOwner.caregiver),
  ],
);

/// `timeline` under the elderly home: saved memories, and "record a memory"
/// (full screen) before the `:memoryId` routes.
GoRoute elderlyTimelineRoute() => appRoute(
  path: 'timeline',
  showBottomNav: false,
  builder: (_, _) => const TimelinePage(),
  routes: [
    appRoute(
      path: 'new',
      showBottomNav: false,
      builder: (_, _) => const RecordMemoryPage(),
    ),
    ..._memoryModals(MemoryOwner.elderly),
  ],
);
