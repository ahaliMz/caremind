import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_nav_tile.dart';
import '../../../auth/presentation/state/session_controller.dart';

/// The elderly home's menu (`/elderly/menu`). Destinations replace the drawer
/// with their screen; signing out asks first (`/elderly/menu/sign-out`).
class ElderlyDrawer extends ConsumerWidget {
  const ElderlyDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final first = ref.watch(currentUserProvider)?.firstName ?? '';
    final items = [
      (
        Iconsax.health,
        l10n.medicalCardTitle,
        l10n.homeDrawerMedicalCardSub,
        AppPaths.elderlyMedicalCard,
      ),
      (
        Iconsax.user,
        l10n.profileTitle,
        l10n.homeDrawerProfileSub,
        AppPaths.elderlyProfile,
      ),
      (
        Iconsax.health,
        l10n.homeServiceMedicines,
        null,
        AppPaths.elderlyMedicines,
      ),
      (
        Iconsax.notification,
        l10n.homeDrawerReminders,
        l10n.homeDrawerRemindersSub,
        AppPaths.elderlyReminders,
      ),
      (
        Iconsax.gallery,
        l10n.homeDrawerTimeline,
        null,
        AppPaths.elderlyTimeline,
      ),
      (Iconsax.warning_2, l10n.sosBannerTitle, null, AppPaths.elderlySos),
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
                    Icon(
                      Iconsax.shield_tick5,
                      color: scheme.onPrimary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.appName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                    Text(
                      l10n.homeDrawerRole(
                        first.isEmpty ? l10n.homeNameFallback : first,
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
          for (final (icon, title, subtitle, path) in items)
            AppNavTile(
              icon: icon,
              title: title,
              subtitle: subtitle,
              onTap: () => context.go(path),
            ),
          const Divider(),
          AppNavTile(
            icon: Iconsax.logout,
            title: l10n.moreSignOut,
            subtitle: l10n.homeDrawerSignOutSub,
            destructive: true,
            onTap: () => context.push(AppPaths.elderlyMenuSignOut),
          ),
        ],
      ),
    );
  }
}
