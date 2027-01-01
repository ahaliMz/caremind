import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/photo_picker.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';
import '../state/voice_controller.dart';

/// Typing and speaking area at the bottom of the chat.
class ChatComposer extends ConsumerStatefulWidget {
  const ChatComposer({
    super.key,
    required this.scope,
    this.keyboardOpen = false,
  });

  final ChatScope scope;

  /// Measured above the Scaffold, which hides the keyboard inset from its body.
  final bool keyboardOpen;

  @override
  ConsumerState<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends ConsumerState<ChatComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String? _attachedPhoto;
  Uint8List? _attachedBytes;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _language => Localizations.localeOf(context).languageCode;

  Future<void> _pickPhoto() async {
    final isBn = _language == 'bn';
    final source = await showModalBottomSheet<PhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(isBn ? 'ক্যামেরা থেকে ছবি তুলুন' : 'Take a photo'),
              onTap: () => Navigator.pop(sheetCtx, PhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                isBn ? 'গ্যালারি থেকে ছবি বাছাই করুন' : 'Choose from gallery',
              ),
              onTap: () => Navigator.pop(sheetCtx, PhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final encoded = await ref.read(photoPickerProvider).pick(source);
    if (encoded == null || encoded.trim().isEmpty || !mounted) return;
    Uint8List? decoded;
    try {
      decoded = base64Decode(encoded);
    } on FormatException {
      decoded = null;
    }
    setState(() {
      _attachedPhoto = encoded;
      _attachedBytes = decoded;
    });
  }

  Future<void> _send() async {
    final text = _text.text;
    final photo = _attachedPhoto;
    if (text.trim().isEmpty && (photo == null || photo.isEmpty)) return;
    final sent = await ref
        .read(chatControllerProvider(widget.scope).notifier)
        .send(text, languageCode: _language, imageBase64: photo);
    if (sent && mounted) {
      _text.clear();
      setState(() {
        _attachedPhoto = null;
        _attachedBytes = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = widget.scope;
    final voice = ref.watch(voiceControllerProvider(scope));
    final sending = ref.watch(
      chatControllerProvider(scope).select((s) => s.isSending),
    );
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keyboardOpen = widget.keyboardOpen;

    // Words heard so far appear in the field while listening; the field empties
    // again once what was heard has been sent.
    ref.listen<String>(
      voiceControllerProvider(scope).select((v) => v.transcript),
      (previous, next) {
        if (next.isEmpty && (previous ?? '').isEmpty) return;
        _text.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      },
    );

    return Material(
      color: scheme.surface,
      elevation: 0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // While typing, the keyboard needs the room: conversation mode is for talking.
              if (!keyboardOpen) ...[
                _HandsFreeSwitch(scope: scope),
                const SizedBox(height: AppSpacing.xs),
              ],
              if (_attachedPhoto != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: _attachedBytes != null
                            ? Image.memory(
                                _attachedBytes!,
                                width: AppSizes.minTouchTarget,
                                height: AppSizes.minTouchTarget,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: AppSizes.minTouchTarget,
                                height: AppSizes.minTouchTarget,
                                color: scheme.surfaceContainerHighest,
                                child: const Icon(Icons.image_outlined),
                              ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _language == 'bn'
                              ? 'ছবি যুক্ত করা হয়েছে (ক্যাপশন লিখে পাঠান)'
                              : 'Photo attached (add caption & send)',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      IconButton(
                        tooltip: _language == 'bn' ? 'ছবি সরান' : 'Remove photo',
                        onPressed: sending
                            ? null
                            : () => setState(() {
                                _attachedPhoto = null;
                                _attachedBytes = null;
                              }),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
              ],
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: voice.listening
                        ? scheme.error
                        : scheme.outlineVariant,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _MicButton(
                        scope: scope,
                        listening: voice.listening,
                        level: voice.soundLevel,
                        disabled: sending,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: TextField(
                          controller: _text,
                          focusNode: _focus,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: (_) => _send(),
                          style: theme.textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: voice.listening
                                ? l10n.chatComposerListening
                                : l10n.chatComposerHint,
                            hintMaxLines: 2,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.md,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: _language == 'bn'
                            ? 'ছবি যুক্ত করুন'
                            : 'Attach photo',
                        onPressed: sending ? null : _pickPhoto,
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(
                            AppSizes.minTouchTarget,
                          ),
                          foregroundColor: scheme.onSurfaceVariant,
                        ),
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton.filled(
                        tooltip: l10n.chatSend,
                        onPressed: sending ? null : _send,
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(
                            AppSizes.minTouchTarget,
                          ),
                          backgroundColor: scheme.secondary,
                          foregroundColor: scheme.onSecondary,
                        ),
                        icon: sending
                            ? SizedBox.square(
                                dimension: AppSizes.iconSm,
                                child: CircularProgressIndicator.adaptive(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(
                                    scheme.onSecondary,
                                  ),
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mic: starts listening, or stops and sends. While listening, a ring around it
/// follows the loudness of the voice, so the person sees they are heard.
class _MicButton extends ConsumerWidget {
  const _MicButton({
    required this.scope,
    required this.listening,
    required this.level,
    required this.disabled,
  });

  final ChatScope scope;
  final bool listening;
  final double level;
  final bool disabled;

  /// speech_to_text reports roughly -2..10 dB on Android.
  static const double _maxLevel = 10;
  static const double _ringGrowth = 0.35;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final loudness = (level / _maxLevel).clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Stack(
      alignment: Alignment.center,
      children: [
        if (listening)
          AnimatedScale(
            scale: 1 + _ringGrowth * loudness,
            duration: reduceMotion ? Duration.zero : AppMotion.pressedRelease,
            child: Container(
              width: AppSizes.minTouchTarget,
              height: AppSizes.minTouchTarget,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.error.withValues(alpha: 0.2),
              ),
            ),
          ),
        IconButton.filled(
          tooltip: listening ? l10n.chatMicStop : l10n.chatMicStart,
          onPressed: disabled && !listening
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  ref
                      .read(voiceControllerProvider(scope).notifier)
                      .toggleListening(
                        languageCode: Localizations.localeOf(
                          context,
                        ).languageCode,
                      );
                },
          style: IconButton.styleFrom(
            minimumSize: const Size.square(AppSizes.minTouchTarget),
            backgroundColor: listening ? scheme.error : scheme.primary,
            foregroundColor: listening ? scheme.onError : scheme.onPrimary,
          ),
          icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
        ),
      ],
    );
  }
}

/// Conversation mode: talk without touching the phone after each answer.
class _HandsFreeSwitch extends ConsumerWidget {
  const _HandsFreeSwitch({required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(
      voiceControllerProvider(scope).select((v) => v.handsFree),
    );
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return MergeSemantics(
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        minTileHeight: AppSizes.minTouchTarget,
        leading: Icon(
          Icons.record_voice_over_outlined,
          color: theme.colorScheme.primary,
        ),
        title: Text(l10n.chatHandsFree, style: theme.textTheme.titleSmall),
        subtitle: on
            ? Text(l10n.chatHandsFreeHint, style: theme.textTheme.bodySmall)
            : null,
        trailing: Switch.adaptive(
          value: on,
          onChanged: (value) {
            HapticFeedback.selectionClick();
            ref
                .read(voiceControllerProvider(scope).notifier)
                .setHandsFree(
                  value,
                  languageCode: Localizations.localeOf(context).languageCode,
                );
          },
        ),
        onTap: () => ref
            .read(voiceControllerProvider(scope).notifier)
            .setHandsFree(
              !on,
              languageCode: Localizations.localeOf(context).languageCode,
            ),
      ),
    );
  }
}
