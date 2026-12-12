import 'dart:async';

import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/deep_link_resolver.dart';
import 'package:caremind/core/utils/clock.dart';
import 'package:caremind/features/mood/data/mood_dtos.dart';
import 'package:caremind/features/mood/data/mood_repository_impl.dart';
import 'package:caremind/features/mood/domain/mood.dart';
import 'package:caremind/features/mood/presentation/state/mood_card_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mood_fakes.dart';

void main() {
  group('MoodHistoryDto', () {
    test('maps the server history to days, totals and the latest words', () {
      final history = MoodHistoryDto.fromJson({
        'elderly': {'id': 5, 'name': 'Karima Begum'},
        'days': [
          {'date': '2026-12-12', 'mood': 'low'},
          {'date': '2026-12-13', 'mood': null},
          {'date': 'not a date', 'mood': 'good'},
        ],
        'totals': {'good': 0, 'okay': 0, 'low': 1},
        'low_streak': 0,
        'latest': {'mood': 'low', 'note': '  একা লাগছে  ', 'source': 'chat'},
      }).toDomain();

      expect(history.elderlyId, 5);
      expect(history.days, hasLength(2), reason: 'a malformed date is dropped');
      expect(history.days.first.mood, Mood.low);
      expect(history.days.last.mood, isNull);
      expect(history.lowDays, 1);
      expect(
        history.latest,
        const MoodEntry(mood: Mood.low, fromChat: true, note: 'একা লাগছে'),
      );
    });

    test('a check-in answer with an unknown mood is rejected', () {
      expect(
        CheckInResponseDto.fromJson({'mood': 'angry', 'reply': 'x'}).toDomain(),
        isNull,
      );
      final ok = CheckInResponseDto.fromJson({
        'mood': 'low',
        'reply': ' আমি আছি ',
        'contacts': [
          {'name': '', 'phone': '0170'},
          {'name': 'No phone', 'phone': ''},
        ],
      }).toDomain();
      expect(ok?.reply, 'আমি আছি');
      expect(ok?.contacts, [const MoodContact(name: '0170', phone: '0170')]);
    });
  });

  group('resolveNotificationLocation', () {
    test('a low-mood alert opens the mood page for that person', () {
      expect(
        resolveNotificationLocation({
          'type': 'MOOD_LOW_ALERT',
          'elderly_id': '5',
        }),
        '/caregiver/home/mood/week?elderly=5',
      );
      expect(
        resolveNotificationLocation({
          'type': 'MOOD_LOW_ALERT',
          'elderly_id': 7,
        }),
        '/caregiver/home/mood/week?elderly=7',
      );
    });

    test('a bad id still opens the page, without an id', () {
      expect(
        resolveNotificationLocation({
          'type': 'MOOD_LOW_ALERT',
          'elderly_id': '-3',
        }),
        '/caregiver/home/mood/week',
      );
      expect(
        resolveNotificationLocation({
          'type': 'MOOD_LOW_ALERT',
          'elderly_id': '../admin',
        }),
        '/caregiver/home/mood/week',
      );
    });

    test('unknown or missing types navigate nowhere', () {
      expect(resolveNotificationLocation({'type': 'SOMETHING_ELSE'}), isNull);
      expect(resolveNotificationLocation({}), isNull);
      expect(resolveNotificationLocation({'type': '/admin'}), isNull);
    });
  });

  group('MoodCardController', () {
    late FakeMoodRepository repo;
    late ProviderContainer container;

    setUp(() {
      repo = FakeMoodRepository();
      container = ProviderContainer(
        overrides: [
          moodRepositoryProvider.overrideWithValue(repo),
          tzOffsetProvider.overrideWithValue(() => 360),
        ],
      );
      addTearDown(container.dispose);
      container.listen(moodCardControllerProvider, (_, _) {});
    });

    MoodCardState state() => container.read(moodCardControllerProvider);
    MoodCardController controller() =>
        container.read(moodCardControllerProvider.notifier);

    test(
      'asks when today has no check-in, and shows the answer after one',
      () async {
        await pumpEventQueue();
        expect(state().phase, MoodCardPhase.asking);

        await controller().checkIn(Mood.low, languageCode: 'bn');
        expect(state().phase, MoodCardPhase.answered);
        expect(
          state().result?.contacts,
          isNotEmpty,
          reason: 'people to call after a low answer',
        );
        expect(repo.checkIns, [Mood.low]);
      },
    );

    test('an earlier answer today shows the answered state at once', () async {
      repo.todayMood = Mood.good;
      container.invalidate(moodCardControllerProvider);
      await pumpEventQueue();
      expect(state().phase, MoodCardPhase.answered);
      expect(state().result, isNull);
    });

    test('a second tap while saving is ignored', () async {
      await pumpEventQueue();
      repo.checkInGate = Completer<void>();
      final first = controller().checkIn(Mood.good, languageCode: 'bn');
      await controller().checkIn(Mood.low, languageCode: 'bn');
      repo.checkInGate!.complete();
      await first;
      expect(repo.checkIns, [Mood.good]);
    });

    test('a failed save keeps the question open with the error', () async {
      await pumpEventQueue();
      repo.checkInFailure = const OfflineFailure();
      await controller().checkIn(Mood.okay, languageCode: 'bn');
      expect(state().phase, MoodCardPhase.asking);
      expect(state().submitError, isA<OfflineFailure>());
      expect(state().submitting, isNull);
    });

    test('a failed load offers a retry that works', () async {
      repo.todayFailure = const TimeoutFailure();
      container.invalidate(moodCardControllerProvider);
      await pumpEventQueue();
      expect(state().phase, MoodCardPhase.loadFailed);
      repo.todayFailure = null;
      await controller().load();
      expect(state().phase, MoodCardPhase.asking);
    });

    test('Change asks again', () async {
      repo.todayMood = Mood.good;
      container.invalidate(moodCardControllerProvider);
      await pumpEventQueue();
      controller().change();
      expect(state().phase, MoodCardPhase.asking);
    });
  });
}
