import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/error/failure.dart';
import '../core/logger/app_logger.dart';
import '../core/network/dio_client.dart';
import '../core/storage/offline_store.dart';
import '../features/auth/presentation/state/session_controller.dart';
import '../features/medicines/presentation/state/medicines_providers.dart';
import '../features/memories/presentation/state/memories_providers.dart';
import '../features/reminders/presentation/state/reminders_providers.dart';

/// Sends what was saved offline (memories, medicines, reminders) and refreshes
/// what is on screen. Lives in the app layer because it ties several features
/// together.
final offlineSyncProvider = Provider<OfflineSync>(OfflineSync.new);

class OfflineSync {
  OfflineSync(this._ref);

  final Ref _ref;

  static String _path(QueueKey queue) => switch (queue) {
    QueueKey.memory => '/memories',
    QueueKey.medicine => '/medicines',
    QueueKey.reminder => '/care-spaces/current/reminders',
  };

  /// What a failed send means for the queued change (also used by tests).
  static SendOutcome outcomeOf(Failure failure) => switch (failure) {
    // Refused for good: dropped, so it cannot block the queue forever.
    RequestFailure() ||
    ForbiddenFailure() ||
    NotFoundFailure() ||
    BadResponseFailure() => SendOutcome.rejected,
    _ => SendOutcome.retryLater,
  };

  /// Delivers the queues, then reloads the lists that are open. Returns how
  /// many changes were delivered.
  Future<int> run() async {
    if (_ref.read(currentUserIdProvider) == null) return 0;
    try {
      return await _deliver();
    } on Exception catch (error, stack) {
      AppLogger.error('Offline sync failed', error, stack);
      return 0;
    }
  }

  Future<int> _deliver() async {
    final dio = _ref.read(dioProvider);
    final delivered = await _ref.read(offlineStoreProvider).flush((
      queue,
      change,
    ) async {
      try {
        await dio.post<Object?>(_path(queue), data: change);
        return SendOutcome.delivered;
      } on DioException catch (error) {
        final failure = Failure.from(error);
        AppLogger.info(
          'Offline ${queue.name} not sent: ${failure.runtimeType}',
        );
        return outcomeOf(failure);
      }
    });
    if (delivered > 0 && _ref.exists(memoriesProvider)) {
      _ref.invalidate(memoriesProvider);
    }
    await refreshOpenLists();
    return delivered;
  }

  /// Back in the app: today's doses and reminders may have changed elsewhere
  /// (a caregiver's phone, the server's missed-dose check).
  Future<void> refreshOpenLists() async {
    await Future.wait([
      if (_ref.exists(todayDosesProvider))
        _ref.read(todayDosesProvider.notifier).refresh(),
      if (_ref.exists(remindersProvider))
        _ref.read(remindersProvider.notifier).refresh(),
    ]);
  }
}

/// Runs [OfflineSync] after sign-in and whenever the app comes back to the
/// foreground.
class OfflineSyncOnResume extends ConsumerStatefulWidget {
  const OfflineSyncOnResume({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OfflineSyncOnResume> createState() =>
      _OfflineSyncOnResumeState();
}

class _OfflineSyncOnResumeState extends ConsumerState<OfflineSyncOnResume>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<int?>(currentUserIdProvider, (previous, next) {
      if (next != null && next != previous) {
        unawaited(ref.read(offlineSyncProvider).run());
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(offlineSyncProvider).run());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
