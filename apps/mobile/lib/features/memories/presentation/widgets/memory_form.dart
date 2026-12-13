import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/photo_picker.dart';
import '../../../../core/voice/speech_input.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_memory_image.dart';
import '../../../../core/widgets/app_select_chip.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../care_space/domain/care_space.dart';
import '../../domain/memory.dart';
import '../state/memories_providers.dart';
import 'memory_texts.dart';

/// The memory form: who it is for (caregiver), category, words (typed or
/// spoken), a photo, and example sentences (elderly). Inputs live here, so a
/// failed save keeps them.
class MemoryForm extends ConsumerStatefulWidget {
  const MemoryForm({
    super.key,
    required this.state,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    this.people,
    this.withCategory = true,
    this.withPhoto = true,
    this.examples = const [],
    this.hint,
  });

  final MemoryFormState state;
  final String submitLabel;

  /// The draft, and whether a person was chosen (false only while a caregiver
  /// of several people has not chosen).
  final void Function(MemoryDraft draft, bool personChosen) onSubmit;
  final MemoryDraft? initial;

  /// The caregiver's elderly people (with "everyone"); null otherwise.
  final List<ElderlyMember>? people;
  final bool withCategory;
  final bool withPhoto;
  final List<String> examples;
  final String? hint;

  @override
  ConsumerState<MemoryForm> createState() => _MemoryFormState();
}

/// Who a caregiver's memory is for: one person, or the whole family (null).
typedef _Target = ({int? elderlyId});

class _MemoryFormState extends ConsumerState<MemoryForm> {
  late final _text = TextEditingController(text: widget.initial?.text ?? '');
  late MemoryCategory? _category = widget.initial?.category;
  late String? _photo = widget.initial?.photo;
  late _Target? _target = _initialTarget();
  bool _listening = false;

  /// Kept from initState: `ref` cannot be used in dispose.
  late final SpeechInput _speech;

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechInputProvider);
  }

  _Target? _initialTarget() {
    final people = widget.people ?? const [];
    // One person: nothing to choose. Several: nothing preselected.
    return people.length == 1 ? (elderlyId: people.first.id) : null;
  }

  @override
  void dispose() {
    if (_listening) _speech.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    final speech = _speech;
    if (_listening) {
      await speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final bangla = ref.read(localeStateProvider).isBengali;
    final result = await speech.start(
      localeId: bangla ? 'bn_BD' : 'en_US',
      onResult: (words, _) {
        if (mounted) setState(() => _text.text = words);
      },
      onLevel: (_) {},
      onDone: () {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!mounted) return;
    if (result == SpeechStartResult.started) {
      setState(() => _listening = true);
    } else {
      showAppSnackBar(context, context.l10n.memoryVoiceUnavailable);
    }
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final photo = await ref.read(photoPickerProvider).pick(source);
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final target = _target;
    widget.onSubmit(
      MemoryDraft(
        elderlyId: target?.elderlyId,
        text: _text.text,
        category: _category,
        photo: _photo,
      ),
      widget.people == null || widget.people!.isEmpty || target != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final people = widget.people;
    final error = switch (widget.state) {
      MemoryFormState(problem: MemoryProblem.empty) => l10n.memoryErrorEmpty,
      MemoryFormState(problem: MemoryProblem.missingPerson) =>
        l10n.memoryErrorPerson,
      MemoryFormState(problem: MemoryProblem.offlinePhoto) =>
        l10n.memoryErrorOfflinePhoto,
      MemoryFormState(:final failure?) => failureMessage(l10n, failure),
      _ => null,
    };
    final photo = _photo;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (people != null && people.isNotEmpty) ...[
          Text(l10n.memoryWhoFor, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final person in people)
                AppSelectChip(
                  key: ValueKey(person.id),
                  label: person.fullName.isEmpty
                      ? l10n.alertsUnknownPerson
                      : person.fullName,
                  selected: _target?.elderlyId == person.id,
                  onSelected: () =>
                      setState(() => _target = (elderlyId: person.id)),
                ),
              AppSelectChip(
                label: l10n.memoryEveryone,
                selected: _target != null && _target!.elderlyId == null,
                onSelected: () => setState(() => _target = (elderlyId: null)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (widget.withCategory) ...[
          Text(l10n.memoryCategoryLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSelectChip(
                label: l10n.memoryCategoryAuto,
                selected: _category == null,
                onSelected: () => setState(() => _category = null),
              ),
              for (final c in MemoryCategory.values)
                AppSelectChip(
                  label: memoryCategoryLabel(l10n, c),
                  selected: _category == c,
                  onSelected: () => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _MemoryTextField(
          controller: _text,
          hint: widget.hint ?? l10n.memoryTextHint,
          listening: _listening,
          onVoice: _toggleVoice,
        ),
        if (widget.examples.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.recordExamples, style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final example in widget.examples)
                AppSelectChip(
                  label: example,
                  selected: _text.text == example,
                  onSelected: () => setState(() => _text.text = example),
                ),
            ],
          ),
        ],
        if (widget.withPhoto) ...[
          const SizedBox(height: AppSpacing.md),
          if (photo != null) ...[
            AspectRatio(
              aspectRatio: AppSizes.chatPhotoAspectRatio,
              child: AppMemoryImage(base64Data: photo),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppTextButton(
                label: l10n.memoryRemovePhoto,
                icon: Icons.close_rounded,
                onPressed: () => setState(() => _photo = null),
              ),
            ),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppOutlinedButton(
                label: l10n.memoryCamera,
                icon: Icons.photo_camera_outlined,
                onPressed: () => _pickPhoto(PhotoSource.camera),
              ),
              AppOutlinedButton(
                label: l10n.recordFromGallery,
                icon: Icons.photo_library_outlined,
                onPressed: () => _pickPhoto(PhotoSource.gallery),
              ),
            ],
          ),
        ],
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          AppInlineMessage(message: error),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppFilledButton(
          label: widget.submitLabel,
          icon: Icons.check_rounded,
          isLoading: widget.state.submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _MemoryTextField extends StatelessWidget {
  const _MemoryTextField({
    required this.controller,
    required this.hint,
    required this.listening,
    required this.onVoice,
  });

  final TextEditingController controller;
  final String hint;
  final bool listening;
  final VoidCallback onVoice;

  static const _minLines = 3;
  static const _maxLines = 6;
  static const _hintLines = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppTextField(
      controller: controller,
      label: l10n.memoryTextLabel,
      hint: hint,
      hintMaxLines: _hintLines,
      minLines: _minLines,
      maxLines: _maxLines,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      suffix: IconButton(
        tooltip: listening ? l10n.memoryVoiceStop : l10n.memoryVoice,
        color: listening ? scheme.error : scheme.primary,
        icon: Icon(
          listening ? Icons.stop_circle_outlined : Icons.mic_none_rounded,
        ),
        onPressed: onVoice,
      ),
    );
  }
}
