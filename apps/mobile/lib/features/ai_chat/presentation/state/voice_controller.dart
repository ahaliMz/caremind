import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/navigation/app_paths.dart';
import '../../../../core/voice/speech_input.dart';
import '../../../../core/voice/speech_output.dart';
import '../../domain/chat_message.dart';
import 'chat_controller.dart';
import 'chat_state.dart';

part 'voice_controller.freezed.dart';

/// Something the person should be told once (shown as a snackbar).
enum VoiceNotice { micPermissionDenied, speechUnavailable }

@freezed
abstract class VoiceState with _$VoiceState {
  const factory VoiceState({
    @Default(false) bool listening,
    @Default(0) double soundLevel,

    /// Words heard so far while listening (shown in the composer).
    @Default('') String transcript,

    /// The message being read aloud, if any.
    String? speakingMessageId,

    /// Answers are read aloud as they arrive.
    @Default(true) bool readAloud,

    /// Conversation mode: after an answer is read aloud the mic opens again.
    @Default(false) bool handsFree,
    VoiceNotice? notice,
  }) = _VoiceState;
}

final voiceControllerProvider = NotifierProvider.autoDispose
    .family<VoiceController, VoiceState, ChatScope>(VoiceController.new);

/// Speaking to and listening for the assistant.
class VoiceController extends AutoDisposeFamilyNotifier<VoiceState, ChatScope> {
  late SpeechInput _input;
  late SpeechOutput _output;
  bool _disposed = false;
  bool _heardSomething = false;

  @override
  VoiceState build(ChatScope arg) {
    _input = ref.watch(speechInputProvider);
    _output = ref.watch(speechOutputProvider);
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _input.cancel();
      _output.stop();
    });
    // The elderly person hears answers by default; a caregiver mostly reads.
    return VoiceState(readAloud: arg.owner == ChatOwner.elderly);
  }

  void _emit(VoiceState next) {
    if (!_disposed) state = next;
  }

  static String _localeId(String languageCode) =>
      languageCode == 'bn' ? 'bn_BD' : 'en_US';

  static String _ttsTag(String languageCode) =>
      languageCode == 'bn' ? 'bn-BD' : 'en-US';

  /// Mic button: start listening, or stop and send what was heard.
  Future<void> toggleListening({required String languageCode}) async {
    if (state.listening) {
      await _input.stop();
      return;
    }
    await startListening(languageCode: languageCode);
  }

  Future<void> startListening({required String languageCode}) async {
    if (state.listening || ref.read(chatControllerProvider(arg)).isSending) {
      return;
    }
    await stopSpeaking();
    _heardSomething = false;
    _emit(
      state.copyWith(
        listening: true,
        transcript: '',
        soundLevel: 0,
        notice: null,
      ),
    );
    final result = await _input.start(
      localeId: _localeId(languageCode),
      onResult: (words, isFinal) {
        if (words.trim().isNotEmpty) _heardSomething = true;
        _emit(state.copyWith(transcript: words));
      },
      onLevel: (level) => _emit(state.copyWith(soundLevel: level)),
      onDone: () => _finishListening(languageCode),
    );
    if (result != SpeechStartResult.started) {
      _emit(
        state.copyWith(
          listening: false,
          handsFree: false,
          notice: result == SpeechStartResult.permissionDenied
              ? VoiceNotice.micPermissionDenied
              : VoiceNotice.speechUnavailable,
        ),
      );
    }
  }

  Future<void> _finishListening(String languageCode) async {
    if (!state.listening) return;
    final heard = state.transcript.trim();
    _emit(state.copyWith(listening: false, soundLevel: 0, transcript: ''));
    if (heard.isEmpty || !_heardSomething) {
      // Silence ends conversation mode, so the mic never stays open by itself.
      _emit(state.copyWith(handsFree: false));
      return;
    }
    await ref
        .read(chatControllerProvider(arg).notifier)
        .send(heard, languageCode: languageCode);
  }

  /// Called when the assistant has answered: read it aloud and, in conversation
  /// mode, listen again afterwards.
  Future<void> onAssistantReply(
    ChatMessage reply, {
    required String languageCode,
  }) async {
    if (!(state.readAloud || state.handsFree) || reply.text.isEmpty) return;
    await _speak(reply, languageCode);
    if (!_disposed && state.handsFree && state.speakingMessageId == null) {
      await startListening(languageCode: languageCode);
    }
  }

  /// The speaker icon on a message: read it, or stop if it is being read.
  Future<void> toggleSpeak(
    ChatMessage message, {
    required String languageCode,
  }) async {
    if (state.speakingMessageId == message.id) {
      await stopSpeaking();
      return;
    }
    await _input.cancel();
    _emit(state.copyWith(listening: false, transcript: ''));
    await _speak(message, languageCode);
  }

  Future<void> _speak(ChatMessage message, String languageCode) async {
    _emit(state.copyWith(speakingMessageId: message.id));
    await _output.speak(message.text, languageTag: _ttsTag(languageCode));
    if (state.speakingMessageId == message.id) {
      _emit(state.copyWith(speakingMessageId: null));
    }
  }

  Future<void> stopSpeaking() async {
    if (state.speakingMessageId == null) return;
    _emit(state.copyWith(speakingMessageId: null));
    await _output.stop();
  }

  Future<void> setReadAloud(bool on) async {
    _emit(state.copyWith(readAloud: on));
    if (!on) await stopSpeaking();
  }

  /// Conversation mode on: start listening at once. Off: stop everything.
  Future<void> setHandsFree(bool on, {required String languageCode}) async {
    _emit(state.copyWith(handsFree: on));
    if (on) {
      await startListening(languageCode: languageCode);
    } else {
      await _input.cancel();
      _emit(state.copyWith(listening: false, transcript: ''));
      await stopSpeaking();
    }
  }

  void clearNotice() => _emit(state.copyWith(notice: null));
}
