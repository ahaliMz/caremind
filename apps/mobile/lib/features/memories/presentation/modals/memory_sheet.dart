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
import '../../domain/memory.dart';
import '../memory_paths.dart';
import '../state/memories_providers.dart';
import '../widgets/memory_form.dart';

/// The caregiver's add form (`/caregiver/memories/new`) and either role's
/// edit form (`.../:memoryId/edit`: words and category).
class MemorySheet extends ConsumerWidget {
  const MemorySheet({super.key, required this.owner, this.memoryId});

  final MemoryOwner owner;

  /// Null to add a new memory (caregiver).
  final int? memoryId;

  void _done(BuildContext context, String message) {
    showAppSnackBar(context, message);
    popOrGo(context, owner.list);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(memoryEditorProvider(owner));
    final editor = ref.read(memoryEditorProvider(owner).notifier);
    final id = memoryId;
    if (id == null) {
      final people =
          ref.watch(elderlyListProvider).valueOrNull?.value ?? const [];
      return AppSheetContent(
        title: l10n.memoryAddForElderly,
        children: [
          MemoryForm(
            state: state,
            people: people,
            submitLabel: l10n.memorySave,
            onSubmit: (draft, personChosen) async {
              final result = await editor.add(
                draft.text.trim().isEmpty && draft.photo != null
                    ? draft.copyWith(text: l10n.memoryPhotoOnly)
                    : draft,
                personChosen: personChosen,
              );
              if (result != null && context.mounted) {
                _done(context, l10n.memorySavedForElderly);
              }
            },
          ),
        ],
      );
    }
    final memory = ref.watch(memoryProvider(id));
    return AppSheetContent(
      title: l10n.memoryEditTitle,
      children: [
        AppStateSwitcher(
          state: ViewState.of(memory),
          child: switch (memory) {
            AsyncValue(valueOrNull: final value?) => MemoryForm(
              state: state,
              withPhoto: false,
              withCategory: owner == MemoryOwner.caregiver,
              submitLabel: l10n.medicineSaveChanges,
              initial: MemoryDraft(text: value.text, category: value.category),
              onSubmit: (draft, _) async {
                final saved = await editor.update(
                  id,
                  text: draft.text,
                  category: draft.category,
                );
                if (saved && context.mounted) {
                  _done(context, l10n.memoryUpdated);
                }
              },
            ),
            AsyncValue(hasValue: true) => AppEmptyView(
              icon: Iconsax.search_zoom_out,
              message: l10n.memoryNotFound,
            ),
            _ => const AppFormSkeleton(),
          },
        ),
      ],
    );
  }
}
