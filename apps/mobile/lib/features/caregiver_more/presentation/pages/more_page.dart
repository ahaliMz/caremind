import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_nav_tile.dart';
import '../../../alerts/presentation/state/alerts_controller.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../../care_space/presentation/state/care_space_providers.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The caregiver's More tab (`/caregiver/more`): profile, family, schedules,
/// reports and sign-out. Screens owned by the home tab open there (`go`).
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(selectedElderlyProvider).valueOrNull;
    final alerts = ref.watch(activeAlertCountProvider);
    final elderlyId = selected?.id;
    return Scaffold(
      appBar: AppBar(title: AppBarTitle(l10n.moreTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: RevealScope(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: StaggeredReveal.wrapAll([
                const _ProfileHeader(),
                const SizedBox(height: AppSpacing.xl),
                AppNavSection(
                  title: l10n.moreSectionCare,
                  tiles: [
                    if (elderlyId != null)
                      AppNavTile(
                        icon: Icons.person_outline_rounded,
                        title: l10n.moreElderlyProfile,
                        subtitle: l10n.moreElderlyProfileSub,
                        onTap: () => context.push(
                          AppPaths.caregiverElderlyProfile(elderlyId),
                        ),
                      ),
                    AppNavTile(
                      icon: Icons.people_alt_outlined,
                      title: l10n.moreMembers,
                      subtitle: l10n.moreMembersSub,
                      onTap: () => context.push(AppPaths.caregiverMembers),
                    ),
                    AppNavTile(
                      icon: Icons.warning_amber_rounded,
                      title: l10n.moreAlerts,
                      subtitle: l10n.moreAlertsSub,
                      badge: alerts > 0 ? '$alerts' : null,
                      badgeLabel: l10n.moreAlertsBadge(alerts),
                      onTap: () => context.go(AppPaths.caregiverAlerts),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppNavSection(
                  title: l10n.moreSectionSchedule,
                  tiles: [
                    AppNavTile(
                      icon: Icons.alarm_rounded,
                      title: l10n.moreReminders,
                      subtitle: l10n.moreRemindersSub,
                      onTap: () => context.go(
                        AppPaths.caregiverReminders(elderlyId: elderlyId),
                      ),
                    ),
                    AppNavTile(
                      icon: Icons.description_outlined,
                      title: l10n.moreReport,
                      subtitle: l10n.moreReportSub,
                      onTap: () => context.go(
                        AppPaths.caregiverReport(elderlyId: elderlyId),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppNavSection(
                  title: l10n.moreSectionAccount,
                  tiles: [
                    AppNavTile(
                      icon: Icons.manage_accounts_outlined,
                      title: l10n.moreProfile,
                      subtitle: l10n.moreProfileSub,
                      onTap: () => context.push(AppPaths.caregiverProfile),
                    ),
                    AppNavTile(
                      icon: Icons.logout_rounded,
                      title: l10n.moreSignOut,
                      subtitle: l10n.moreSignOutSub,
                      destructive: true,
                      onTap: () => context.push(AppPaths.caregiverSignOut),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.moreFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  l10n.authFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(currentUserProvider);
    final space = ref.watch(careSpaceProvider).valueOrNull?.name ?? '';
    final name = (user?.firstName.isEmpty ?? true)
        ? l10n.dashboardCaregiverFallback
        : '${user!.firstName} ${user.lastName}'.trim();
    final contact = user?.phone ?? user?.email ?? '';
    return Card(
      color: scheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppSizes.avatarLg / 2,
              backgroundColor: scheme.onPrimary,
              child: Text(
                name.characters.first.toUpperCase(),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                  if (contact.isNotEmpty)
                    Text(
                      contact,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.moreRoleLine(
                      space.isEmpty ? l10n.moreCareSpaceFallback : space,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.moreEditProfile,
              color: scheme.onPrimary,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppPaths.caregiverProfile),
            ),
          ],
        ),
      ),
    );
  }
}
