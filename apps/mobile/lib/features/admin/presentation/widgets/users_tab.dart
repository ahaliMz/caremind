import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/role_label.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../domain/admin.dart';
import '../state/admin_providers.dart';

/// Every account with a switch to enable or disable it (not the admin's own).
class UsersTab extends ConsumerStatefulWidget {
  const UsersTab({super.key});

  @override
  ConsumerState<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends ConsumerState<UsersTab>
    with AutomaticKeepAliveClientMixin {
  // The tab keeps its scroll position while the panel is open.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final users = ref.watch(adminUsersProvider);
    return AppStateSwitcher(
      state: (ViewState.of(users), users.valueOrNull?.isEmpty),
      child: switch (users) {
        AsyncValue(valueOrNull: final value?) when value.isEmpty =>
          AppEmptyView(
            icon: Icons.people_outline_rounded,
            message: l10n.adminUsersEmpty,
          ),
        AsyncValue(valueOrNull: final value?) => RevealScope(
          child: RefreshIndicator.adaptive(
            onRefresh: ref.read(adminUsersProvider.notifier).refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: value.length,
              itemBuilder: (context, i) => StaggeredReveal(
                key: ValueKey(value[i].id),
                child: _UserCard(user: value[i]),
              ),
            ),
          ),
        ),
        AsyncValue(:final error?) => AppErrorView(
          message: failureMessage(l10n, Failure.from(error)),
          onRetry: () => ref.invalidate(adminUsersProvider),
        ),
        _ => const _UsersSkeleton(),
      },
    );
  }
}

class _UsersSkeleton extends StatelessWidget {
  const _UsersSkeleton();

  @override
  Widget build(BuildContext context) => AppSkeleton(
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        for (var i = 0; i < 5; i++)
          _UserCard(
            user: AdminUser(
              id: -1 - i,
              email: 'xxxxxxxx@xxxxxxx.xxx',
              role: UserRole.caregiver,
              firstName: 'Xxxxx',
              lastName: 'Xxxxxxx',
            ),
          ),
      ],
    ),
  );
}

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.user});

  final AdminUser user;

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final l10n = context.l10n;
    final name = user.fullName.isEmpty ? user.email : user.fullName;
    final failure = await ref
        .read(adminUsersProvider.notifier)
        .setActive(user, active: on);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      failure != null
          ? l10n.adminStatusFailed
          : on
          ? l10n.adminUserEnabled(name)
          : l10n.adminUserDisabled(name),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSelf = ref.watch(currentUserIdProvider) == user.id;
    final name = user.fullName.isEmpty ? user.email : user.fullName;
    final muted = user.isActive ? null : scheme.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(switch (user.role) {
              UserRole.admin => Icons.admin_panel_settings_outlined,
              UserRole.caregiver => Icons.volunteer_activism_outlined,
              _ => Icons.person_outline_rounded,
            }, color: muted ?? scheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(color: muted),
                  ),
                  Text(
                    '${roleLabel(l10n, user.role)} • '
                    '${user.isActive ? l10n.adminActive : l10n.adminInactive}',
                    style: theme.textTheme.labelMedium,
                  ),
                  if (user.fullName.isNotEmpty)
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (isSelf)
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    l10n.adminSelf,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              )
            else
              Semantics(
                label: l10n.adminToggleLabel(name),
                child: Switch.adaptive(
                  value: user.isActive,
                  onChanged: (on) => _toggle(context, ref, on),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
