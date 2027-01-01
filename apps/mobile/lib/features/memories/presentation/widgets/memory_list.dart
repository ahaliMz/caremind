import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_load_more_footer.dart';
import '../../domain/memory.dart';
import '../memory_paths.dart';
import '../state/memories_providers.dart';
import 'memory_card.dart';

/// A paged list of memory cards with pull-to-refresh, the offline note and
/// the load-more footer. [empty] shows when there is nothing to list.
class MemoryList extends ConsumerWidget {
  const MemoryList({
    super.key,
    required this.owner,
    required this.state,
    required this.items,
    required this.empty,
    this.header,
    this.bottomPadding = AppSpacing.lg,
  });

  final MemoryOwner owner;
  final MemoryListState state;

  /// The memories to show (already filtered by the page).
  final List<Memory> items;
  final Widget empty;
  final Widget? header;
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(memoriesProvider.notifier);
    final lead = [
      ?header,
      if (state.fromCache)
        AppInlineMessage(
          tone: AppMessageTone.info,
          icon: Iconsax.cloud_cross,
          message: l10n.memoryOfflineBanner,
        ),
      if (items.isEmpty) empty,
    ];
    final footer = state.hasMore && !state.fromCache;
    return RefreshIndicator.adaptive(
      onRefresh: controller.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          bottomPadding,
        ),
        itemCount: lead.length + items.length + (footer ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index < lead.length) {
            return StaggeredReveal(child: lead[index]);
          }
          final i = index - lead.length;
          if (i == items.length) {
            return AppLoadMoreFooter(
              label: l10n.loadMoreMemories,
              loading: state.isLoadingMore,
              failedMessage: state.loadMoreFailure == null
                  ? null
                  : l10n.loadMoreFailed,
              onLoadMore: controller.loadMore,
            );
          }
          final m = items[i];
          final id = m.id;
          final canChange = id != null && !state.fromCache;
          return StaggeredReveal(
            key: ValueKey(id ?? 'waiting-$i'),
            child: MemoryCard(
              memory: m,
              editPath: canChange ? owner.edit(id) : null,
              deletePath: canChange ? owner.delete(id) : null,
              photoPath: id == null ? null : owner.photo(id),
            ),
          );
        },
      ),
    );
  }
}
