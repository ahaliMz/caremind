import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone's offset from UTC in minutes (the server stores days in the
/// person's own time zone). Replaced in tests.
final tzOffsetProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().timeZoneOffset.inMinutes,
);
