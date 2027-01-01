import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/memory.dart';
import '../state/memories_providers.dart';
import '../widgets/memory_card.dart';
import '../widgets/memory_list.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The elderly person's saved memories (`/elderly/timeline`), offline-first.
class TimelinePage extends ConsumerWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final memories = ref.watch(memoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.timelineTitle),
        actions: [
          const AppLanguageToggle(),
          IconButton(
            tooltip: l10n.memoryAdd,
            icon: const Icon(Iconsax.add_circle),
            onPressed: () => context.push(AppPaths.elderlyRecordMemory),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.formMaxWidth),
            child: AppStateSwitcher(
              state: ViewState.of(memories),
              child: switch (memories) {
                AsyncValue(valueOrNull: final value?) => RevealScope(
                  child: MemoryList(
                    owner: MemoryOwner.elderly,
                    state: value,
                    items: value.items,
                    empty: AppEmptyView(
                      icon: Iconsax.book_saved,
                      message: l10n.timelineEmpty,
                      action: AppFilledButton(
                        label: l10n.timelineWriteNew,
                        icon: Iconsax.note_2,
                        onPressed: () =>
                            context.push(AppPaths.elderlyRecordMemory),
                      ),
                    ),
                  ),
                ),
                AsyncValue(:final error?) => AppErrorView(
                  message: failureMessage(l10n, Failure.from(error)),
                  onRetry: () => ref.invalidate(memoriesProvider),
                ),
                _ => AppSkeleton(
                  child: ListView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: const [
                      MemoryCard(
                        memory: Memory(id: 1, text: 'Xxxxxx xxxx xxxxxxx xxxx'),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
