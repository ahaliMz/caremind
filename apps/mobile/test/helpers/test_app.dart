import 'package:caremind/core/l10n/app_localizations.dart';
import 'package:caremind/core/l10n/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'chat_test_app.dart' show testTheme;

/// The phone sizes and text scales every screen must survive (CLAUDE.md 9A-G).
const testSizes = [Size(320, 568), Size(360, 640), Size(412, 915)];
const testScales = [0.85, 1.0, 1.3, 2.0];

/// A router app for tests, without the global text-scale clamp on purpose.
Widget routerTestApp({
  required GoRouter router,
  List<Override> overrides = const [],
  double textScale = 1.0,
  Locale locale = const Locale('bn'),
}) {
  return ProviderScope(
    overrides: [
      localeStorageProvider.overrideWithValue(MemoryLocaleStorage()),
      ...overrides,
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: testTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

/// Sets a phone-sized test window; reset after the test.
void useTestWindow(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
}

/// Keeps the chosen language in memory instead of secure storage.
class MemoryLocaleStorage implements LocaleStorage {
  String? saved;

  @override
  Future<String?> read() async => saved;

  @override
  Future<void> write(String languageCode) async => saved = languageCode;
}
