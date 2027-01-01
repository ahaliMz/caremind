import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/widgets/app_select_chip.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/memory.dart';
import '../state/memories_providers.dart';
import '../widgets/memory_card.dart';
import '../widgets/memory_list.dart';
import '../widgets/memory_texts.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The caregiver's Memory tab (`/caregiver/memories?category=`): every saved
/// memory, filtered by category (kept in the link), with add, edit, delete.
class MemoryBankPage extends ConsumerWidget {
  const MemoryBankPage({super.key, this.category});

  /// The filter from `?category=`; null shows all.
  final MemoryCategory? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final memories = ref.watch(memoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.memoryBankTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Iconsax.refresh),
            onPressed: () => ref.read(memoriesProvider.notifier).refresh(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppPaths.caregiverMemoryNew),
        icon: const Icon(Iconsax.add),
        label: Text(l10n.memoryAdd),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: AppStateSwitcher(
            state: ViewState.of(memories),
            child: switch (memories) {
              AsyncValue(valueOrNull: final value?) => RevealScope(
                child: MemoryList(
                  owner: MemoryOwner.caregiver,
                  state: value,
                  bottomPadding: AppSizes.fabClearance,
                  items: [
                    for (final m in value.items)
                      if (category == null || m.category == category) m,
                  ],
                  header: _CategoryFilter(
                    selected: category,
                    total: value.items.length,
                  ),
                  empty: AppEmptyView(
                    icon: Iconsax.book_saved,
                    message:
                        '${category == null ? l10n.memoriesEmpty : l10n.memoriesEmptyCategory}\n${l10n.memoriesEmptyBody}',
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
                    SizedBox(height: AppSpacing.md),
                    MemoryCard(memory: Memory(id: 2, text: 'Xxxxx xxxxxxxx')),
                  ],
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// Category chips; the choice lives in `?category=` (replace: no back entry).
class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.total});

  final MemoryCategory? selected;
  final int total;

  void _choose(BuildContext context, MemoryCategory? category) {
    HapticFeedback.selectionClick();
    context.replace(AppPaths.caregiverMemories(category: category?.segment));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppSelectChip(
          label: l10n.memoryFilterAll(total),
          selected: selected == null,
          onSelected: () => _choose(context, null),
        ),
        for (final c in MemoryCategory.values)
          AppSelectChip(
            label: memoryCategoryLabel(l10n, c),
            selected: selected == c,
            onSelected: () => _choose(context, c),
          ),
      ],
    );
  }
}
