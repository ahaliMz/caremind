import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/state_switcher.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/widgets/app_sheet_content.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../care_space/presentation/state/care_space_providers.dart';
import '../../domain/reminder.dart';
import '../reminder_paths.dart';
import '../state/reminders_providers.dart';
import '../widgets/reminder_form.dart';

/// Add (`.../reminders/new`) or edit (`.../reminders/:reminderId/edit`) a
/// reminder, for either role.
class ReminderSheet extends ConsumerWidget {
  const ReminderSheet({super.key, required this.owner, this.reminderId});

  final ReminderOwner owner;

  /// Null to add a new reminder.
  final int? reminderId;

  void _done(BuildContext context, String message) {
    showAppSnackBar(context, message);
    popOrGo(context, owner.list);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final caregiver = owner == ReminderOwner.caregiver;
    final state = ref.watch(reminderEditorProvider(owner));
    final editor = ref.read(reminderEditorProvider(owner).notifier);
    final id = reminderId;
    if (id == null) {
      final people = caregiver
          ? ref.watch(elderlyListProvider).valueOrNull?.value ?? const []
          : null;
      return AppSheetContent(
        title: l10n.reminderAddTitle,
        children: [
          ReminderForm(
            state: state,
            people: people,
            suggestions: caregiver,
            submitLabel: l10n.reminderSave,
            onSubmit: (draft, personChosen) async {
              final result = await editor.add(
                draft,
                personChosen: personChosen,
              );
              if (!context.mounted) return;
              switch (result) {
                case ReminderSaved():
                  _done(context, l10n.reminderSaved);
                case ReminderQueued():
                  _done(context, l10n.reminderQueued);
                case null:
                  break;
              }
            },
          ),
        ],
      );
    }
    final reminder = ref.watch(reminderProvider(id));
    return AppSheetContent(
      title: l10n.reminderEditTitle,
      children: [
        AppStateSwitcher(
          state: ViewState.of(reminder),
          child: switch (reminder) {
            AsyncValue(valueOrNull: final value?) when value.time != null =>
              ReminderForm(
                state: state,
                submitLabel: l10n.medicineSaveChanges,
                initial: ReminderDraft(
                  elderlyId: value.elderlyId,
                  title: value.title,
                  time: value.time!, // Checked by the `when` above.
                  repeat: value.repeat,
                ),
                onSubmit: (draft, _) async {
                  if (await editor.update(id, draft) && context.mounted) {
                    _done(context, l10n.reminderUpdated);
                  }
                },
              ),
            AsyncValue(hasValue: true) => AppEmptyView(
              icon: Iconsax.search_zoom_out,
              message: l10n.reminderNotFound,
            ),
            _ => const AppFormSkeleton(),
          },
        ),
      ],
    );
  }
}
