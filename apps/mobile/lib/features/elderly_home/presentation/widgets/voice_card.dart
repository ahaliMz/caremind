import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';

/// Talking to the assistant from the home: the microphone and quick questions
/// open the chat, which listens, answers and reads the answer aloud.
class VoiceCard extends StatelessWidget {
  const VoiceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    void open(ChatStart? start) =>
        context.push(AppPaths.chat(ChatOwner.elderly, start: start));
    final quick = [
      (ChatStart.askGlasses, l10n.homeQuickGlasses),
      (ChatStart.askMedicines, l10n.homeQuickMedicines),
      (ChatStart.askHowAreYou, l10n.homeQuickHowAreYou),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Iconsax.magicpen5,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.homeVoiceTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        l10n.homeVoiceHint,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppFilledButton(
              label: l10n.homeVoiceButton,
              icon: Iconsax.microphone_2,
              onPressed: () => open(ChatStart.listen),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (start, label) in quick)
                  AppOutlinedButton(label: label, onPressed: () => open(start)),
                AppTextButton(
                  label: l10n.homeOpenChat,
                  icon: Iconsax.message,
                  onPressed: () => open(null),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
