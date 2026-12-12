import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/state/session_controller.dart';
import '../../data/dashboard_repository_impl.dart';
import '../../domain/dashboard_snapshot.dart';

/// Today at a glance for one elderly person (null: the care space default).
/// Kept while the app runs, so returning to the home tab never refetches.
final dashboardProvider = FutureProvider.family<DashboardSnapshot, int?>((
  ref,
  elderlyId,
) {
  ref.watch(currentUserIdProvider);
  return ref.watch(dashboardRepositoryProvider).snapshot(elderlyId: elderlyId);
});
