import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_time_format.dart';
import '../../domain/reminder.dart';
import 'reminder_texts.dart';

/// One reminder: title, time, repeat, for whom; edit and delete when allowed.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    this.editPath,
    this.deletePath,
  });

  final HealthReminder reminder;

  /// Null hides the button (offline, or not yet synced).
  final String? editPath;
  final String? deletePath;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final r = reminder;
    final details = [
      if (r.time case final time?) formatClockTime(context, time),
      if (r.waitingToSync)
        l10n.doseStatusWaiting
      else
        repeatLabel(l10n, r.repeat),
      if (r.elderlyName.isNotEmpty) r.elderlyName,
    ].join(' • ');
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(
              Iconsax.alarm,
              color: scheme.tertiary,
              size: AppSizes.iconLg,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(details, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (editPath case final path?)
              IconButton(
                tooltip: l10n.medicineEdit,
                icon: const Icon(Iconsax.edit),
                onPressed: () => context.push(path),
              ),
            if (deletePath case final path?)
              IconButton(
                tooltip: l10n.medicineDelete,
                color: scheme.error,
                icon: const Icon(Iconsax.trash),
                onPressed: () => context.push(path),
              ),
          ],
        ),
      ),
    );
  }
}
