import 'package:caremind/core/l10n/app_localizations_en.dart';
import 'package:caremind/core/voice/speech_output.dart';
import 'package:caremind/features/calm/data/calm_dtos.dart';
import 'package:caremind/features/calm/data/calm_repository_impl.dart';
import 'package:caremind/features/calm/domain/calm.dart';
import 'package:caremind/features/calm/presentation/state/breathing_controller.dart';
import 'package:caremind/features/calm/presentation/widgets/orientation_card.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/calm_fakes.dart';
import '../../helpers/chat_fakes.dart';

class _MemoryCache implements ContactCache {
  List<dynamic> saved = [];

  @override
  Future<List<dynamic>> read() async => saved;

  @override
  Future<void> write(List<dynamic> contacts) async => saved = contacts;
}

/// A Dio whose every request fails as if there were no network.
Dio _offlineDio() => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
    ),
  );

/// A Dio that answers the orientation request.
Dio _onlineDio(Map<String, dynamic> body) => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(
        Response(requestOptions: options, data: body, statusCode: 200),
      ),
    ),
  );

const _voice = BreathingVoice(
  languageTag: 'bn-BD',
  inhale: 'IN',
  hold: 'HOLD',
  exhale: 'OUT',
  done: 'DONE',
);

void main() {
  group('Breathing controller', () {
    late FakeCalmRepository repo;
    late FakeSpeechOutput speech;
    late ProviderContainer container;

    setUp(() {
      repo = FakeCalmRepository();
      speech = FakeSpeechOutput();
      container = ProviderContainer(
        overrides: [
          calmRepositoryProvider.overrideWithValue(repo),
          speechOutputProvider.overrideWithValue(speech),
        ],
      );
      container.listen(breathingControllerProvider, (_, _) {});
    });

    tearDown(() => container.dispose());

    BreathingState state() => container.read(breathingControllerProvider);

    testWidgets(
      'moves 4-4-6 through five rounds, speaks each step and records the session',
      (tester) async {
        {
          container.read(breathingControllerProvider.notifier).start(_voice);
          expect(state().phase, BreathPhase.inhale);
          expect(state().secondsLeft, 4);

          await tester.pump(const Duration(seconds: 4));
          expect(state().phase, BreathPhase.hold);
          await tester.pump(const Duration(seconds: 4));
          expect(state().phase, BreathPhase.exhale);
          expect(state().secondsLeft, 6);
          await tester.pump(const Duration(seconds: 6));
          expect((state().phase, state().cycle), (BreathPhase.inhale, 2));

          await tester.pump(const Duration(seconds: 14 * 4));
          expect(state().finished, isTrue);
          expect(state().running, isFalse);
          await tester.pump();
          expect(repo.sessions.single, (
            cycles: 5,
            seconds: 70,
            completed: true,
          ));
          expect(speech.spoken.take(4), ['IN', 'HOLD', 'OUT', 'IN']);
          expect(speech.spoken.last, 'DONE');
        }
      },
    );

    testWidgets('stopping early records the finished rounds only', (
      tester,
    ) async {
      {
        final controller = container.read(breathingControllerProvider.notifier)
          ..start(_voice);
        await tester.pump(const Duration(seconds: 14 + 5));
        controller.stop();
        await tester.pump();
        expect(state().running, isFalse);
        expect(state().finished, isFalse);
        expect(repo.sessions.single, (
          cycles: 1,
          seconds: 19,
          completed: false,
        ));
      }
    });

    testWidgets('with spoken guidance off nothing is said', (tester) async {
      {
        container.read(breathingControllerProvider.notifier)
          ..setVoice(false)
          ..start(_voice);
        await tester.pump(const Duration(seconds: 10));
        expect(speech.spoken, isEmpty);
        container.read(breathingControllerProvider.notifier).stop();
      }
    });

    testWidgets('leaving the page mid-exercise still records it', (
      tester,
    ) async {
      {
        container.read(breathingControllerProvider.notifier).start(_voice);
        await tester.pump(const Duration(seconds: 30));
        container.dispose();
        await tester.pump();
        expect(repo.sessions.single.completed, isFalse);
        expect(repo.sessions.single.cycles, 2);
      }
    });
  });

  group('Orientation data', () {
    test(
      'server contacts map to kinds; a contact without a name is dropped',
      () {
        final o = OrientationDto.fromJson({
          'name': ' Rahim ',
          'family': [
            {'name': 'Nira', 'kind': 'family', 'phone': '0170'},
            {'name': 'Dr. Karim', 'kind': 'doctor', 'phone': ' '},
            {'name': '', 'kind': 'emergency', 'phone': '0199'},
          ],
        }).toDomain();
        expect(o.name, 'Rahim');
        expect(o.contacts, const [
          CalmContact(name: 'Nira', kind: ContactKind.family, phone: '0170'),
          CalmContact(name: 'Dr. Karim', kind: ContactKind.doctor),
        ]);
      },
    );

    test(
      'the saved-contacts format round-trips (shared with the home screen)',
      () {
        const contacts = [
          CalmContact(name: 'Nira', kind: ContactKind.family, phone: '0170'),
          CalmContact(
            name: 'Help line',
            kind: ContactKind.emergency,
            phone: '999',
          ),
        ];
        final cached = contactsToCache(contacts);
        expect(cached.first, {
          'name': 'Nira',
          'role': 'Caregiver',
          'phone': '0170',
        });
        expect(contactsFromCache(cached), contacts);
      },
    );

    test(
      'online: contacts come from the server and are saved for offline use',
      () async {
        final cache = _MemoryCache();
        final repo = CalmRepositoryImpl(
          _onlineDio({
            'name': 'Rahim',
            'family': [
              {'name': 'Nira', 'kind': 'family', 'phone': '0170'},
            ],
          }),
          cache,
        );
        final o = await repo.orientation();
        expect(o.fromCache, isFalse);
        expect(cache.saved, hasLength(1));
      },
    );

    test('offline: orientation still works from the saved contacts', () async {
      final cache = _MemoryCache()
        ..saved = [
          {'name': 'Nira', 'role': 'Caregiver', 'phone': '0170'},
        ];
      final o = await CalmRepositoryImpl(_offlineDio(), cache).orientation();
      expect(o.fromCache, isTrue);
      expect(o.contacts.single.name, 'Nira');
    });
  });

  test('time of day uses the same boundaries as the assistant', () {
    final l10n = AppLocalizationsEn();
    String at(int hour) => periodOfDay(l10n, DateTime(2026, 12, 13, hour));
    expect(
      [
        at(4),
        at(5),
        at(11),
        at(12),
        at(15),
        at(16),
        at(17),
        at(18),
        at(19),
        at(20),
      ],
      [
        'night',
        'morning',
        'morning',
        'midday',
        'midday',
        'afternoon',
        'afternoon',
        'evening',
        'evening',
        'night',
      ],
    );
  });
}
