import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../logger/app_logger.dart';

/// Text-to-speech.
abstract interface class SpeechOutput {
  /// Speaks [text] and completes when it has finished or was stopped.
  Future<void> speak(String text, {required String languageTag});

  Future<void> stop();
}

final speechOutputProvider = Provider<SpeechOutput>((ref) {
  final output = DeviceSpeechOutput();
  ref.onDispose(output.stop);
  return output;
});

class DeviceSpeechOutput implements SpeechOutput {
  final FlutterTts _tts = FlutterTts();
  Completer<void>? _current;
  bool _configured = false;

  /// A little slower than the default: easier to follow for older listeners.
  static const double _speechRate = 0.46;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(_speechRate);
    _tts
      ..setCompletionHandler(_finish)
      ..setCancelHandler(_finish)
      ..setErrorHandler((message) {
        AppLogger.warn('Text to speech error', message);
        _finish();
      });
  }

  void _finish() {
    final current = _current;
    _current = null;
    if (current != null && !current.isCompleted) current.complete();
  }

  @override
  Future<void> speak(String text, {required String languageTag}) async {
    try {
      await _configure();
      await stop();
      await _tts.setLanguage(languageTag);
      await _tts.setPitch(1.0);
      await _tts.setSpeechRate(_speechRate);
      final done = Completer<void>();
      _current = done;
      await _tts.speak(text);
      return done.future;
    } catch (error, stack) {
      AppLogger.error('Text to speech failed', error, stack);
      _finish();
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (error) {
      AppLogger.warn('Stopping text to speech failed', error);
    }
    _finish();
  }
}
