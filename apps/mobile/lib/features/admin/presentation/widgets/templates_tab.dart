import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/admin.dart';
import '../state/admin_providers.dart';

/// The AI's prompt templates, each editable.
class TemplatesTab extends ConsumerStatefulWidget {
  const TemplatesTab({super.key});

  @override
  ConsumerState<TemplatesTab> createState() => _TemplatesTabState();
}

class _TemplatesTabState extends ConsumerState<TemplatesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final templates = ref.watch(promptTemplatesProvider);
    return switch (templates) {
      AsyncValue(:final value?) when value.isEmpty => AppEmptyView(
        icon: Icons.article_outlined,
        message: l10n.adminTemplatesEmpty,
      ),
      AsyncValue(:final value?) => RefreshIndicator.adaptive(
        onRefresh: () => ref.refresh(promptTemplatesProvider.future),
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: value.length,
          itemBuilder: (context, i) =>
              _TemplateCard(key: ValueKey(value[i].id), template: value[i]),
        ),
      ),
      AsyncValue(:final error?) => AppErrorView(
        message: failureMessage(l10n, Failure.from(error)),
        onRetry: () => ref.invalidate(promptTemplatesProvider),
      ),
      _ => const Center(child: CircularProgressIndicator.adaptive()),
    };
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({super.key, required this.template});

  final PromptTemplate template;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final t = template;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(t.key, style: theme.textTheme.titleSmall)),
                IconButton(
                  tooltip: l10n.adminTemplateEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push(AppPaths.adminTemplateEdit(t.id)),
                ),
              ],
            ),
            if (t.description.isNotEmpty)
              Text(t.description, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(t.text, style: theme.textTheme.bodyMedium),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
