import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_time.dart';
import '../../../../core/utils/clock_time_format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_select_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../care_space/domain/care_space.dart';
import '../../domain/reminder.dart';
import '../state/reminders_providers.dart';
import 'reminder_texts.dart';

/// Who a caregiver's reminder is for: one person or everyone.
sealed class ReminderTarget {
  const ReminderTarget();
}

final class ForPerson extends ReminderTarget {
  const ForPerson(this.id);
  final int id;
}

final class ForEveryone extends ReminderTarget {
  const ForEveryone();
}

/// The reminder form: who (caregiver), title (with suggestions), time and
/// repeat. Inputs live here, so a failed save keeps them.
class ReminderForm extends StatefulWidget {
  const ReminderForm({
    super.key,
    required this.state,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    this.people,
    this.suggestions = false,
  });

  final ReminderFormState state;
  final String submitLabel;

  /// The draft, and whether a person was chosen (false only while a caregiver
  /// of several people has not chosen).
  final void Function(ReminderDraft draft, bool personChosen) onSubmit;
  final ReminderDraft? initial;

  /// The caregiver's elderly people; null for the elderly person's own form.
  final List<ElderlyMember>? people;
  final bool suggestions;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late ClockTime _time =
      widget.initial?.time ?? const ClockTime(hour: 9, minute: 30);
  late RepeatType _repeat = widget.initial?.repeat ?? RepeatType.daily;
  late ReminderTarget? _target = _initialTarget();

  ReminderTarget? _initialTarget() {
    final people = widget.people ?? const [];
    if (widget.initial case final draft?) {
      return switch (draft.elderlyId) {
        final id? => ForPerson(id),
        null => const ForEveryone(),
      };
    }
    // With one person there is nothing to choose; with several, nothing is
    // preselected.
    return people.length == 1 ? ForPerson(people.first.id) : null;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await context.push<TimeOfDay>(
      AppPaths.timePicker(
        GoRouterState.of(context).uri.path,
        hour: _time.hour,
        minute: _time.minute,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = ClockTime(hour: picked.hour, minute: picked.minute));
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final target = _target;
    widget.onSubmit(
      ReminderDraft(
        elderlyId: target is ForPerson ? target.id : null,
        title: _title.text,
        time: _time,
        repeat: _repeat,
      ),
      widget.people == null || target != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final people = widget.people;
    final error = switch (widget.state) {
      ReminderFormState(problem: ReminderProblem.missingTitle) =>
        l10n.reminderErrorTitle,
      ReminderFormState(problem: ReminderProblem.missingPerson) =>
        l10n.reminderErrorPerson,
      ReminderFormState(:final failure?) => failureMessage(l10n, failure),
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (people != null && people.isNotEmpty && widget.initial == null) ...[
          Text(l10n.reminderFor, style: textTheme.labelLarge),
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
                  selected: switch (_target) {
                    ForPerson(:final id) => id == person.id,
                    _ => false,
                  },
                  onSelected: () =>
                      setState(() => _target = ForPerson(person.id)),
                ),
              AppSelectChip(
                label: l10n.reminderEveryone,
                selected: _target is ForEveryone,
                onSelected: () => setState(() => _target = const ForEveryone()),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppTextField(
          controller: _title,
          label: l10n.reminderTitleLabel,
          hint: l10n.reminderTitleHint,
          icon: Iconsax.notification,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
        ),
        if (widget.suggestions) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.reminderSuggestions, style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final s in reminderSuggestions(l10n))
                AppSelectChip(
                  label: s,
                  selected: _title.text == s,
                  onSelected: () => setState(() => _title.text = s),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.reminderTimeLabel, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        AppOutlinedButton(
          label: formatClockTime(context, _time),
          icon: Iconsax.clock,
          onPressed: _pickTime,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.reminderRepeatLabel, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final repeat in RepeatType.values)
              AppSelectChip(
                label: repeatLabel(l10n, repeat),
                selected: _repeat == repeat,
                onSelected: () => setState(() => _repeat = repeat),
              ),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          AppInlineMessage(message: error),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppFilledButton(
          label: widget.submitLabel,
          icon: Iconsax.tick_circle,
          isLoading: widget.state.submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}
