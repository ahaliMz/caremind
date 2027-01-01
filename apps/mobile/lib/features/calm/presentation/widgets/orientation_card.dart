import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/voice/speech_output.dart';
import '../../domain/calm.dart';
import '../state/orientation_provider.dart';

/// The time of day in words, with the same boundaries the assistant uses.
String periodOfDay(AppLocalizations l10n, DateTime now) {
  final h = now.hour;
  if (h >= 5 && h < 12) return l10n.calmPeriodMorning;
  if (h >= 12 && h < 16) return l10n.calmPeriodNoon;
  if (h >= 16 && h < 18) return l10n.calmPeriodAfternoon;
  if (h >= 18 && h < 20) return l10n.calmPeriodEvening;
  return l10n.calmPeriodNight;
}

/// Reality orientation: today, the date, the time of day, "you are safe", family.
class OrientationCard extends ConsumerWidget {
  const OrientationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
    final orientation = ref.watch(orientationProvider).valueOrNull;
    final name = orientation?.name ?? '';
    final family = [
      for (final c in orientation?.contacts ?? const <CalmContact>[])
        if (c.kind == ContactKind.family) c.name,
    ];

    final lines = [
      if (name.isNotEmpty) l10n.calmGreeting(name),
      l10n.calmToday(DateFormat.EEEE(locale).format(now)),
      DateFormat.yMMMMd(locale).format(now),
      l10n.calmNow(
        periodOfDay(l10n, now),
        DateFormat('h:mm', locale).format(now),
      ),
      l10n.calmSafe,
      if (family.isNotEmpty) l10n.calmFamilyNear(family.join(', ')),
    ];

    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (name.isNotEmpty)
              Text(
                lines.first,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            Text(
              l10n.calmToday(DateFormat.EEEE(locale).format(now)),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            Text(
              DateFormat.yMMMMd(locale).format(now),
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            Text(
              l10n.calmNow(
                periodOfDay(l10n, now),
                DateFormat('h:mm', locale).format(now),
              ),
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Iconsax.shield_tick5,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.calmSafe,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            if (family.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.calmFamilyNear(family.join(', ')),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => ref
                    .read(speechOutputProvider)
                    .speak(
                      lines.join(' '),
                      languageTag:
                          Localizations.localeOf(context).languageCode == 'bn'
                          ? 'bn-BD'
                          : 'en-US',
                    ),
                icon: const Icon(Iconsax.volume_high),
                label: Text(l10n.calmReadAloud),
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onPrimaryContainer,
                  minimumSize: const Size(
                    AppSizes.minTouchTarget,
                    AppSizes.minTouchTarget,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
