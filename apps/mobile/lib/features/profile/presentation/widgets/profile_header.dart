import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/domain/app_user.dart';
import '../../../auth/presentation/role_label.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../domain/my_profile.dart';

/// Who the person is: name, email, role and care space with its family code.
/// Elderly people can move to another care space from here.
class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key, required this.profile});

  final MyProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The saved name shows at once; the profile is only read on open.
    final user = ref.watch(currentUserProvider);
    final name =
        '${user?.firstName ?? profile.firstName} '
                '${user?.lastName ?? profile.lastName}'
            .trim();
    final code = profile.familyCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: AppSizes.avatarLg / 2,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              name,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text(
              profile.email,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              roleLabel(l10n, profile.role),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            if (profile.careSpaceName.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.profileSpaceLine(profile.careSpaceName),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (code.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.familyCodeTitle, style: theme.textTheme.labelMedium),
              SelectableText(
                code,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppOutlinedButton(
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
            ],
            if (profile.role == UserRole.elderly) ...[
              const SizedBox(height: AppSpacing.sm),
              AppTextButton(
                label: l10n.profileSwitchSpace,
                icon: Iconsax.arrow_swap_horizontal,
                onPressed: () =>
                    context.push(AppPaths.elderlyProfileSwitchSpace),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
