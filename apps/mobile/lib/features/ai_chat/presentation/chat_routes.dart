import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_paths.dart';
import '../../../core/navigation/app_route.dart';
import 'modals/memory_photo_dialog.dart';
import 'modals/message_actions_sheet.dart';
import 'modals/new_chat_dialog.dart';
import 'pages/chat_page.dart';
import 'pages/chat_search_page.dart';
import 'state/chat_state.dart';

/// The assistant chat and everything opened from it, mounted under a role's
/// home (one builder, one mount per owner; CLAUDE.md 9C-C.5).
///
/// Full screen (no bottom navigation): the conversation is text-input centred.
GoRoute chatRoute(ChatOwner owner) {
  ChatScope scopeOf(GoRouterState state) => ChatScope(
    owner: owner,
    elderlyId: owner == ChatOwner.caregiver
        ? int.tryParse(state.uri.queryParameters[AppPaths.elderlyParam] ?? '')
        : null,
  );

  return appRoute(
    path: 'chat',
    showBottomNav: false,
    builder: (_, state) => ChatPage(
      scope: scopeOf(state),
      start: ChatStart.fromQuery(state.uri.queryParameters['start']),
    ),
    routes: [
      appRoute(
        path: 'search',
        showBottomNav: false,
        builder: (_, state) => ChatSearchPage(
          scope: scopeOf(state),
          query: state.uri.queryParameters['q'] ?? '',
        ),
      ),
      appDialogRoute(
        path: 'new',
        builder: (_, state) => NewChatDialog(scope: scopeOf(state)),
      ),
      appDialogRoute(
        path: 'photo/:memoryId',
        builder: (_, state) => MemoryPhotoDialog(
          memoryId: int.tryParse(state.pathParameters['memoryId'] ?? ''),
        ),
      ),
      appSheetRoute(
        path: 'message/:messageId',
        // Non-null: guaranteed by the route pattern.
        builder: (_, state) => MessageActionsSheet(
          scope: scopeOf(state),
          messageId: state.pathParameters['messageId']!,
        ),
      ),
    ],
  );
}
