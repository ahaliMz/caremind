import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_dialer.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../domain/calm.dart';
import '../state/orientation_provider.dart';

/// "Talk to someone": a call button for each family member, emergency contact and doctor.
class FamilyCallCard extends ConsumerWidget {
  const FamilyCallCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final orientation = ref.watch(orientationProvider);
    final data = orientation.valueOrNull;
    final callable = [
      for (final c in data?.contacts ?? const <CalmContact>[])
        if (c.phone != null) c,
    ];
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.calmCallTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            if (data == null)
              const AppFormSkeleton(fields: 0)
            else if (callable.isEmpty)
              Text(l10n.calmNoContacts, style: theme.textTheme.bodyLarge)
            else
              for (final contact in callable)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _CallButton(contact: contact),
                ),
            if (data?.fromCache ?? false)
              Text(
                l10n.calmOffline,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.contact});

  final CalmContact contact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = switch (contact.kind) {
      ContactKind.family => l10n.calmKindFamily,
      ContactKind.emergency => l10n.calmKindEmergency,
      ContactKind.doctor => l10n.calmKindDoctor,
    };
    return FilledButton.tonal(
      onPressed: () => dialPhone(contact.phone),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        alignment: AlignmentDirectional.centerStart,
      ),
      child: Row(
        children: [
          const Icon(Iconsax.call),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.calmCall(contact.name)),
                Text(kind, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
