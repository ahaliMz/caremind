import 'package:caremind/features/ai_chat/data/ask_response_dto.dart';
import 'package:caremind/features/ai_chat/data/history_item_dto.dart';
import 'package:caremind/features/ai_chat/domain/assistant_destination.dart';
import 'package:caremind/features/ai_chat/domain/chat_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AskResponseDto', () {
    test('maps a full server answer to a chat message', () {
      final message = AskResponseDto.fromJson({
        'success': true,
        'answer': '  ওষুধ সেভ করা হয়েছে।  ',
        'intent': 'add_medicine',
        'action_taken': 'navigate',
        'navigate_to': 'medicines',
        'question_id': 42,
        'matched_image_data': 'abc',
        'matched_memory_id': 7,
        'contacts': [
          {'name': 'Nira', 'phone': '0170', 'role': 'Caregiver'},
          {'name': 'No phone', 'phone': ''},
        ],
        'created_medicine': {'id': 3, 'name': 'Napa', 'dosage': '500mg'},
        'created_reminder': {
          'id': 9,
          'title': 'হাঁটা',
          'time_of_day': '17:00',
          'repeat_type': 'daily',
        },
        'suggested_replies': ['Rahim Uddin', '  ', 'Karima Begum'],
      }).toMessage(id: 'l1');

      expect(message.author, ChatAuthor.assistant);
      expect(message.text, 'ওষুধ সেভ করা হয়েছে।');
      expect(message.serverId, 42);
      expect(message.destination, AssistantDestination.medicines);
      expect(message.photoBase64, 'abc');
      expect(message.photoMemoryId, 7);
      expect(message.contacts, [
        const CareContact(name: 'Nira', phone: '0170'),
      ]);
      expect(
        message.savedMedicine,
        const SavedMedicine(name: 'Napa', dosage: '500mg'),
      );
      expect(
        message.savedReminder,
        const SavedReminder(title: 'হাঁটা', timeOfDay: '17:00'),
      );
      expect(message.suggestedReplies, ['Rahim Uddin', 'Karima Begum']);
    });

    test('uses safe defaults for a minimal answer', () {
      final message = AskResponseDto.fromJson({
        'answer': 'Hello',
        'contacts': [],
      }).toMessage(id: 'l2');
      expect(message.text, 'Hello');
      expect(message.destination, isNull);
      expect(message.photoMemoryId, isNull);
      expect(message.savedMedicine, isNull);
      expect(message.suggestedReplies, isEmpty);
    });

    test('only a navigate action opens a screen', () {
      final message = AskResponseDto.fromJson({
        'answer': 'x',
        'action_taken': 'chat',
        'navigate_to': 'medicines',
      }).toMessage(id: 'l3');
      expect(message.destination, isNull);
    });

    test('unknown navigation targets are ignored', () {
      expect(AssistantDestination.fromServer('settings'), isNull);
      expect(
        AssistantDestination.fromServer('timeline'),
        AssistantDestination.memories,
      );
      expect(
        AssistantDestination.fromServer('medical_card'),
        AssistantDestination.medicalCard,
      );
      expect(
        AssistantDestination.fromServer('calm'),
        AssistantDestination.calm,
      );
      expect(
        AssistantDestination.fromServer('brain'),
        AssistantDestination.brain,
      );
      expect(
        AssistantDestination.fromServer('members'),
        AssistantDestination.members,
      );
      expect(
        AssistantDestination.fromServer('mood'),
        AssistantDestination.mood,
      );
      expect(AssistantDestination.fromServer('sos'), AssistantDestination.sos);
    });
  });

  group('HistoryItemDto', () {
    test('turns a logged turn into a question and an answer bubble', () {
      final messages = HistoryItemDto.fromJson({
        'id': 5,
        'question_text': ' Q ',
        'answer_text': 'A',
        'intent': 'question',
      }).toMessages();
      expect(messages.map((m) => m.id), ['h5u', 'h5a']);
      expect(messages.map((m) => m.serverId), [5, 5]);
      expect(messages.first.text, 'Q');
    });

    test('skips an empty side', () {
      final messages = HistoryItemDto.fromJson({
        'id': 6,
        'question_text': 'Q',
        'answer_text': '',
      }).toMessages();
      expect(messages.length, 1);
    });
  });
}
