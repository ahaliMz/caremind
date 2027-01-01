import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_time_format.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../reminder_paths.dart';
import '../state/reminders_providers.dart';
import '../widgets/reminder_texts.dart';

/// "Delete this reminder?" (`.../reminders/:reminderId/delete`).
class DeleteReminderDialog extends ConsumerWidget {
  const DeleteReminderDialog({
    super.key,
    required this.owner,
    required this.reminderId,
  });

  final ReminderOwner owner;
  final int reminderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reminder = ref.watch(reminderProvider(reminderId)).valueOrNull;
    final state = ref.watch(reminderEditorProvider(owner));
    final failure = state.failure;
    return AppDialogContent(
      icon: Iconsax.trash,
      title: l10n.reminderDeleteTitle,
      body: Text(
        reminder == null
            ? l10n.reminderNotFound
            : failure != null
            ? failureMessage(l10n, failure)
            : l10n.reminderDeleteBody(reminder.title),
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: state.submitting
              ? null
              : () => popOrGo(context, owner.list),
        ),
        if (reminder != null)
          AppFilledButton(
            label: l10n.medicineDelete,
            destructive: true,
            isLoading: state.submitting,
            onPressed: () async {
              final deleted = await ref
                  .read(reminderEditorProvider(owner).notifier)
                  .delete(reminderId);
              if (!deleted || !context.mounted) return;
              showAppSnackBar(context, l10n.reminderDeleted);
              popOrGo(context, owner.list);
            },
          ),
      ],
    );
  }
}

/// A reminder that is due: where a health-reminder notification opens
/// (`/elderly/reminders/:reminderId`).
class ReminderDueDialog extends ConsumerWidget {
  const ReminderDueDialog({super.key, required this.reminderId});

  final int reminderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reminder = ref.watch(reminderProvider(reminderId));
    final value = reminder.valueOrNull;
    return AppDialogContent(
      icon: Iconsax.alarm,
      title: l10n.reminderDueTitle,
      body: AppStateSwitcher(
        state: ViewState.of(reminder),
        child: switch (reminder) {
          _ when value != null => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(value.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                [
                  if (value.time case final time?)
                    formatClockTime(context, time),
                  repeatLabel(l10n, value.repeat),
                ].join(' • '),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          AsyncValue(hasValue: true) ||
          AsyncValue(hasError: true) => Text(l10n.reminderNotFound),
          _ => const AppFormSkeleton(fields: 1, button: false),
        },
      ),
      actions: [
        AppFilledButton(
          label: l10n.reminderDueOk,
          onPressed: () => popOrGo(context, ReminderOwner.elderly.list),
        ),
      ],
    );
  }
}
