import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_bar_title.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../../../brain/presentation/widgets/brain_entry_card.dart';
import '../../../calm/presentation/widgets/calm_entry_card.dart';
import '../../../medicines/presentation/state/medicines_providers.dart';
import '../../../medicines/presentation/widgets/next_dose_card.dart';
import '../../../mood/presentation/widgets/mood_check_in_card.dart';
import '../../../reminders/presentation/state/reminders_providers.dart';
import '../../../reminders/presentation/widgets/upcoming_reminders_card.dart';
import '../../../reminisce/presentation/widgets/reminisce_entry_card.dart';
import '../../../sos/presentation/widgets/sos_banner.dart';
import '../widgets/greeting_card.dart';
import '../widgets/services_grid.dart';
import '../widgets/voice_card.dart';

/// The elderly person's single home screen (`/elderly`): no bottom
/// navigation; everything else opens from here or from the drawer.
class ElderlyHomePage extends ConsumerWidget {
  const ElderlyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.homeMenuTooltip,
          icon: const Icon(Iconsax.menu_1),
          onPressed: () => context.push(AppPaths.elderlyMenu),
        ),
        titleSpacing: 0,
        title: AppBarTitle(l10n.appName),
        actions: [
          const AppLanguageToggle(),
          IconButton(
            tooltip: l10n.homeMedicalCardTooltip,
            icon: Icon(
              Iconsax.health5,
              color: theme.colorScheme.error,
            ),
            onPressed: () => context.push(AppPaths.elderlyMedicalCard),
          ),
          IconButton(
            tooltip: l10n.profileTitle,
            icon: const Icon(Iconsax.user),
            onPressed: () => context.push(AppPaths.elderlyProfile),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.contentMaxWidth,
            ),
            child: RefreshIndicator.adaptive(
              onRefresh: () => Future.wait([
                ref.read(todayDosesProvider.notifier).refresh(),
                ref.read(remindersProvider.notifier).refresh(),
              ]),
              child: RevealScope(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: StaggeredReveal.wrapAll([
                    const GreetingCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const VoiceCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const MoodCheckInCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const CalmEntryCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const ReminisceEntryCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const BrainEntryCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const NextDoseCard(),
                    const SizedBox(height: AppSpacing.lg),
                    const UpcomingRemindersCard(),
                    const SizedBox(height: AppSpacing.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.homeServicesTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ServicesGrid(),
                    const SizedBox(height: AppSpacing.sm),
                    const SosBanner(),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
