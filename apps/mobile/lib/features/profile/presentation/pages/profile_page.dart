import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_language_toggle.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../state/profile_providers.dart';
import '../widgets/profile_form.dart';

/// The signed-in person's own profile (`/elderly/profile`,
/// `/caregiver/more/profile`, `/admin/profile`).
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(myProfileProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: const [
          AppLanguageToggle(),
          SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.contentMaxWidth,
            ),
            child: switch (profile) {
              // The form keeps what was typed while the profile reloads.
              AsyncValue(:final value?) => ProfileForm(profile: value),
              AsyncValue(:final error?) => AppErrorView(
                message: failureMessage(l10n, Failure.from(error)),
                onRetry: () => ref.invalidate(myProfileProvider),
              ),
              _ => const Center(child: CircularProgressIndicator.adaptive()),
            },
          ),
        ),
      ),
    );
  }
}
