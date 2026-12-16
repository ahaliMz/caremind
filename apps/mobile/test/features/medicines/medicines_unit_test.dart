import 'package:caremind/app/offline_sync.dart';
import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/deep_link_resolver.dart';
import 'package:caremind/core/storage/offline_store.dart';
import 'package:caremind/features/auth/domain/session_state.dart';
import 'package:caremind/features/auth/presentation/state/session_controller.dart';
import 'package:caremind/features/medicines/data/device_medicine_alarms.dart';
import 'package:caremind/features/medicines/data/medicine_dtos.dart';
import 'package:caremind/features/medicines/data/medicines_repository_impl.dart';
import 'package:caremind/features/medicines/domain/medicine.dart';
import 'package:caremind/features/medicines/presentation/state/medicine_editor.dart';
import 'package:caremind/features/medicines/presentation/state/medicines_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/medicine_fakes.dart';
import '../../helpers/stub_dio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('dose times', () {
    test('read 24-hour, seconds and AM/PM forms', () {
      expect(ClockTime.tryParse('8:30'), const ClockTime(hour: 8, minute: 30));
      expect(ClockTime.tryParse('21:05:00')?.wire, '21:05');
      expect(ClockTime.tryParse('12:15 am')?.wire, '00:15');
      expect(ClockTime.tryParse('7:00 PM')?.wire, '19:00');
      expect(ClockTime.tryParse('25:00'), isNull);
      expect(ClockTime.tryParse('--:--'), isNull);
    });
  });

  group('DTOs', () {
    test('a medicine keeps only valid schedules', () {
      final m = MedicineDto.fromJson(const {
        'id': 11,
        'name': 'Napa',
        'elderly_id': 5,
        'elderly_first_name': 'Rahim',
        'elderly_last_name': 'Uddin',
        'schedules': [
          {'id': 21, 'time_of_day': '09:00'},
          {'id': 0, 'time_of_day': '10:00'},
          {'id': 22, 'time_of_day': 'later'},
        ],
      }).toDomain();
      expect(m?.elderlyName, 'Rahim Uddin');
      expect(m?.schedules, hasLength(1));
    });

    test('an unknown dose status reads as pending', () {
      final d = TodayDoseDto.fromJson(const {
        'id': 101,
        'medicine_name': 'Napa',
        'time_of_day': '09:00',
        'status': 'Snoozed',
      }).toDomain();
      expect(d.status, DoseStatus.pending);
      expect(DoseStatus.fromWire('Taken Late'), DoseStatus.takenLate);
    });
  });

  group('repository, offline first', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test(
      'online: today is saved; offline: the saved copy comes back',
      () async {
        final store = OfflineStore();
        var online = true;
        final repo = MedicinesRepositoryImpl(
          stubDio(
            (r) => online
                ? (
                    200,
                    [
                      {'id': 101, 'medicine_name': 'Napa', 'status': 'Pending'},
                    ],
                  )
                : null,
          ),
          store,
          () => 360,
        );
        final fresh = await repo.today();
        expect(fresh.fromCache, isFalse);
        expect(fresh.value.single.name, 'Napa');

        online = false;
        final saved = await repo.today();
        expect(saved.fromCache, isTrue);
        expect(saved.value.single.logId, 101);
      },
    );

    test('offline with nothing saved is an offline failure', () async {
      final repo = MedicinesRepositoryImpl(
        stubDio((_) => null),
        OfflineStore(),
        () => 360,
      );
      await expectLater(repo.today(), throwsA(isA<OfflineFailure>()));
    });

    test(
      'an elderly person\'s medicine added offline is queued and listed',
      () async {
        final store = OfflineStore();
        final repo = MedicinesRepositoryImpl(
          stubDio((_) => null),
          store,
          () => 360,
        );
        final result = await repo.add(
          const MedicineDraft(
            name: 'Napa',
            times: [ClockTime(hour: 9, minute: 0)],
          ),
          queueOffline: true,
        );
        expect(result, isA<MedicineQueued>());
        expect(await store.queued(QueueKey.medicine), hasLength(1));
        final today = await repo.today();
        expect(today.value.single.status, DoseStatus.waitingToSync);
        expect(today.value.single.time?.wire, '09:00');
      },
    );

    test(
      'a dose taken offline is kept, shown as taken and sent later',
      () async {
        var online = true;
        final store = OfflineStore();
        final repo = MedicinesRepositoryImpl(
          stubDio(
            (_) => online
                ? (
                    200,
                    [
                      {'id': 101, 'medicine_name': 'Napa', 'status': 'Pending'},
                    ],
                  )
                : null,
          ),
          store,
          () => 360,
        );
        await repo.today();
        online = false;
        expect(
          await repo.confirm(101, DoseStatus.taken),
          DoseRecording.waitingToSync,
        );
        expect((await repo.today()).value.single.status, DoseStatus.taken);
        // Online again, before the sync: the server's "Pending" must not win.
        online = true;
        expect((await repo.today()).value.single.status, DoseStatus.taken);

        final sent = <(String, Map<String, dynamic>)>[];
        await store.flush((queue, change) async {
          sent.add(OfflineSync.request(queue, change));
          return SendOutcome.delivered;
        });
        expect(sent.single.$1, '/medicines/logs/101/confirm');
        expect(sent.single.$2, {'status': 'Taken'});
        expect(await store.hasQueued, isFalse);
      },
    );

    test('a caregiver\'s add is never queued offline', () async {
      final repo = MedicinesRepositoryImpl(
        stubDio((_) => null),
        OfflineStore(),
        () => 360,
      );
      await expectLater(
        repo.add(const MedicineDraft(name: 'Napa', times: [])),
        throwsA(isA<OfflineFailure>()),
      );
    });

    test('a saved medicine returns its schedules with their times', () async {
      final requests = <dynamic>[];
      final repo = MedicinesRepositoryImpl(
        stubDio(
          (r) => (
            200,
            {
              'success': true,
              'created_schedules': [
                {'schedule_id': 31, 'time_of_day': '09:00'},
                {'schedule_id': 32, 'time_of_day': '21:00'},
              ],
            },
          ),
          log: requests.cast(),
        ),
        OfflineStore(),
        () => 360,
      );
      final result = await repo.add(
        const MedicineDraft(
          elderlyId: 5,
          name: ' Napa ',
          times: [
            ClockTime(hour: 9, minute: 0),
            ClockTime(hour: 21, minute: 0),
          ],
        ),
      );
      expect((result as MedicineSaved).schedules.map((s) => s.id), [31, 32]);
    });
  });

  group('editor', () {
    late FakeMedicinesRepository repo;
    late FakeMedicineAlarms alarms;
    late ProviderContainer container;

    setUp(() {
      repo = FakeMedicinesRepository();
      alarms = FakeMedicineAlarms();
      container = ProviderContainer(
        overrides: [
          medicinesRepositoryProvider.overrideWithValue(repo),
          medicineAlarmsProvider.overrideWithValue(alarms),
        ],
      );
      addTearDown(container.dispose);
    });

    MedicineEditor editor(MedicineOwner owner) {
      container.listen(medicineEditorProvider(owner), (_, _) {});
      return container.read(medicineEditorProvider(owner).notifier);
    }

    const draft = MedicineDraft(
      name: 'Napa',
      times: [ClockTime(hour: 9, minute: 0)],
    );

    test('a name is required; with several people, so is the person', () async {
      final e = editor(MedicineOwner.caregiver);
      await e.add(draft.copyWith(name: '  '));
      expect(
        container.read(medicineEditorProvider(MedicineOwner.caregiver)).problem,
        MedicineProblem.missingName,
      );
      await e.add(draft, needsPerson: true);
      expect(
        container.read(medicineEditorProvider(MedicineOwner.caregiver)).problem,
        MedicineProblem.missingPerson,
      );
      expect(repo.calls, isEmpty);
    });

    test('the caregiver\'s add sets no alarm on the caregiver phone', () async {
      await editor(MedicineOwner.caregiver).add(draft.copyWith(elderlyId: 5));
      expect(repo.calls, ['add']);
      expect(alarms.calls, isEmpty);
    });

    test('the elderly person\'s add sets an alarm per schedule', () async {
      final result = await editor(MedicineOwner.elderly).add(draft);
      expect(result, isA<MedicineSaved>());
      expect(alarms.calls, ['schedule:31:09:00']);
    });

    test('queued offline: an offline alarm is set at once', () async {
      repo.addResult = const MedicineQueued();
      await editor(MedicineOwner.elderly).add(draft);
      expect(alarms.calls, ['offline:09:00']);
    });

    test('deleting cancels the phone\'s alarms', () async {
      final ok = await editor(
        MedicineOwner.elderly,
      ).delete(11, scheduleIds: [21]);
      expect(ok, isTrue);
      expect(alarms.calls, ['cancel:21']);
    });

    test('a failure keeps the form and reports it', () async {
      repo.failure = const ServerFailure(500);
      final ok = await editor(MedicineOwner.caregiver).update(11, draft);
      expect(ok, isFalse);
      expect(
        container.read(medicineEditorProvider(MedicineOwner.caregiver)).failure,
        isA<ServerFailure>(),
      );
    });
  });

  group('today\'s doses', () {
    late FakeMedicinesRepository repo;
    late FakeMedicineAlarms alarms;
    late ProviderContainer container;
    late _TestSession session;

    setUp(() {
      repo = FakeMedicinesRepository();
      alarms = FakeMedicineAlarms();
      session = _TestSession(const SignedIn(rahim));
      container = ProviderContainer(
        overrides: [
          medicinesRepositoryProvider.overrideWithValue(repo),
          medicineAlarmsProvider.overrideWithValue(alarms),
          sessionControllerProvider.overrideWith(() => session),
        ],
      );
      addTearDown(container.dispose);
    });

    test('after sign-out the list reloads but nothing rings again', () async {
      await container.read(todayDosesProvider.future);
      await pumpEventQueue();
      expect(alarms.calls, isNotEmpty);
      alarms.calls.clear();

      session.set(const SignedOut());
      await container.read(todayDosesProvider.future);
      await pumpEventQueue();
      expect(alarms.calls, isEmpty);
    });

    test('a caregiver\'s phone never rings for doses', () async {
      container.read(sessionControllerProvider);
      session.set(const SignedIn(nira));
      await container.read(todayDosesProvider.future);
      await pumpEventQueue();
      expect(alarms.calls, isEmpty);
    });

    test('loading rings pending doses and drops stale alarms', () async {
      final today = await container.read(todayDosesProvider.future);
      await pumpEventQueue();
      final pending = [
        for (final d in today.value)
          if (d.status == DoseStatus.pending && d.scheduleId != null) d,
      ];
      expect(
        alarms.calls.where((c) => c.startsWith('schedule:')),
        hasLength(pending.length),
      );
      expect(alarms.calls.last, startsWith('keep:'));
    });

    test(
      'recording updates the list; a failure is returned, not hidden',
      () async {
        await container.read(todayDosesProvider.future);
        final controller = container.read(todayDosesProvider.notifier);
        expect(
          await controller.record(pendingDose, DoseStatus.taken),
          DoseRecording.saved,
        );
        expect(
          container.read(todayDoseProvider(101)).value?.status,
          DoseStatus.taken,
        );

        repo.failure = const ServerFailure(500);
        final recording = await controller.record(
          missedDose,
          DoseStatus.takenLate,
        );
        expect(recording, isNull);
      },
    );

    test('a second tap while recording is ignored', () async {
      await container.read(todayDosesProvider.future);
      final controller = container.read(todayDosesProvider.notifier);
      await Future.wait([
        controller.record(pendingDose, DoseStatus.taken),
        controller.record(pendingDose, DoseStatus.taken),
      ]);
      expect(repo.calls.where((c) => c.startsWith('confirm')), hasLength(1));
    });
  });

  test('a medicine reminder opens its dose sheet, or the list', () {
    expect(
      resolveNotificationLocation({
        'type': 'MEDICINE_REMINDER_DUE',
        'log_id': '101',
      }),
      '/elderly/medicines/dose/101',
    );
    expect(
      resolveNotificationLocation({'type': 'MEDICINE_REMINDER_DUE'}),
      '/elderly/medicines',
    );
    // The phone's own daily alarm knows the schedule, not today's log.
    expect(
      resolveNotificationLocation({
        'type': 'MEDICINE_REMINDER_DUE',
        'schedule_id': 21,
      }),
      '/elderly/medicines/schedule/21',
    );
    expect(
      resolveNotificationLocation({
        'type': 'MEDICINE_REMINDER_DUE',
        'schedule_id': 'x',
      }),
      '/elderly/medicines',
    );
  });
}

/// A session that a test can sign in and out.
class _TestSession extends SessionController {
  _TestSession(this._initial);

  final SessionState _initial;

  @override
  SessionState build() => _initial;

  void set(SessionState next) => state = next;
}
