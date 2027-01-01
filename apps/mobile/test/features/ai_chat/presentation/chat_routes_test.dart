import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/features/ai_chat/presentation/modals/memory_photo_dialog.dart';
import 'package:caremind/features/ai_chat/presentation/modals/message_actions_sheet.dart';
import 'package:caremind/features/ai_chat/presentation/modals/new_chat_dialog.dart';
import 'package:caremind/features/ai_chat/presentation/pages/chat_page.dart';
import 'package:caremind/features/ai_chat/presentation/pages/chat_search_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../helpers/chat_fakes.dart';
import '../../../helpers/chat_test_app.dart';

void main() {
  late FakeChatRepository repo;

  setUp(
    () =>
        repo = FakeChatRepository(stored: turn(1, 'চশমা কোথায়?', 'ড্রয়ারে।')),
  );

  Future<GoRouter> start(WidgetTester tester, String location) async {
    final router = buildChatTestRouter(initialLocation: location);
    await tester.pumpWidget(chatTestApp(router: router, repository: repo));
    await tester.pumpAndSettle();
    return router;
  }

  String locationOf(GoRouter router) => router.state.uri.toString();

  group(
    'route table: every chat location opens its page with the chat beneath',
    () {
      final cases = <String, Type>{
        AppPaths.chat(ChatOwner.elderly): ChatPage,
        AppPaths.chatSearch(ChatOwner.elderly, query: 'চশমা'): ChatSearchPage,
        AppPaths.chatNew(ChatOwner.elderly): NewChatDialog,
        AppPaths.chatPhoto(ChatOwner.elderly, 7): MemoryPhotoDialog,
        AppPaths.chatMessage(ChatOwner.elderly, 'h1a'): MessageActionsSheet,
        AppPaths.chat(ChatOwner.caregiver, elderlyId: 5): ChatPage,
        AppPaths.chatSearch(ChatOwner.caregiver, elderlyId: 5, query: 'x'):
            ChatSearchPage,
        AppPaths.chatNew(ChatOwner.caregiver, elderlyId: 5): NewChatDialog,
        AppPaths.chatMessage(ChatOwner.caregiver, 'h1u', elderlyId: 5):
            MessageActionsSheet,
      };
      for (final entry in cases.entries) {
        testWidgets(entry.key, (tester) async {
          await start(tester, entry.key);
          expect(find.byType(entry.value), findsOneWidget);
          expect(find.byType(ChatPage, skipOffstage: false), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    },
  );

  testWidgets(
    'cold start into a message sheet: back pops one level at a time',
    (tester) async {
      final router = await start(
        tester,
        AppPaths.chatMessage(ChatOwner.elderly, 'h1a'),
      );
      expect(find.byType(MessageActionsSheet), findsOneWidget);
      expect(
        find.text('ড্রয়ারে।'),
        findsWidgets,
        reason: 'the sheet shows the message',
      );
      expect(find.text('elderly home', skipOffstage: false), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(MessageActionsSheet), findsNothing);
      expect(find.byType(ChatPage), findsOneWidget);
      expect(locationOf(router), AppPaths.chat(ChatOwner.elderly));

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('elderly home'), findsOneWidget);
    },
  );

  testWidgets(
    'a link to a message that is gone shows "not in the chat" instead of crashing',
    (tester) async {
      await start(tester, AppPaths.chatMessage(ChatOwner.elderly, 'h999a'));
      expect(find.byType(MessageActionsSheet), findsOneWidget);
      expect(find.text('এই বার্তাটি আর চ্যাটে নেই।'), findsOneWidget);
    },
  );

  testWidgets('photo links with a bad or deleted id show "not available"', (
    tester,
  ) async {
    await start(tester, '/elderly/chat/photo/abc');
    expect(find.text('ছবিটি আর পাওয়া যাচ্ছে না।'), findsOneWidget);
  });

  testWidgets(
    'the caregiver chat keeps the selected person on every chat location',
    (tester) async {
      final router = await start(
        tester,
        AppPaths.chat(ChatOwner.caregiver, elderlyId: 5),
      );
      await tester.tap(find.byIcon(Iconsax.search_normal));
      await tester.pumpAndSettle();
      expect(
        locationOf(router),
        AppPaths.chatSearch(ChatOwner.caregiver, elderlyId: 5),
      );

      router.pop();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'hello');
      await tester.tap(find.byIcon(Iconsax.send_2));
      await tester.pumpAndSettle();
      expect(repo.sent.single.elderlyId, 5);
    },
  );

  testWidgets('search keeps its text in ?q= without adding back history', (
    tester,
  ) async {
    final router = await start(
      tester,
      AppPaths.chatSearch(ChatOwner.elderly, query: 'চশমা'),
    );
    expect(
      find.text('চশমা কোথায়?'),
      findsOneWidget,
      reason: 'restored from the link',
    );

    await tester.enterText(find.byType(TextField), 'ড্রয়ার');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(
      locationOf(router),
      AppPaths.chatSearch(ChatOwner.elderly, query: 'ড্রয়ার'),
    );

    router.pop();
    await tester.pumpAndSettle();
    expect(
      find.byType(ChatPage),
      findsOneWidget,
      reason: 'one back leaves search',
    );
  });

  testWidgets('new chat dialog: cancel keeps the chat, confirm clears it', (
    tester,
  ) async {
    final router = await start(tester, AppPaths.chat(ChatOwner.elderly));
    await tester.tap(find.byIcon(Iconsax.edit_2));
    await tester.pumpAndSettle();
    expect(find.byType(NewChatDialog), findsOneWidget);

    await tester.tap(find.text('বাতিল'));
    await tester.pumpAndSettle();
    expect(repo.clearCalls, 0);
    expect(find.text('ড্রয়ারে।'), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.edit_2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('নতুন শুরু করুন'));
    await tester.pumpAndSettle();
    expect(repo.clearCalls, 1);
    expect(find.byType(NewChatDialog), findsNothing);
    expect(find.text('ড্রয়ারে।'), findsNothing);
    expect(locationOf(router), AppPaths.chat(ChatOwner.elderly));
  });

  testWidgets('long-pressing a message opens its options sheet', (
    tester,
  ) async {
    final router = await start(tester, AppPaths.chat(ChatOwner.elderly));
    await tester.longPress(find.text('ড্রয়ারে।'));
    await tester.pumpAndSettle();
    expect(find.byType(MessageActionsSheet), findsOneWidget);
    expect(locationOf(router), AppPaths.chatMessage(ChatOwner.elderly, 'h1a'));
  });
}
