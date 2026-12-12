import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../logger/app_logger.dart';

/// Outcome of asking to start listening.
enum SpeechStartResult { started, permissionDenied, unavailable }

/// Speech-to-text. The microphone permission is asked only when listening is
/// first started (a tap on the mic), never when a screen opens.
abstract interface class SpeechInput {
  Future<SpeechStartResult> start({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onLevel,
    required void Function() onDone,
  });

  /// Stops listening and keeps what was heard.
  Future<void> stop();

  /// Stops listening and drops what was heard.
  Future<void> cancel();
}

final speechInputProvider = Provider<SpeechInput>((ref) => DeviceSpeechInput());

class DeviceSpeechInput implements SpeechInput {
  // The plugin is a process-wide singleton; its listeners are reassigned on every
  // start so the newest caller receives the callbacks.
  final SpeechToText _speech = SpeechToText();
  void Function()? _onDone;

  static const _listenFor = Duration(seconds: 45);
  static const _pauseFor = Duration(seconds: 4);

  @override
  Future<SpeechStartResult> start({
    required String localeId,
    required void Function(String words, bool isFinal) onResult,
    required void Function(double level) onLevel,
    required void Function() onDone,
  }) async {
    _onDone = onDone;
    try {
      final ready = await _speech.initialize(
        onStatus: _status,
        onError: _error,
      );
      if (!ready) {
        return await _speech.hasPermission
            ? SpeechStartResult.unavailable
            : SpeechStartResult.permissionDenied;
      }
      _speech
        ..statusListener = _status
        ..errorListener = _error;
      await _speech.listen(
        onResult: (result) =>
            onResult(result.recognizedWords, result.finalResult),
        onSoundLevelChange: onLevel,
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          listenFor: _listenFor,
          pauseFor: _pauseFor,
        ),
      );
      return SpeechStartResult.started;
    } catch (error, stack) {
      AppLogger.error('Speech input failed to start', error, stack);
      return SpeechStartResult.unavailable;
    }
  }

  void _status(String status) {
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      final done = _onDone;
      _onDone = null;
      done?.call();
    }
  }

  void _error(SpeechRecognitionError error) {
    AppLogger.warn('Speech recognition error', error.errorMsg);
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() async {
    _onDone = null;
    await _speech.cancel();
  }
}
