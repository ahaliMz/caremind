import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../data/device_sos_alarm.dart';
import '../../domain/alert.dart';
import '../state/alerts_controller.dart';

/// Keeps the caregiver's alerts fresh while the caregiver app is open (every
/// few seconds and on resume) and rings for a new SOS: the siren starts and the
/// SOS dialog opens over the alert centre. An emergency is the one case where
/// the app navigates without a tap, as an incoming call would.
class SosWatcher extends ConsumerStatefulWidget {
  const SosWatcher({super.key, required this.child});

  final Widget child;

  static const pollInterval = Duration(seconds: 5);

  @override
  ConsumerState<SosWatcher> createState() => _SosWatcherState();
}

class _SosWatcherState extends ConsumerState<SosWatcher>
    with WidgetsBindingObserver {
  Timer? _poll;
  int? _shownFor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll = Timer.periodic(SosWatcher.pollInterval, (_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    unawaited(ref.read(alertsControllerProvider.notifier).refresh());
  }

  void _onAlerts(List<CareAlert> alerts) {
    final alarm = ref.read(sosAlarmProvider);
    final sos = alerts
        .where(
          (a) =>
              a.kind == AlertKind.sos &&
              a.active &&
              !alarm.isAcknowledged(a.id),
        )
        .firstOrNull;
    if (sos == null || sos.id == _shownFor) return;
    _shownFor = sos.id;
    final l10n = context.l10n;
    final name = sos.patientName.isEmpty
        ? l10n.alertsUnknownPerson
        : sos.patientName;
    unawaited(
      alarm.start(
        sos,
        title: l10n.sosNotificationTitle,
        body: l10n.sosNotificationBody(name),
      ),
    );
    GoRouter.of(context).go(AppPaths.caregiverSos(sos.id));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<CareAlert>>>(alertsControllerProvider, (
      _,
      next,
    ) {
      if (next.valueOrNull case final alerts?) _onAlerts(alerts);
    });
    return widget.child;
  }
}
