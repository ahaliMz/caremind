import 'calm.dart';

/// The calm space. Methods throw a `Failure` on error, except [orientation],
/// which falls back to what the phone saved when the server is unreachable.
abstract interface class CalmRepository {
  Future<CalmOrientation> orientation();

  /// Records a breathing session (for the family's engagement view).
  Future<void> logBreathing({
    required int cycles,
    required int seconds,
    required bool completed,
  });
}
