import 'package:caremind/core/navigation/app_paths.dart';
import 'package:caremind/features/ai_chat/domain/chat_message.dart';
import 'package:caremind/features/calm/presentation/pages/calm_page.dart';
import 'package:caremind/features/calm/presentation/widgets/calm_entry_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/calm_fakes.dart';
import '../../helpers/chat_fakes.dart';
import '../../helpers/chat_test_app.dart';
import '../../helpers/mood_fakes.dart';

void main() {
  const sizes = [Size(320, 568), Size(360, 640), Size(412, 915)];
  const scales = [0.85, 1.0, 1.3, 2.0];

  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    double scale = 1.0,
    FakeChatRepository? chat,
    FakeCalmRepository? calm,
    FakeMoodRepository? mood,
    DateTime? now,
  }) async {
    final router = buildChatTestRouter(initialLocation: location);
    await tester.pumpWidget(
      chatTestApp(
        router: router,
        repository: chat ?? FakeChatRepository(),
        calmRepository: calm,
        moodRepository: mood,
        textScale: scale,
        now: now,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets(
    'the calm page fits every size and text scale, idle and while breathing',
    (tester) async {
      addTearDown(tester.view.reset);
      for (final size in sizes) {
        for (final scale in scales) {
          tester.view.physicalSize = size * 3;
          tester.view.devicePixelRatio = 3;
          await open(tester, AppPaths.elderlyCalm, scale: scale);
          expect(
            tester.takeException(),
            isNull,
            reason: 'idle overflow at $size × $scale',
          );

          await tester.ensureVisible(find.text('শুরু করুন'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('শুরু করুন'));
          await tester.pump(const Duration(seconds: 2));
          expect(
            tester.takeException(),
            isNull,
            reason: 'running overflow at $size × $scale',
          );
          expect(
            find.text('শ্বাস নিন'),
            findsOneWidget,
            reason: 'started at $size × $scale',
          );
          await tester.ensureVisible(find.text('থামান'));
          await tester.pump();
          await tester.tap(find.text('থামান'));
          await tester.pumpAndSettle();
        }
      }
    },
  );

  testWidgets(
    'orientation shows the day, the date, the time of day and the family',
    (tester) async {
      await open(
        tester,
        AppPaths.elderlyCalm,
        now: DateTime(2026, 12, 13, 19, 5),
      );
      expect(find.text('আজ রবিবার'), findsOneWidget);
      expect(find.textContaining('সন্ধ্যা'), findsOneWidget);
      expect(find.textContaining('Nusrat Jahan Chowdhury'), findsWidgets);
      expect(find.text('আপনি নিরাপদে আছেন।'), findsOneWidget);
    },
  );

  testWidgets('only contacts with a phone number get a call button', (
    tester,
  ) async {
    await open(tester, AppPaths.elderlyCalm);
    // Built lazily: scroll until it exists, then fully into view.
    await tester.scrollUntilVisible(find.text('কারো সাথে কথা বলুন'), 300);
    await tester.ensureVisible(find.text('কারো সাথে কথা বলুন'));
    await tester.pumpAndSettle();
    expect(find.text('Nusrat Jahan Chowdhury-কে কল করুন'), findsOneWidget);
    expect(find.text('Dr. Abdul Karim Mazumder-কে কল করুন'), findsOneWidget);
    expect(find.textContaining('Kamal (no phone)-কে'), findsNothing);
  });

  testWidgets(
    'a link straight to the calm page has the home beneath, and back returns there',
    (tester) async {
      final router = await open(tester, AppPaths.elderlyCalm);
      expect(find.byType(CalmPage), findsOneWidget);
      expect(find.text('elderly home', skipOffstage: false), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('elderly home'), findsOneWidget);
    },
  );

  testWidgets('the home card speaks to the evening, and opens the calm page', (
    tester,
  ) async {
    GoRouter cardRouter() => GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: CalmEntryCard()),
        ),
        GoRoute(
          path: AppPaths.elderlyCalm,
          builder: (_, _) => const CalmPage(),
        ),
      ],
    );
    for (final (hour, title) in [
      (10, 'মন অস্থির লাগছে?'),
      (18, 'সন্ধ্যা হয়ে এসেছে'),
    ]) {
      // A fresh provider scope, so the new clock is used.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        chatTestApp(
          router: cardRouter(),
          repository: FakeChatRepository(),
          now: DateTime(2026, 12, 13, hour),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    }
    await tester.tap(find.byType(CalmEntryCard));
    await tester.pumpAndSettle();
    expect(find.byType(CalmPage), findsOneWidget);
  });

  testWidgets(
    'a fear answer in the elderly chat offers the calm page; the caregiver chat does not',
    (tester) async {
      final chat = FakeChatRepository(
        stored: [
          const ChatMessage(
            id: 'h1a',
            author: ChatAuthor.assistant,
            text: 'আমি আছি।',
            serverId: 1,
            offerCalm: true,
          ),
        ],
      );
      await open(tester, AppPaths.chat(ChatOwner.elderly), chat: chat);
      await tester.tap(find.text('শ্বাসের ব্যায়াম করুন'));
      await tester.pumpAndSettle();
      expect(find.byType(CalmPage), findsOneWidget);

      await open(
        tester,
        AppPaths.chat(ChatOwner.caregiver, elderlyId: 5),
        chat: chat,
      );
      expect(find.text('শ্বাসের ব্যায়াম করুন'), findsNothing);
    },
  );
}
