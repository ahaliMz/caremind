import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/navigation/app_paths.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_inline_message.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/profile_providers.dart';

/// An elderly person joins another care space with its family code
/// (`/elderly/profile/switch-space`).
class SwitchSpaceDialog extends ConsumerStatefulWidget {
  const SwitchSpaceDialog({super.key});

  @override
  ConsumerState<SwitchSpaceDialog> createState() => _SwitchSpaceDialogState();
}

class _SwitchSpaceDialogState extends ConsumerState<SwitchSpaceDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final l10n = context.l10n;
    final moved = await ref
        .read(careSpaceSwitcherProvider.notifier)
        .join(_code.text);
    if (!moved || !mounted) return;
    showAppSnackBar(context, l10n.switchSpaceDone);
    popOrGo(context, AppPaths.elderlyProfile);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(careSpaceSwitcherProvider);
    final message = switch (state) {
      (emptyCode: true, failure: _, saving: _) => l10n.switchSpaceEmpty,
      (failure: final f?, emptyCode: _, saving: _) => failureMessage(l10n, f),
      _ => null,
    };
    return AppDialogContent(
      title: l10n.switchSpaceTitle,
      icon: Iconsax.arrow_swap_horizontal,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.switchSpaceBody),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: _code,
            label: l10n.switchSpaceCode,
            hint: l10n.authResetFamilyCodeHint,
            icon: Iconsax.key,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _join(),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppInlineMessage(message: message),
          ],
        ],
      ),
      actions: [
        AppTextButton(
          label: l10n.cancel,
          onPressed: state.saving
              ? null
              : () => popOrGo(context, AppPaths.elderlyProfile),
        ),
        AppFilledButton(
          label: l10n.switchSpaceConfirm,
          isLoading: state.saving,
          onPressed: _join,
        ),
      ],
    );
  }
}
