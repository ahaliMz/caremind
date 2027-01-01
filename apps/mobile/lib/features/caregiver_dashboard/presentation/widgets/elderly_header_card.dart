import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_select_chip.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../care_space/domain/care_space.dart';
import '../../../care_space/presentation/state/care_space_providers.dart';

/// Who the dashboard is about: the elderly people to choose from, the family
/// code to invite one, and the chosen person's medical card.
class ElderlyHeaderCard extends ConsumerWidget {
  const ElderlyHeaderCard({
    super.key,
    required this.people,
    required this.selected,
  });

  final List<ElderlyMember> people;
  final ElderlyMember? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final code = ref.watch(careSpaceProvider).valueOrNull?.familyCode ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.dashboardElderlyMember,
                  style: theme.textTheme.titleSmall,
                ),
                if (code.isNotEmpty)
                  Semantics(
                    button: true,
                    label: l10n.dashboardFamilyCode(code),
                    excludeSemantics: true,
                    child: AppOutlinedButton(
                      label: code,
                      icon: Iconsax.copy,
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: code));
                        if (context.mounted) {
                          showAppSnackBar(
                            context,
                            l10n.dashboardFamilyCodeCopied(code),
                          );
                        }
                      },
                    ),
                  ),
                if (selected case final person?)
                  AppOutlinedButton(
                    label: l10n.dashboardMedicalId,
                    icon: Iconsax.health5,
                    onPressed: () =>
                        context.push(AppPaths.caregiverMedicalCard(person.id)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (people.isEmpty)
              AppInlineMessage(
                tone: AppMessageTone.info,
                message: l10n.dashboardNoElderly,
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final person in people)
                    AppSelectChip(
                      key: ValueKey(person.id),
                      label: person.fullName.isEmpty
                          ? l10n.alertsUnknownPerson
                          : person.fullName,
                      selected: person.id == selected?.id,
                      onSelected: () => ref
                          .read(selectedElderlyIdProvider.notifier)
                          .select(person.id),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
