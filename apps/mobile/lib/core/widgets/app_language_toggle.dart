import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../l10n/locale_provider.dart';
import '../responsive/text_scale.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

/// Switches the app between Bangla and English. Each option is a full 48 dp
/// target and announces its selected state, so colour is not the only signal.
class AppLanguageToggle extends ConsumerWidget {
  const AppLanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final code = ref.watch(localeProvider);
    final locale = ref.read(localeProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: l10n.languageToggleLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: scheme.outlineVariant),
        ),
        // A fixed-size control: its labels follow text size only up to a limit.
        child: ClampedTextScale(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LanguageOption(
                label: l10n.languageBanglaShort,
                semanticsLabel: l10n.languageBangla,
                selected: code == LocaleController.bangla,
                onTap: () => locale.setLocale(LocaleController.bangla),
              ),
              _LanguageOption(
                label: l10n.languageEnglishShort,
                semanticsLabel: l10n.languageEnglish,
                selected: code == LocaleController.english,
                onTap: () => locale.setLocale(LocaleController.english),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: selected
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap();
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: AppSizes.minTouchTarget,
          ),
          child: Center(
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : AppMotion.fadeThroughIncomingFade,
              curve: AppMotion.curve,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: selected ? scheme.primary : null,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
