import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_nav_tile.dart';
import '../../../auth/presentation/state/session_controller.dart';

/// The admin panel's menu (`/admin/<tab>/menu`).
class AdminDrawer extends ConsumerWidget {
  const AdminDrawer({super.key, required this.tab});

  /// The tab it was opened from.
  final AdminTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final first = ref.watch(currentUserProvider)?.firstName ?? '';
    final items = [
      (
        Icons.people_outline_rounded,
        l10n.adminTabUsers,
        AppPaths.adminTab(AdminTab.users),
      ),
      (
        Icons.history_rounded,
        l10n.adminTabAudit,
        AppPaths.adminTab(AdminTab.audit),
      ),
      (
        Icons.article_outlined,
        l10n.adminTabTemplates,
        AppPaths.adminTab(AdminTab.templates),
      ),
      (
        Icons.person_outline_rounded,
        l10n.profileTitle,
        AppPaths.adminProfile(tab),
      ),
    ];
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          ColoredBox(
            color: scheme.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.security_rounded, color: scheme.onPrimary),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.appName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                    Text(
                      l10n.adminDrawerRole(
                        first.isEmpty ? l10n.roleAdmin : first,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (icon, title, path) in items)
            AppNavTile(icon: icon, title: title, onTap: () => context.go(path)),
          const Divider(),
          AppNavTile(
            icon: Icons.logout_rounded,
            title: l10n.moreSignOut,
            subtitle: l10n.adminDrawerSignOutSub,
            destructive: true,
            onTap: () => context.push(AppPaths.adminMenuSignOut(tab)),
          ),
        ],
      ),
    );
  }
}
