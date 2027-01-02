import 'package:caremind/core/widgets/app_memory_image.dart';
import 'package:caremind/features/ai_chat/domain/chat_message.dart';
import 'package:caremind/features/ai_chat/presentation/pages/chat_page.dart';
import 'package:caremind/features/ai_chat/presentation/widgets/chat_welcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../helpers/chat_fakes.dart';
import '../../../../helpers/chat_test_app.dart';

/// A busy conversation: long Bengali text, every card type, suggestions.
List<ChatMessage> _busyConversation() => [
  ...turn(
    1,
    'আমার চশমা কোথায় রেখেছি মনে পড়ছে না, একটু বলবে?',
    'চশমা রাখা আছে শোবার ঘরের টেবিলের ড্রয়ারে। ${'অনেক লম্বা উত্তর। ' * 12}',
  ),
  ChatMessage(
    id: 'h2a',
    author: ChatAuthor.assistant,
    serverId: 2,
    text:
        'ওষুধ "Metformin Hydrochloride Extended Release" (500mg) প্রতিদিন 09:00 সময়ের জন্য সেভ করা হয়েছে।',
    savedMedicine: const SavedMedicine(
      name: 'Metformin Hydrochloride Extended Release',
      dosage: '500mg',
    ),
    savedReminder: const SavedReminder(
      title: 'বিকেলে বাগানে হাঁটতে যাওয়া',
      timeOfDay: '17:00',
    ),
    contacts: const [
      CareContact(
        name: 'Nusrat Jahan Chowdhury (Daughter)',
        phone: '01700000001',
      ),
      CareContact(name: 'Dr. Abdul Karim', phone: '01700000002'),
    ],
    suggestedReplies: const [
      'Rahim Uddin Ahmed',
      'Karima Begum Chowdhury',
      'বাদ দাও',
    ],
  ),
];

void main() {
  const sizes = [Size(320, 568), Size(360, 640), Size(412, 915)];
  const scales = [0.85, 1.0, 1.3, 2.0];

  Future<void> pumpMatrix(
    WidgetTester tester,
    FakeChatRepository Function() repository,
  ) async {
    addTearDown(tester.view.reset);
    for (final size in sizes) {
      for (final scale in scales) {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        await tester.pumpWidget(
          chatTestApp(
            router: buildChatTestRouter(),
            repository: repository(),
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow at $size × $scale',
        );
      }
    }
  }

  testWidgets('the welcome screen fits every size and text scale', (
    tester,
  ) async {
    await pumpMatrix(tester, FakeChatRepository.new);
    expect(find.byType(ChatWelcome), findsOneWidget);
  });

  testWidgets('a busy conversation fits every size and text scale', (
    tester,
  ) async {
    await pumpMatrix(
      tester,
      () => FakeChatRepository(stored: _busyConversation()),
    );
    expect(find.byType(ChatPage), findsOneWidget);
  });

  testWidgets('typing and sending shows the question and the answer', (
    tester,
  ) async {
    final repo = FakeChatRepository();
    await tester.pumpWidget(
      chatTestApp(router: buildChatTestRouter(), repository: repo),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'কেমন আছো?');
    await tester.tap(find.byIcon(Iconsax.send_2));
    await tester.pumpAndSettle();

    expect(find.text('কেমন আছো?'), findsOneWidget);
    expect(find.text('Answer to কেমন আছো?'), findsOneWidget);
    expect(repo.sent.single.languageCode, 'bn');
  });

  testWidgets('a suggested reply is sent when tapped', (tester) async {
    final repo = FakeChatRepository(stored: _busyConversation());
    await tester.pumpWidget(
      chatTestApp(router: buildChatTestRouter(), repository: repo),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Karima Begum Chowdhury'));
    await tester.pumpAndSettle();
    expect(repo.sent.single.text, 'Karima Begum Chowdhury');
  });

  testWidgets('a spoken question is sent and the answer read aloud', (
    tester,
  ) async {
    final repo = FakeChatRepository();
    final mic = FakeSpeechInput();
    final speaker = FakeSpeechOutput();
    await tester.pumpWidget(
      chatTestApp(
        router: buildChatTestRouter(),
        repository: repo,
        speechIn: mic,
        speechOut: speaker,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Iconsax.microphone_2));
    await tester.pump();
    mic.hear('আজ কি ওষুধ?');
    await tester.pump();
    expect(
      find.widgetWithText(TextField, 'আজ কি ওষুধ?'),
      findsOneWidget,
      reason: 'heard words appear in the composer',
    );
    mic.finish();
    await tester.pumpAndSettle();

    expect(repo.sent.single.text, 'আজ কি ওষুধ?');
    expect(speaker.spoken, ['Answer to আজ কি ওষুধ?']);
  });

  testWidgets('the microphone permission is not asked when the chat opens', (
    tester,
  ) async {
    final mic = FakeSpeechInput();
    await tester.pumpWidget(
      chatTestApp(
        router: buildChatTestRouter(),
        repository: FakeChatRepository(),
        speechIn: mic,
      ),
    );
    await tester.pumpAndSettle();
    expect(mic.starts, 0);
    expect(find.byIcon(Iconsax.gallery_add), findsOneWidget);
  });

  testWidgets('user bubble renders attached photo thumbnail cleanly', (
    tester,
  ) async {
    final repo = FakeChatRepository(
      stored: [
        const ChatMessage(
          id: 'u1',
          author: ChatAuthor.user,
          text: 'নাতির ছবি',
          photoBase64: 'iVBORw0KGgo=',
        ),
      ],
    );
    await tester.pumpWidget(
      chatTestApp(router: buildChatTestRouter(), repository: repo),
    );
    await tester.pumpAndSettle();

    expect(find.text('নাতির ছবি'), findsOneWidget);
    expect(find.byType(AppMemoryImage), findsOneWidget);
  });

  testWidgets('undo chip sends targeted delete for saved medicine', (
    tester,
  ) async {
    final repo = FakeChatRepository(
      stored: [
        const ChatMessage(
          id: 'a1',
          author: ChatAuthor.assistant,
          text: 'ওষুধ সেভ হয়েছে।',
          actionTaken: 'medicine_added',
          savedMedicine: SavedMedicine(name: 'নাপা', dosage: '500mg'),
        ),
      ],
    );
    await tester.pumpWidget(
      chatTestApp(router: buildChatTestRouter(), repository: repo),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('বাতিল (Undo)'));
    await tester.pumpAndSettle();
    expect(repo.sent.single.text, contains('নাপা'));
  });
}
