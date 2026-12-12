import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/alerts_repository_impl.dart';
import '../../data/device_sos_alarm.dart';
import '../../domain/alert.dart';

/// Every alert of the care space. Shared by the alert centre, the dashboard
/// count and the SOS watcher; a failed refresh keeps the last list.
final alertsControllerProvider =
    AsyncNotifierProvider<AlertsController, List<CareAlert>>(
      AlertsController.new,
    );

/// Active alerts that still need the caregiver.
final activeAlertCountProvider = Provider<int>((ref) {
  final alerts = ref.watch(alertsControllerProvider).valueOrNull ?? const [];
  return alerts.where((a) => a.active).length;
});

/// One alert by kind and id, or null when it no longer exists.
final alertProvider = Provider.family<AsyncValue<CareAlert?>, (AlertKind, int)>(
  (ref, key) => ref
      .watch(alertsControllerProvider)
      .whenData(
        (alerts) =>
            alerts.where((a) => a.kind == key.$1 && a.id == key.$2).firstOrNull,
      ),
);

class AlertsController extends AsyncNotifier<List<CareAlert>> {
  final _acknowledging = <(AlertKind, int)>{};

  @override
  Future<List<CareAlert>> build() {
    ref.watch(currentUserIdProvider);
    return ref.read(alertsRepositoryProvider).alerts();
  }

  /// Reloads; on failure the last list stays (offline, server waking up).
  Future<void> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(alertsRepositoryProvider).alerts(),
    );
    if (next.hasValue || !state.hasValue) state = next;
  }

  bool isAcknowledging(CareAlert alert) =>
      _acknowledging.contains((alert.kind, alert.id));

  /// Marks [alert] handled at once and tells the server; rolls back and
  /// returns the failure when the server refuses. A second tap is ignored.
  Future<Failure?> acknowledge(CareAlert alert) async {
    final key = (alert.kind, alert.id);
    if (!_acknowledging.add(key)) return null;
    final alarm = ref.read(sosAlarmProvider);
    if (alert.kind == AlertKind.sos) {
      alarm.markAcknowledged(alert.id);
    } else {
      alarm.stop();
    }
    _replace(alert, active: false);
    try {
      await ref
          .read(alertsRepositoryProvider)
          .acknowledge(alert.kind, alert.id);
      return null;
    } on Failure catch (failure) {
      _replace(alert, active: true);
      return failure;
    } finally {
      _acknowledging.remove(key);
    }
  }

  void _replace(CareAlert alert, {required bool active}) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([
      for (final a in current)
        if (a.kind == alert.kind && a.id == alert.id)
          a.copyWith(active: active)
        else
          a,
    ]);
  }
}
