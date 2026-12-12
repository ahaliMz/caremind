import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/animations/pressable_scale.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../services/offline_ai_assistant.dart';
import '../../../../widgets/memory_image_view.dart';
import '../../domain/assistant_destination.dart';
import '../../domain/chat_message.dart';
import '../chat_destinations.dart';
import '../state/chat_controller.dart';
import '../state/chat_state.dart';

/// Cards under an answer: what was saved, a matched photo, people to call.
class AssistantExtras extends StatelessWidget {
  const AssistantExtras({
    super.key,
    required this.scope,
    required this.message,
  });

  final ChatScope scope;
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medicine = message.savedMedicine;
    final reminder = message.savedReminder;
    final photo = message.photoBase64;
    final medicinesPath = destinationPath(
      AssistantDestination.medicines,
      scope,
    );
    final remindersPath = destinationPath(
      AssistantDestination.reminders,
      scope,
    );
    final memoriesPath = destinationPath(AssistantDestination.memories, scope);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (medicine != null)
            _ResultCard(
              icon: Icons.medication_outlined,
              text: medicine.dosage.isEmpty
                  ? medicine.name
                  : '${medicine.name} (${medicine.dosage})',
              actionLabel: l10n.chatViewMedicine,
              path: medicinesPath,
            ),
          if (reminder != null)
            _ResultCard(
              icon: Icons.alarm_rounded,
              text: l10n.chatReminderSet(reminder.title, reminder.timeOfDay),
              actionLabel: null,
              path: remindersPath,
            ),
          if (message.savedMemory && memoriesPath != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.push(memoriesPath),
                icon: const Icon(
                  Icons.photo_library_outlined,
                  size: AppSizes.iconSm,
                ),
                label: Text(l10n.chatViewMemories),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    AppSizes.minTouchTarget,
                    AppSizes.minTouchTarget,
                  ),
                ),
              ),
            ),
          if (photo != null)
            _PhotoPreview(scope: scope, message: message, base64: photo),
          // Fear or "where am I": a way into the calm space (the elderly app only).
          if (message.offerCalm && scope.owner == ChatOwner.elderly)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: OutlinedButton.icon(
                onPressed: () => context.push(AppPaths.elderlyCalm),
                icon: const Icon(Icons.spa_rounded, size: AppSizes.iconSm),
                label: Text(l10n.calmOpenBreathing),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
                ),
              ),
            ),
          for (final contact in message.contacts.take(2))
            _CallButton(contact: contact),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.path,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final String? path;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final target = path;
    final card = Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: target == null ? null : () => context.push(target),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: scheme.onPrimaryContainer,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    text,
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                if (actionLabel != null && target != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      actionLabel!,
                      textAlign: TextAlign.end,
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: card,
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({
    required this.scope,
    required this.message,
    required this.base64,
  });

  final ChatScope scope;
  final ChatMessage message;
  final String base64;

  @override
  Widget build(BuildContext context) {
    final memoryId = message.photoMemoryId;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Semantics(
        button: memoryId != null,
        label: context.l10n.chatOpenPhoto,
        child: GestureDetector(
          onTap: memoryId == null
              ? null
              : () => context.push(
                  AppPaths.chatPhoto(
                    scope.owner,
                    memoryId,
                    elderlyId: scope.elderlyId,
                  ),
                ),
          child: AspectRatio(
            aspectRatio: AppSizes.chatPhotoAspectRatio,
            child: MemoryImageView(
              base64Data: base64,
              width: double.infinity,
              height: double.infinity,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.contact});

  final CareContact contact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: FilledButton.icon(
        onPressed: () => OfflineAiAssistant.dialPhone(contact.phone),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
          backgroundColor: Theme.of(context).colorScheme.secondary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
        icon: const Icon(Icons.call_rounded, size: AppSizes.iconSm),
        label: Text(
          context.l10n.chatCall(contact.name),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Tap-able replies the assistant suggests (for example the names after "কার জন্য?").
class SuggestedReplies extends ConsumerWidget {
  const SuggestedReplies({
    super.key,
    required this.scope,
    required this.replies,
  });

  final ChatScope scope;
  final List<String> replies;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final sending = ref.watch(
      chatControllerProvider(scope).select((s) => s.isSending),
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final reply in replies)
            PressableScale(
              child: ActionChip(
                label: Text(reply),
                labelStyle: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: scheme.secondary),
                side: BorderSide(color: scheme.primary),
                shape: const StadiumBorder(),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onPressed: sending
                    ? null
                    : () => ref
                          .read(chatControllerProvider(scope).notifier)
                          .send(
                            reply,
                            languageCode: Localizations.localeOf(
                              context,
                            ).languageCode,
                          ),
              ),
            ),
        ],
      ),
    );
  }
}
