import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/responsive/text_scale.dart';
import '../core/l10n/locale_provider.dart';
import '../core/theme/app_theme.dart';
import 'offline_sync.dart';
import 'router.dart';

class CareMindApp extends ConsumerWidget {
  const CareMindApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final languageCode = ref.watch(localeProvider);
    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: Locale(languageCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The single global text-scale clamp (CLAUDE.md 9A-C).
      builder: (context, child) => OfflineSyncOnResume(
        child: GlobalTextScaleClamp(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
