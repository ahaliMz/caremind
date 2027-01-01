import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../state/session_controller.dart';

/// "Log out?" confirmation. Signing out moves the app to the sign-in page
/// through the router's redirect. Shared by the caregiver's More tab and the
/// drawers.
class SignOutDialog extends ConsumerStatefulWidget {
  const SignOutDialog({super.key});

  @override
  ConsumerState<SignOutDialog> createState() => _SignOutDialogState();
}

class _SignOutDialogState extends ConsumerState<SignOutDialog> {
  bool _busy = false;

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() => _busy = true);
    await ref.read(sessionControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppDialogContent(
      icon: Iconsax.logout,
      title: l10n.signOutTitle,
      body: Text(l10n.signOutBody),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: _busy ? null : () => context.pop(),
        ),
        AppFilledButton(
          label: l10n.signOutConfirm,
          destructive: true,
          isLoading: _busy,
          onPressed: _signOut,
        ),
      ],
    );
  }
}
