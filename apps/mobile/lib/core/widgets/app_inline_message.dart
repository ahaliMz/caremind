import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../theme/app_spacing.dart';

/// What an inline message is about; it decides colour and icon.
enum AppMessageTone { error, info }

/// A message shown inside a page or form (not a snackbar), for example why a
/// sign-in failed. Colour is never the only signal: it always has an icon.
class AppInlineMessage extends StatelessWidget {
  const AppInlineMessage({
    super.key,
    required this.message,
    this.tone = AppMessageTone.error,
    this.icon,
  });

  final String message;
  final AppMessageTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (tone) {
      AppMessageTone.error => scheme.error,
      AppMessageTone.info => scheme.onPrimaryContainer,
    };
    final fallbackIcon = switch (tone) {
      AppMessageTone.error => Iconsax.info_circle,
      AppMessageTone.info => Iconsax.info_circle,
    };
    return Semantics(
      liveRegion: tone == AppMessageTone.error,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: AppOpacity.tint),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: color.withValues(alpha: AppOpacity.outline),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? fallbackIcon, color: color, size: AppSizes.iconSm),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
