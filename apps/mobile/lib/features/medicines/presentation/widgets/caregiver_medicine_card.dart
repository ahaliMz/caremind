import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/medicine.dart';
import '../../../../core/utils/clock_time_format.dart';

/// A medicine on the caregiver's list: name, dosage, for whom, and its times.
class CaregiverMedicineCard extends StatelessWidget {
  const CaregiverMedicineCard({super.key, required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final m = medicine;
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.medication_rounded,
              color: scheme.primary,
              size: AppSizes.iconLg,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    m.dosage.isEmpty ? l10n.medicineNoDosage : m.dosage,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (m.elderlyName.isNotEmpty)
                        _Tag(
                          text: m.elderlyName,
                          icon: Icons.person_outline_rounded,
                        ),
                      for (final s in m.schedules)
                        _Tag(
                          text: formatClockTime(context, s.time),
                          icon: Icons.schedule_rounded,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.medicineEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push(AppPaths.caregiverMedicineEdit(m.id)),
            ),
            IconButton(
              tooltip: l10n.medicineDelete,
              color: scheme.error,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () =>
                  context.push(AppPaths.caregiverMedicineDelete(m.id)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSm, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
