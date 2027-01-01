import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_memory_image.dart';
import '../../domain/memory.dart';
import 'memory_texts.dart';

/// One memory: category, for whom, the words, and its photo.
class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.memory,
    this.editPath,
    this.deletePath,
    this.photoPath,
  });

  final Memory memory;

  /// Null hides the action (offline, or not yet synced).
  final String? editPath;
  final String? deletePath;
  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final m = memory;
    final photo = m.photo;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _Tag(text: memoryCategoryLabel(l10n, m.category)),
                      if (m.waitingToSync)
                        _Tag(text: l10n.doseStatusWaiting)
                      else if (m.byCaregiver)
                        _Tag(
                          text: m.elderlyName.isEmpty
                              ? l10n.memoryByCaregiver
                              : l10n.memoryFor(m.elderlyName),
                        ),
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
            const SizedBox(height: AppSpacing.sm),
            Text(m.text, style: theme.textTheme.titleMedium),
            if (photo != null) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                button: photoPath != null,
                label: l10n.memoryOpenPhoto,
                child: PressableScale(
                  child: GestureDetector(
                    onTap: switch (photoPath) {
                      final path? => () => context.push(path),
                      null => null,
                    },
                    child: AspectRatio(
                      aspectRatio: AppSizes.chatPhotoAspectRatio,
                      child: AppMemoryImage(base64Data: photo),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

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
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}
