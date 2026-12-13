import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';

/// The home's four everyday services: two per row, one per row when narrow.
class ServicesGrid extends StatelessWidget {
  const ServicesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      _ServiceTile(
        icon: Icons.medication_outlined,
        title: l10n.homeServiceMedicines,
        subtitle: l10n.homeServiceMedicinesSub,
        path: AppPaths.elderlyMedicines,
      ),
      _ServiceTile(
        icon: Icons.edit_note_rounded,
        title: l10n.homeServiceRecord,
        subtitle: l10n.homeServiceRecordSub,
        path: AppPaths.elderlyRecordMemory,
      ),
      _ServiceTile(
        icon: Icons.photo_library_outlined,
        title: l10n.homeServiceTimeline,
        subtitle: l10n.homeServiceTimelineSub,
        path: AppPaths.elderlyTimeline,
      ),
      _ServiceTile(
        icon: Icons.medical_services_outlined,
        title: l10n.homeServiceMedicalCard,
        subtitle: l10n.homeServiceMedicalCardSub,
        path: AppPaths.elderlyMedicalCard,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= AppLayout.twoColumnMinWidth
            ? 2
            : 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i += columns)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = i; j < i + columns; j++) ...[
                      if (j > i) const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: j < tiles.length
                            ? tiles[j]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.path,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressableScale(
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(path),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(height: AppSpacing.sm),
                Text(title, style: theme.textTheme.titleSmall),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
