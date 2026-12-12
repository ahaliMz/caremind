import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../core/voice/speech_output.dart';
import '../../data/calm_repository_impl.dart';
import '../../domain/calm.dart';
import '../../domain/calm_repository.dart';

part 'breathing_controller.freezed.dart';

@freezed
abstract class BreathingState with _$BreathingState {
  const factory BreathingState({
    @Default(false) bool running,
    BreathPhase? phase,

    /// 1-based round while running.
    @Default(0) int cycle,
    @Default(0) int secondsLeft,
    @Default(false) bool finished,

    /// Speak each step aloud.
    @Default(true) bool voice,
  }) = _BreathingState;
}

/// The words spoken at each step, in the person's language.
class BreathingVoice {
  const BreathingVoice({
    required this.languageTag,
    required this.inhale,
    required this.hold,
    required this.exhale,
    required this.done,
  });

  final String languageTag;
  final String inhale;
  final String hold;
  final String exhale;
  final String done;

  String of(BreathPhase phase) => switch (phase) {
    BreathPhase.inhale => inhale,
    BreathPhase.hold => hold,
    BreathPhase.exhale => exhale,
  };
}

final breathingControllerProvider =
    NotifierProvider.autoDispose<BreathingController, BreathingState>(
      BreathingController.new,
    );

/// The guided breathing exercise: a one-second clock moves through the phases.
class BreathingController extends AutoDisposeNotifier<BreathingState> {
  static const pattern = BreathingPattern.calm;
  static const _tick = Duration(seconds: 1);

  late CalmRepository _repository;
  late SpeechOutput _speech;
  Timer? _timer;
  BreathingVoice? _voice;
  int _elapsed = 0;
  int _cycle = 0;
  bool _running = false;
  bool _disposed = false;

  @override
  BreathingState build() {
    _repository = ref.watch(calmRepositoryProvider);
    _speech = ref.watch(speechOutputProvider);
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
      // Leaving the page in the middle still counts as a (shorter) session.
      if (_running) _log(completed: false);
      _speech.stop();
    });
    return const BreathingState();
  }

  void _emit(BreathingState next) {
    if (!_disposed) state = next;
  }

  void start(BreathingVoice voice) {
    _timer?.cancel();
    _voice = voice;
    _elapsed = 0;
    _cycle = 1;
    _running = true;
    _emit(
      BreathingState(
        running: true,
        phase: BreathPhase.inhale,
        cycle: 1,
        secondsLeft: pattern.inhale,
        voice: state.voice,
      ),
    );
    _say(BreathPhase.inhale);
    _timer = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    _elapsed++;
    final left = state.secondsLeft - 1;
    if (left > 0) {
      _emit(state.copyWith(secondsLeft: left));
      return;
    }
    switch (state.phase) {
      case BreathPhase.inhale:
        _enter(BreathPhase.hold, state.cycle);
      case BreathPhase.hold:
        _enter(BreathPhase.exhale, state.cycle);
      case BreathPhase.exhale when state.cycle < pattern.cycles:
        _enter(BreathPhase.inhale, state.cycle + 1);
      case BreathPhase.exhale:
      case null:
        _finish();
    }
  }

  void _enter(BreathPhase phase, int cycle) {
    _cycle = cycle;
    _emit(
      state.copyWith(
        phase: phase,
        cycle: cycle,
        secondsLeft: pattern.secondsOf(phase),
      ),
    );
    _say(phase);
  }

  void _finish() {
    _timer?.cancel();
    _running = false;
    _emit(
      state.copyWith(
        running: false,
        finished: true,
        phase: null,
        secondsLeft: 0,
      ),
    );
    final voice = _voice;
    if (state.voice && voice != null) {
      unawaited(_speech.speak(voice.done, languageTag: voice.languageTag));
    }
    _log(completed: true);
  }

  /// Stops early; what was done is still recorded.
  void stop() {
    if (!_running) return;
    _timer?.cancel();
    _log(completed: false);
    _running = false;
    unawaited(_speech.stop());
    _emit(BreathingState(voice: state.voice));
  }

  void setVoice(bool on) {
    _emit(state.copyWith(voice: on));
    if (!on) unawaited(_speech.stop());
  }

  void _say(BreathPhase phase) {
    final voice = _voice;
    if (!state.voice || voice == null) return;
    unawaited(_speech.speak(voice.of(phase), languageTag: voice.languageTag));
  }

  void _log({required bool completed}) {
    final rounds = completed
        ? pattern.cycles
        : (_cycle - 1).clamp(0, pattern.cycles);
    final seconds = _elapsed;
    // Best effort: a lost record must never interrupt the person.
    unawaited(
      _repository
          .logBreathing(cycles: rounds, seconds: seconds, completed: completed)
          .catchError((Object error) {
            AppLogger.warn(
              'Could not record the breathing session',
              error is Failure ? error.runtimeType : error,
            );
          }),
    );
  }
}
