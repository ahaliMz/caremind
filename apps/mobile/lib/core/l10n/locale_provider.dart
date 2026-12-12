import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../locale_state.dart';

/// The app language for Riverpod widgets. Migration note: the state still
/// lives in the pre-migration [LocaleState] (shared with `provider` screens);
/// it becomes a Riverpod notifier once the last legacy screen is migrated.
final localeStateProvider = ChangeNotifierProvider<LocaleState>(
  (ref) => throw UnimplementedError('localeStateProvider is set in bootstrap'),
);
