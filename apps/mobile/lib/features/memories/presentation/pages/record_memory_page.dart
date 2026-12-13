import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/memory.dart';
import '../state/memories_providers.dart';
import '../widgets/memory_form.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// "What do you want to remember?" (`/elderly/timeline/new`, full screen):
/// words typed or spoken, and a photo. Words save offline too.
class RecordMemoryPage extends ConsumerWidget {
  const RecordMemoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(memoryEditorProvider(MemoryOwner.elderly));
    return Scaffold(
      appBar: AppBar(title: AppBarTitle(l10n.recordTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
            child: RevealScope(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: StaggeredReveal.wrapAll([
                  Text(
                    l10n.recordQuestion,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MemoryForm(
                    state: state,
                    withCategory: false,
                    hint: l10n.recordHint,
                    examples: [
                      l10n.recordExampleGlasses,
                      l10n.recordExampleKey,
                      l10n.recordExampleWater,
                    ],
                    submitLabel: l10n.recordSave,
                    onSubmit: (draft, _) async {
                      final result = await ref
                          .read(
                            memoryEditorProvider(MemoryOwner.elderly).notifier,
                          )
                          .add(
                            draft.text.trim().isEmpty && draft.photo != null
                                ? draft.copyWith(text: l10n.memoryPhotoOnly)
                                : draft,
                          );
                      if (result == null || !context.mounted) return;
                      showAppSnackBar(
                        context,
                        result is MemoryQueued
                            ? l10n.memoryQueued
                            : l10n.memorySaved,
                      );
                      // The timeline is the page beneath: back shows the new memory.
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppPaths.elderlyTimeline);
                      }
                    },
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
