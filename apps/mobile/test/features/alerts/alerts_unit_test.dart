import 'package:caremind/core/error/failure.dart';
import 'package:caremind/core/navigation/deep_link_resolver.dart';
import 'package:caremind/features/alerts/data/alert_dto.dart';
import 'package:caremind/features/alerts/data/alerts_repository_impl.dart';
import 'package:caremind/features/alerts/data/device_sos_alarm.dart';
import 'package:caremind/features/alerts/domain/alert.dart';
import 'package:caremind/features/alerts/presentation/state/alerts_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/caregiver_fakes.dart';

void main() {
  group('alert DTO', () {
    test('reads each kind, and drops unknown kinds and missing ids', () {
      final sos = AlertDto.fromJson(const {
        'id': 41,
        'alert_type': 'SOS',
        'status': 'Active',
        'first_name': 'Rahim',
        'last_name': 'Uddin',
        'patient_phone': '018',
        'created_at': '2026-12-13T10:00:00.000Z',
      }).toDomain();
      expect(sos?.kind, AlertKind.sos);
      expect(sos?.active, isTrue);
      expect(sos?.patientName, 'Rahim Uddin');
      expect(sos?.createdAt, isNotNull);

      final missed = AlertDto.fromJson(const {
        'id': '77',
        'alert_type': 'MissedDose',
        'status': 'Acknowledged',
        'topic_name': 'Napa',
        'dosage': '500mg',
      }).toDomain();
      expect(missed?.id, 77);
      expect(missed?.active, isFalse);

      expect(
        AlertDto.fromJson(const {'id': 1, 'alert_type': 'Fall'}).toDomain(),
        isNull,
      );
      expect(AlertDto.fromJson(const {'alert_type': 'SOS'}).toDomain(), isNull);
    });
  });

  group('alerts controller', () {
    late FakeAlertsRepository repo;
    late FakeSosAlarm alarm;
    late ProviderContainer container;

    setUp(() {
      repo = FakeAlertsRepository([sosAlert, missedAlert, confusionAlert]);
      alarm = FakeSosAlarm();
      container = ProviderContainer(
        overrides: [
          alertsRepositoryProvider.overrideWithValue(repo),
          sosAlarmProvider.overrideWithValue(alarm),
        ],
      );
      addTearDown(container.dispose);
    });

    test('counts active alerts', () async {
      await container.read(alertsControllerProvider.future);
      expect(container.read(activeAlertCountProvider), 2);
    });

    test(
      'acknowledging is instant and silences an SOS on this phone',
      () async {
        await container.read(alertsControllerProvider.future);
        final failure = await container
            .read(alertsControllerProvider.notifier)
            .acknowledge(sosAlert);
        expect(failure, isNull);
        expect(repo.acknowledged, [(AlertKind.sos, 41)]);
        expect(alarm.isAcknowledged(41), isTrue);
        expect(container.read(activeAlertCountProvider), 1);
      },
    );

    test(
      'a refused acknowledgement rolls back and returns the failure',
      () async {
        await container.read(alertsControllerProvider.future);
        repo.acknowledgeFailure = const ServerFailure(500);
        final failure = await container
            .read(alertsControllerProvider.notifier)
            .acknowledge(missedAlert);
        expect(failure, isA<ServerFailure>());
        expect(container.read(activeAlertCountProvider), 2);
      },
    );

    test('a second tap while acknowledging is ignored', () async {
      await container.read(alertsControllerProvider.future);
      final controller = container.read(alertsControllerProvider.notifier);
      await Future.wait([
        controller.acknowledge(missedAlert),
        controller.acknowledge(missedAlert),
      ]);
      expect(repo.acknowledged, hasLength(1));
    });

    test('a failed refresh keeps the last list', () async {
      await container.read(alertsControllerProvider.future);
      repo.items = [];
      final throwing = _ThrowingAlerts();
      container.updateOverrides([
        alertsRepositoryProvider.overrideWithValue(throwing),
        sosAlarmProvider.overrideWithValue(alarm),
      ]);
      await container.read(alertsControllerProvider.notifier).refresh();
      expect(container.read(alertsControllerProvider).value, hasLength(3));
    });

    test('alertProvider finds one alert or null when it is gone', () async {
      await container.read(alertsControllerProvider.future);
      expect(
        container.read(alertProvider((AlertKind.missedDose, 77))).value,
        missedAlert,
      );
      expect(
        container.read(alertProvider((AlertKind.missedDose, 999))).value,
        isNull,
      );
    });
  });

  group('notification resolver', () {
    test('alert types open their exact dialog or sheet', () {
      expect(
        resolveNotificationLocation({
          'type': 'EMERGENCY_SOS_ALARM',
          'alert_id': '41',
        }),
        '/caregiver/home/alerts/sos/41',
      );
      expect(
        resolveNotificationLocation({
          'type': 'MISSED_DOSE_ALERT',
          'log_id': 77,
        }),
        '/caregiver/home/alerts/missed/77',
      );
      expect(
        resolveNotificationLocation({
          'type': 'CONFUSION_ALERT',
          'event_id': '9',
        }),
        '/caregiver/home/alerts/confusion/9',
      );
      expect(
        resolveNotificationLocation({
          'type': 'PASSWORD_RESET_OTP',
          'code': '123456',
          'elderly_name': 'Rahim',
        }),
        '/caregiver/home/alerts/reset-code?code=123456&name=Rahim',
      );
    });

    test('missing or bad ids fall back to the alert centre', () {
      for (final data in [
        {'type': 'EMERGENCY_SOS_ALARM'},
        {'type': 'MISSED_DOSE_ALERT', 'log_id': '-3'},
        {'type': 'CONFUSION_ALERT', 'event_id': 'abc'},
        {'type': 'PASSWORD_RESET_OTP', 'code': '12ab56'},
        {'type': 'CAREGIVER_ALERT'},
      ]) {
        expect(resolveNotificationLocation(data), '/caregiver/home/alerts');
      }
    });

    test('unknown types and raw paths go nowhere', () {
      expect(
        resolveNotificationLocation({'type': 'HACK', 'path': '/admin'}),
        isNull,
      );
      expect(resolveNotificationLocation(const {}), isNull);
    });

    test('a reset-code name is display text only', () {
      final location = resolveNotificationLocation({
        'type': 'PASSWORD_RESET_OTP',
        'code': '654321',
        'elderly_name': 'R\u0000ahim${'x' * 80}',
      });
      final name = Uri.parse(location!).queryParameters['name']!;
      expect(name.contains('\u0000'), isFalse);
      expect(name.length, 40);
    });
  });
}

class _ThrowingAlerts extends FakeAlertsRepository {
  @override
  Future<List<CareAlert>> alerts() async => throw const OfflineFailure();
}
