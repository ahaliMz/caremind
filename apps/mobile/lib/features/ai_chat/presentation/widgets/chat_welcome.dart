import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';

/// Empty conversation: a greeting and a few things to try.
class ChatWelcome extends ConsumerWidget {
  const ChatWelcome({super.key, required this.scope});

  final ChatScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final prompts = scope.owner == ChatOwner.elderly
        ? [
            l10n.chatPromptGlasses,
            l10n.chatPromptTodayMedicine,
            l10n.chatPromptSaveMemory,
            l10n.chatPromptReminisce,
            l10n.chatPromptSummary,
            l10n.chatPromptHowAreYou,
          ]
        : [
            l10n.chatPromptSetMedicine,
            l10n.chatPromptMedicineStatus,
            l10n.chatPromptWalkReminder,
            l10n.chatPromptSummary,
            l10n.chatPromptReport,
            l10n.chatPromptHowAreYou,
          ];
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      children: StaggeredRevealList.wrap([
        Center(
          child: Container(
            width: AppSizes.avatarLg,
            height: AppSizes.avatarLg,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              Iconsax.magicpen5,
              color: scheme.onPrimary,
              size: AppSizes.iconLg,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.chatWelcomeTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.chatWelcomeSubtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final prompt in prompts) _PromptCard(scope: scope, prompt: prompt),
        if (scope.owner == ChatOwner.elderly)
          _CheckInPromptCard(scope: scope, label: l10n.chatPromptCheckIn),
      ]),
    );
  }
}

/// Wraps every child of a welcome list in one reveal wave, leaving spacing boxes alone.
abstract final class StaggeredRevealList {
  static List<Widget> wrap(List<Widget> children) => [
    for (final child in children)
      child is SizedBox ? child : StaggeredReveal(child: child),
  ];
}

class _PromptCard extends ConsumerWidget {
  const _PromptCard({required this.scope, required this.prompt});

  final ChatScope scope;
  final String prompt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: PressableScale(
        child: Material(
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => ref
                .read(chatControllerProvider(scope).notifier)
                .send(
                  prompt,
                  languageCode: Localizations.localeOf(context).languageCode,
                ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        prompt,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Icon(
                      Iconsax.arrow_right_3,
                      size: AppSizes.iconSm,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckInPromptCard extends ConsumerWidget {
  const _CheckInPromptCard({required this.scope, required this.label});

  final ChatScope scope;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: OutlinedButton.icon(
        icon: const Icon(Iconsax.heart_tick, size: AppSizes.iconSm),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
          foregroundColor: scheme.primary,
        ),
        onPressed: () => ref
            .read(chatControllerProvider(scope).notifier)
            .showProactivePrompt(
              text: l10n.chatCheckInGreeting,
              replies: [
                l10n.chatCheckInTaken,
                l10n.chatCheckInMoodGood,
                l10n.chatCheckInLater,
              ],
            ),
      ),
    );
  }
}
