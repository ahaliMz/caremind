import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_dialog_content.dart';
import '../../../../core/widgets/app_snackbar.dart';

/// A password-reset code an elderly person asked for, sent to the caregiver.
/// `/caregiver/home/alerts/reset-code?code=&name=`; the code is checked to be
/// six digits before it is shown.
class ResetCodeDialog extends StatelessWidget {
  const ResetCodeDialog({super.key, required this.code, required this.name});

  final String code;
  final String name;

  static final _sixDigits = RegExp(r'^\d{6}$');

  static bool isValidCode(String? code) =>
      code != null && _sixDigits.hasMatch(code);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final valid = isValidCode(code);
    return AppDialogContent(
      icon: Iconsax.key5,
      title: l10n.resetCodeTitle,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            valid
                ? l10n.resetCodeBody(
                    name.isEmpty ? l10n.alertsUnknownPerson : name,
                  )
                : l10n.alertsNotFound,
            style: theme.textTheme.bodyMedium,
          ),
          if (valid) ...[
            const SizedBox(height: AppSpacing.md),
            SelectableText(
              code,
              textAlign: TextAlign.center,
              style: theme.textTheme.displayMedium?.copyWith(
                letterSpacing: AppSpacing.xs,
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (valid)
          AppTextButton(
            label: l10n.resetCodeCopy,
            icon: Iconsax.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) {
                showAppSnackBar(context, l10n.resetCodeCopied);
              }
            },
          ),
        AppFilledButton(label: l10n.close, onPressed: () => context.pop()),
      ],
    );
  }
}
