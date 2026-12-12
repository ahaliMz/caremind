import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/features/ai_chat/presentation/pages/chat_page.dart';
import 'package:caremind/features/ai_chat/presentation/state/chat_state.dart';
import 'package:caremind/features/reminisce/presentation/widgets/reminisce_entry_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/chat_fakes.dart';
import '../../helpers/chat_test_app.dart';

void main() {
  test('the chat link carries the opening and the person', () {
    expect(
      AppPaths.chat(ChatOwner.elderly, start: ChatStart.reminisce),
      '/elderly/chat?start=reminisce',
    );
    expect(
      AppPaths.chat(ChatOwner.caregiver, elderlyId: 5),
      '/caregiver/home/chat?elderly=5',
    );
    expect(ChatStart.fromQuery('reminisce'), ChatStart.reminisce);
    expect(ChatStart.fromQuery('../admin'), isNull);
  });

  testWidgets(
    'opening the chat with ?start=reminisce sends the opener once and cleans the link',
    (tester) async {
      final chat = FakeChatRepository();
      final router = buildChatTestRouter(
        initialLocation: AppPaths.chat(
          ChatOwner.elderly,
          start: ChatStart.reminisce,
        ),
      );
      await tester.pumpWidget(chatTestApp(router: router, repository: chat));
      await tester.pumpAndSettle();

      expect(chat.sent.map((r) => r.text), ['পুরনো দিনের গল্প করি']);
      expect(router.state.uri.toString(), AppPaths.chat(ChatOwner.elderly));

      // Rebuilding or coming back to the chat never sends it again.
      await tester.pumpWidget(chatTestApp(router: router, repository: chat));
      await tester.pumpAndSettle();
      expect(chat.sent, hasLength(1));
    },
  );

  testWidgets('the home card opens the chat and starts the talk', (
    tester,
  ) async {
    final chat = FakeChatRepository();
    final router = GoRouter(
      initialLocation: '/elderly',
      routes: [
        GoRoute(
          path: '/elderly',
          builder: (_, _) =>
              const Scaffold(body: Center(child: ReminisceEntryCard())),
          routes: [
            GoRoute(
              path: 'chat',
              builder: (_, s) => ChatPage(
                scope: const ChatScope(owner: ChatOwner.elderly),
                start: ChatStart.fromQuery(s.uri.queryParameters['start']),
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(chatTestApp(router: router, repository: chat));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ReminisceEntryCard));
    await tester.pumpAndSettle();
    expect(find.byType(ChatPage), findsOneWidget);
    expect(chat.sent.single.text, 'পুরনো দিনের গল্প করি');
  });
}
