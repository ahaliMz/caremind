import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/admin.dart';
import '../state/admin_providers.dart';

/// The latest admin actions, newest first.
class AuditTab extends ConsumerStatefulWidget {
  const AuditTab({super.key});

  @override
  ConsumerState<AuditTab> createState() => _AuditTabState();
}

class _AuditTabState extends ConsumerState<AuditTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final log = ref.watch(adminAuditProvider);
    return switch (log) {
      AsyncValue(:final value?) when value.isEmpty => AppEmptyView(
        icon: Icons.history_rounded,
        message: l10n.adminAuditEmpty,
      ),
      AsyncValue(:final value?) => RefreshIndicator.adaptive(
        onRefresh: () => ref.refresh(adminAuditProvider.future),
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: value.length,
          itemBuilder: (context, i) =>
              _AuditCard(key: ValueKey(value[i].id), entry: value[i]),
        ),
      ),
      AsyncValue(:final error?) => AppErrorView(
        message: failureMessage(l10n, Failure.from(error)),
        onRetry: () => ref.invalidate(adminAuditProvider),
      ),
      _ => const Center(child: CircularProgressIndicator.adaptive()),
    };
  }
}

class _AuditCard extends StatelessWidget {
  const _AuditCard({super.key, required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final e = entry;
    final target = [
      if (e.targetType.isNotEmpty) e.targetType,
      if (e.targetId case final id?) '#$id',
    ].join(' ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(e.action, style: theme.textTheme.titleSmall),
            if (e.at case final at?)
              Text(
                DateFormat.yMMMd(l10n.localeName).add_jm().format(at),
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.adminAuditBy(
                e.adminEmail.isEmpty ? l10n.adminAuditSystem : e.adminEmail,
                target,
              ),
              style: theme.textTheme.bodyMedium,
            ),
            if (e.details.isNotEmpty)
              Text(
                e.details,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
