import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_dialer.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/app_user.dart';
import '../../domain/care_space.dart';
import '../state/care_space_providers.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// An elderly person's profile, health details and people to call
/// (`/caregiver/more/elderly/:elderlyId`), with an edit button.
class ElderlyProfilePage extends ConsumerWidget {
  const ElderlyProfilePage({super.key, required this.elderlyId});

  final int elderlyId;

  static const _nationalEmergency = '999';

  static String careLevelLabel(AppLocalizations l10n, String level) =>
      switch (level) {
        'Independent' => l10n.careLevelIndependent,
        'Full Monitor' => l10n.careLevelFull,
        _ => l10n.careLevelReminders,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final people = ref.watch(elderlyListProvider);
    final person = people.valueOrNull?.value
        .where((e) => e.id == elderlyId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.elderlyProfileTitle),
        actions: [
          if (person != null)
            IconButton(
              tooltip: l10n.elderlyEditMedical,
              icon: const Icon(Iconsax.note_2),
              onPressed: () =>
                  context.push(AppPaths.caregiverElderlyMedicalEdit(elderlyId)),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: AppStateSwitcher(
            state: person != null ? ViewState.content : ViewState.of(people),
            child: switch (people) {
              _ when person != null => RevealScope(
                child: _Profile(person: person),
              ),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(elderlyListProvider),
              ),
              AsyncValue(hasValue: true) => AppEmptyView(
                icon: Iconsax.user_remove,
                message: l10n.elderlyNoneTitle,
              ),
              _ => const AppSkeleton(
                child: _Profile(
                  person: ElderlyMember(
                    id: 0,
                    firstName: 'Xxxxx',
                    lastName: 'Xxxxxxx',
                    age: 70,
                    medicalNotes: 'Xxxxxxx xxxxx xxxx',
                    bloodGroup: 'X+',
                    allergies: 'Xxxxxxx',
                  ),
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Profile extends ConsumerWidget {
  const _Profile({required this.person});

  final ElderlyMember person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = person;
    final space = ref.watch(careSpaceProvider).valueOrNull?.name ?? '';
    final caregivers = [
      for (final m
          in ref.watch(careMembersProvider).valueOrNull ?? const <CareMember>[])
        if (m.role == UserRole.caregiver && (m.phone?.isNotEmpty ?? false)) m,
    ];
    final name = p.fullName.isEmpty ? l10n.alertsUnknownPerson : p.fullName;
    final facts = [
      (l10n.elderlyCondition, p.medicalNotes),
      (l10n.elderlyBloodGroup, p.bloodGroup),
      (l10n.elderlyAllergies, p.allergies),
      (l10n.elderlyChronic, p.chronicConditions),
      (l10n.elderlyEmail, p.email ?? ''),
      (l10n.elderlyPhone, p.phone ?? ''),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: StaggeredReveal.wrapAll([
        Text(name, style: theme.textTheme.headlineSmall),
        Text(
          l10n.elderlySpaceLine(switch (p.age) {
            final age? => l10n.medicalCardYears(age),
            null => l10n.elderlyAgeUnknown,
          }, space.isEmpty ? l10n.membersSpaceFallback : space),
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          ElderlyProfilePage.careLevelLabel(l10n, p.careLevel),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.elderlyMedicalSection,
                  style: theme.textTheme.titleMedium,
                ),
                for (final (label, value) in facts)
                  if (value.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(label, style: theme.textTheme.labelMedium),
                    Text(value, style: theme.textTheme.bodyLarge),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.elderlyContactsSection,
                  style: theme.textTheme.titleMedium,
                ),
                if (p.phone case final phone? when phone.isNotEmpty)
                  _CallRow(name: l10n.elderlyContactSelf(name), phone: phone),
                for (final cg in caregivers)
                  _CallRow(
                    name: l10n.elderlyContactCaregiver(
                      cg.fullName.isEmpty ? l10n.roleCaregiver : cg.fullName,
                    ),
                    phone: cg.phone ?? '',
                  ),
                _CallRow(
                  name: l10n.nationalEmergency,
                  phone: ElderlyProfilePage._nationalEmergency,
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _CallRow extends StatelessWidget {
  const _CallRow({required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                Text(phone, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppOutlinedButton(
            label: context.l10n.alertsCall,
            icon: Iconsax.call,
            onPressed: () => dialPhone(phone),
          ),
        ],
      ),
    );
  }
}
