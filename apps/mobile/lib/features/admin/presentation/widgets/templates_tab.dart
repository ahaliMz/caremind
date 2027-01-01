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
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_skeleton.dart';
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
    return AppStateSwitcher(
      state: (ViewState.of(templates), templates.valueOrNull?.isEmpty),
      child: switch (templates) {
        AsyncValue(valueOrNull: final value?) when value.isEmpty =>
          AppEmptyView(
            icon: Iconsax.document,
            message: l10n.adminTemplatesEmpty,
          ),
        AsyncValue(valueOrNull: final value?) => RefreshIndicator.adaptive(
          onRefresh: () => ref.refresh(promptTemplatesProvider.future),
          child: RevealScope(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: value.length,
              itemBuilder: (context, i) => StaggeredReveal(
                key: ValueKey(value[i].id),
                child: _TemplateCard(template: value[i]),
              ),
            ),
          ),
        ),
        AsyncValue(:final error?) => AppErrorView(
          message: failureMessage(l10n, Failure.from(error)),
          onRetry: () => ref.invalidate(promptTemplatesProvider),
        ),
        _ => const _Skeleton(),
      },
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template});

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
                  icon: const Icon(Iconsax.edit),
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

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => AppSkeleton(
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        for (var i = 0; i < 3; i++)
          _TemplateCard(
            template: PromptTemplate(
              id: -1 - i,
              key: 'xxxxxxxx_xxxxx',
              description: 'Xxxxx xxxxxx xxxxxxxx',
              text: 'Xxxx xxxxxxx xxxx {xxxxx} xxxx xxxxx.',
            ),
          ),
      ],
    ),
  );
}
