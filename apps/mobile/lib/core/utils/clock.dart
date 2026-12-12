import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone's offset from UTC in minutes (the server stores days in the
/// person's own time zone). Replaced in tests.
final tzOffsetProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().timeZoneOffset.inMinutes,
);

/// How often clocks on screen (day, date, time of day) refresh.
const Duration clockRefresh = Duration(seconds: 30);

/// The current time, refreshed every [clockRefresh]. Replaced in tests.
final nowProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(clockRefresh, (_) => DateTime.now());
});
