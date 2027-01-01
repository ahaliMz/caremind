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
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../domain/alert.dart';
import '../state/alerts_controller.dart';
import '../widgets/alert_card.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The alert centre: SOS, confusion and missed doses, newest first.
/// Home tab: `/caregiver/home/alerts`, nav bar visible.
class AlertsPage extends ConsumerWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final alerts = ref.watch(alertsControllerProvider);
    final controller = ref.read(alertsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.alertsTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Iconsax.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: AppStateSwitcher(
            state: (ViewState.of(alerts), alerts.valueOrNull?.isEmpty),
            child: switch (alerts) {
              AsyncValue(valueOrNull: final value?) =>
                RefreshIndicator.adaptive(
                  onRefresh: controller.refresh,
                  child: value.isEmpty
                      ? const _AllSafe()
                      : RevealScope(child: _AlertList(alerts: value)),
                ),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(alertsControllerProvider),
              ),
              _ => const _AlertsSkeleton(),
            },
          ),
        ),
      ),
    );
  }
}

class _AlertList extends StatelessWidget {
  const _AlertList({required this.alerts});

  final List<CareAlert> alerts;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: alerts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return StaggeredReveal(
          key: ValueKey('${alert.kind.wire}-${alert.id}'),
          child: AlertCard(
            alert: alert,
            onOpen: switch (alert.kind) {
              AlertKind.sos => null,
              AlertKind.confusion => () => context.push(
                AppPaths.caregiverConfusion(alert.id),
              ),
              AlertKind.missedDose => () => context.push(
                AppPaths.caregiverMissedDose(alert.id),
              ),
            },
          ),
        );
      },
    );
  }
}

/// No alerts at all. Scrollable, so pull-to-refresh still works.
class _AllSafe extends StatelessWidget {
  const _AllSafe();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(
            icon: Iconsax.shield_tick,
            message: '${l10n.alertsEmptyTitle}\n${l10n.alertsEmptyBody}',
          ),
        ),
      ),
    );
  }
}

class _AlertsSkeleton extends StatelessWidget {
  const _AlertsSkeleton();

  @override
  Widget build(BuildContext context) {
    const sample = CareAlert(
      id: 0,
      kind: AlertKind.missedDose,
      active: true,
      patientName: 'Xxxxxx Xxxxx',
      topic: 'Xxxxxxxx',
      dosage: 'xxx xx',
    );
    return AppSkeleton(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, _) => const AlertCard(alert: sample),
      ),
    );
  }
}
