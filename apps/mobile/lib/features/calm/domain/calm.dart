import 'package:freezed_annotation/freezed_annotation.dart';

part 'calm.freezed.dart';

enum ContactKind { family, emergency, doctor }

/// Someone the person can call from the calm space.
@freezed
abstract class CalmContact with _$CalmContact {
  const factory CalmContact({
    required String name,
    required ContactKind kind,
    String? phone,
  }) = _CalmContact;
}

/// Who the person is and who is close to them (reality orientation).
@freezed
abstract class CalmOrientation with _$CalmOrientation {
  const factory CalmOrientation({
    @Default('') String name,
    @Default(<CalmContact>[]) List<CalmContact> contacts,

    /// Built from what the phone saved earlier, because the server was unreachable.
    @Default(false) bool fromCache,
  }) = _CalmOrientation;
}

enum BreathPhase { inhale, hold, exhale }

/// The breathing exercise: seconds per phase and number of cycles. A content
/// constant (the exercise itself), not UI motion.
class BreathingPattern {
  const BreathingPattern({
    required this.inhale,
    required this.hold,
    required this.exhale,
    required this.cycles,
  });

  /// 4-4-6, five times: about a minute; the longer out-breath slows the body down.
  static const calm = BreathingPattern(
    inhale: 4,
    hold: 4,
    exhale: 6,
    cycles: 5,
  );

  final int inhale;
  final int hold;
  final int exhale;
  final int cycles;

  int secondsOf(BreathPhase phase) => switch (phase) {
    BreathPhase.inhale => inhale,
    BreathPhase.hold => hold,
    BreathPhase.exhale => exhale,
  };

  int get secondsPerCycle => inhale + hold + exhale;
}
