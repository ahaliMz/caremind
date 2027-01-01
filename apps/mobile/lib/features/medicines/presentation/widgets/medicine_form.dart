import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_select_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../care_space/domain/care_space.dart';
import '../../domain/medicine.dart';
import '../state/medicine_editor.dart';
import '../../../../core/utils/clock_time_format.dart';

/// The medicine form: who it is for (caregiver, several people), name, dosage,
/// instructions and times. The inputs live here, so a failed save keeps them.
class MedicineForm extends StatefulWidget {
  const MedicineForm({
    super.key,
    required this.state,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    this.people = const [],
    this.multipleTimes = true,
  });

  final MedicineFormState state;
  final String submitLabel;
  final ValueChanged<MedicineDraft> onSubmit;

  /// The medicine being edited, or null for a new one.
  final MedicineDraft? initial;

  /// The care space's elderly people; with more than one, the caregiver must
  /// choose (nothing is preselected).
  final List<ElderlyMember> people;
  final bool multipleTimes;

  @override
  State<MedicineForm> createState() => _MedicineFormState();
}

class _MedicineFormState extends State<MedicineForm> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final TextEditingController _dosage;
  late final _instructions = TextEditingController(
    text: widget.initial?.instructions ?? '',
  );
  late List<ClockTime> _times = widget.initial?.times.isNotEmpty ?? false
      ? List.of(widget.initial!.times)
      : const [ClockTime(hour: 9, minute: 0)];
  late int? _personId =
      widget.initial?.elderlyId ??
      (widget.people.length == 1 ? widget.people.first.id : null);

  bool _dosageReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dosageReady) return;
    _dosageReady = true;
    _dosage = TextEditingController(
      text: widget.initial?.dosage ?? context.l10n.medicineDosageDefault,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    _instructions.dispose();
    super.dispose();
  }

  /// Opens the time picker route over this form; null keeps [current].
  Future<ClockTime?> _pickTime(ClockTime current) async {
    final picked = await context.push<TimeOfDay>(
      AppPaths.timePicker(
        GoRouterState.of(context).uri.path,
        hour: current.hour,
        minute: current.minute,
      ),
    );
    if (picked == null) return null;
    return ClockTime(hour: picked.hour, minute: picked.minute);
  }

  Future<void> _change(int index) async {
    final time = await _pickTime(_times[index]);
    if (time == null || !mounted) return;
    setState(() => _times = [..._times]..[index] = time);
  }

  Future<void> _add() async {
    final time = await _pickTime(const ClockTime(hour: 21, minute: 0));
    if (time == null || !mounted || _times.contains(time)) return;
    setState(() => _times = [..._times, time]);
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onSubmit(
      MedicineDraft(
        elderlyId: _personId,
        name: _name.text,
        dosage: _dosage.text,
        instructions: _instructions.text,
        times: _times,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final error = switch (widget.state) {
      MedicineFormState(problem: MedicineProblem.missingName) =>
        l10n.medicineErrorName,
      MedicineFormState(problem: MedicineProblem.missingPerson) =>
        l10n.medicineErrorPerson,
      MedicineFormState(:final failure?) => failureMessage(l10n, failure),
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.people.length > 1) ...[
          Text(l10n.medicineWhoFor, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final person in widget.people)
                AppSelectChip(
                  key: ValueKey(person.id),
                  label: person.fullName.isEmpty
                      ? l10n.alertsUnknownPerson
                      : person.fullName,
                  selected: person.id == _personId,
                  onSelected: () => setState(() => _personId = person.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppTextField(
          controller: _name,
          label: l10n.medicineNameLabel,
          hint: l10n.medicineNameHint,
          icon: Iconsax.health,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: _dosage,
          label: l10n.medicineDosageLabel,
          icon: Iconsax.note_text,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: _instructions,
          label: l10n.medicineInstructionsLabel,
          icon: Iconsax.info_circle,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.medicineTimesLabel, style: textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        for (final (index, time) in _times.indexed)
          _TimeRow(
            key: ValueKey(time),
            text: formatClockTime(context, time),
            onChange: () => _change(index),
            onRemove: widget.multipleTimes && _times.length > 1
                ? () => setState(() => _times = [..._times]..removeAt(index))
                : null,
          ),
        if (widget.multipleTimes)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppTextButton(
              label: l10n.medicineAddTime,
              icon: Iconsax.timer_start,
              onPressed: _add,
            ),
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

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    super.key,
    required this.text,
    required this.onChange,
    this.onRemove,
  });

  final String text;
  final VoidCallback onChange;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: l10n.medicineChangeTime(text),
              excludeSemantics: true,
              button: true,
              child: AppOutlinedButton(
                label: text,
                icon: Iconsax.clock,
                onPressed: onChange,
              ),
            ),
          ),
          if (onRemove case final remove?)
            IconButton(
              tooltip: l10n.medicineRemoveTime(text),
              icon: const Icon(Iconsax.close_circle),
              onPressed: remove,
            ),
        ],
      ),
    );
  }
}
