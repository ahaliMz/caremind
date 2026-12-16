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
import '../features/auth/domain/app_user.dart';
import '../features/memories/data/memories_repository_impl.dart';

/// Sends what was saved offline (doses taken, memories, medicines, reminders) and refreshes
/// what is on screen. Lives in the app layer because it ties several features
/// together.
final offlineSyncProvider = Provider<OfflineSync>(OfflineSync.new);

class OfflineSync {
  OfflineSync(this._ref);

  final Ref _ref;

  /// Where a queued change goes, and what is sent.
  static (String, Map<String, dynamic>) request(
    QueueKey queue,
    Map<String, dynamic> change,
  ) => switch (queue) {
    QueueKey.dose => (
      '/medicines/logs/${change['log_id']}/confirm',
      {'status': change['status']},
    ),
    QueueKey.memory => ('/memories', change),
    QueueKey.medicine => ('/medicines', change),
    QueueKey.reminder => ('/care-spaces/current/reminders', change),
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

  /// While the app stays open: tries again only when something is waiting, so a
  /// dose taken offline reaches the family soon after the internet is back.
  Future<void> retryWaiting() async {
    if (_ref.read(currentUserIdProvider) == null) return;
    if (await _ref.read(offlineStoreProvider).hasQueued) await run();
  }

  Future<int> _deliver() async {
    final dio = _ref.read(dioProvider);
    final delivered = await _ref.read(offlineStoreProvider).flush((
      queue,
      change,
    ) async {
      try {
        final (path, data) = request(queue, change);
        await dio.post<Object?>(path, data: data);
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
    await _keepMemoriesForOffline();
    return delivered;
  }

  /// The elderly person's memories are kept on the phone even when the memory
  /// screen was never opened, so "where are my glasses?" works without internet.
  Future<void> _keepMemoriesForOffline() async {
    if (_ref.read(currentUserProvider)?.role != UserRole.elderly) return;
    try {
      await _ref.read(memoriesRepositoryProvider).page();
    } on Failure catch (failure) {
      AppLogger.info('Memories not refreshed: ${failure.runtimeType}');
    }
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

/// Runs [OfflineSync] after sign-in, whenever the app comes back to the
/// foreground, and every [retryEvery] while something waits to be sent.
class OfflineSyncOnResume extends ConsumerStatefulWidget {
  const OfflineSyncOnResume({super.key, required this.child});

  final Widget child;

  static const retryEvery = Duration(seconds: 45);

  @override
  ConsumerState<OfflineSyncOnResume> createState() =>
      _OfflineSyncOnResumeState();
}

class _OfflineSyncOnResumeState extends ConsumerState<OfflineSyncOnResume>
    with WidgetsBindingObserver {
  late final Timer _retry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _retry = Timer.periodic(OfflineSyncOnResume.retryEvery, (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(ref.read(offlineSyncProvider).retryWaiting());
      }
    });
    ref.listenManual<int?>(currentUserIdProvider, (previous, next) {
      if (next != null && next != previous) {
        unawaited(ref.read(offlineSyncProvider).run());
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _retry.cancel();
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
