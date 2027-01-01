import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/animations/staggered_reveal.dart';
import '../../../../core/animations/state_switcher.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/role_label.dart';
import '../../domain/care_space.dart';
import '../state/care_space_providers.dart';
import '../../../../core/widgets/app_bar_title.dart';

/// The care space, its family code and its members (`/caregiver/more/members`).
class MembersPage extends ConsumerWidget {
  const MembersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = ref.watch(careMembersProvider);
    Future<void> refresh() async {
      ref
        ..invalidate(careSpaceProvider)
        ..invalidate(careMembersProvider);
      await ref.read(careMembersProvider.future);
    }

    return Scaffold(
      appBar: AppBar(title: AppBarTitle(l10n.membersTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppLayout.contentMaxWidth,
          ),
          child: AppStateSwitcher(
            state: ViewState.of(members),
            child: switch (members) {
              AsyncValue(valueOrNull: final value?) => RevealScope(
                child: RefreshIndicator.adaptive(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      StaggeredReveal(child: _SpaceCard(total: value.length)),
                      const SizedBox(height: AppSpacing.lg),
                      for (final m in value) ...[
                        StaggeredReveal(
                          key: ValueKey(m.id),
                          child: _MemberTile(member: m),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
              ),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(careMembersProvider),
              ),
              _ => AppSkeleton(
                child: ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      _MemberTile(
                        member: CareMember(
                          id: -1 - i,
                          role: UserRole.caregiver,
                          firstName: 'Xxxxx',
                          lastName: 'Xxxxxxx',
                          email: 'xxxxx@xxxxx.xxx',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _SpaceCard extends ConsumerWidget {
  const _SpaceCard({required this.total});

  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final space = ref.watch(careSpaceProvider).valueOrNull;
    final code = space?.familyCode ?? '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              (space?.name.isEmpty ?? true)
                  ? l10n.membersSpaceFallback
                  : space!.name,
              style: theme.textTheme.titleLarge,
            ),
            Text(l10n.membersTotal(total), style: theme.textTheme.bodyMedium),
            if (code.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.familyCodeTitle, style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              SelectableText(code, style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppOutlinedButton(
                  label: l10n.familyCodeCopy,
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
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.familyCodeHelp, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member});

  final CareMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = member.fullName.isEmpty
        ? l10n.memberUserFallback
        : member.fullName;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: Text(name.characters.first.toUpperCase()),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    member.email.isEmpty ? l10n.memberActive : member.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                roleLabel(l10n, member.role),
                textAlign: TextAlign.end,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
