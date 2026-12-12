import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/calm_repository_impl.dart';
import '../../domain/calm.dart';

/// The person's name and the people they can call (saved contacts when offline).
final orientationProvider = FutureProvider.autoDispose<CalmOrientation>(
  (ref) => ref.watch(calmRepositoryProvider).orientation(),
);
