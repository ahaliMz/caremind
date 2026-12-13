import 'package:caremind/core/l10n/l10n.dart';
import 'package:caremind/core/l10n/locale_provider.dart';
import 'package:caremind/core/widgets/app_language_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart' show MemoryLocaleStorage;

void main() {
  late MemoryLocaleStorage storage;
  late ProviderContainer container;

  setUp(() {
    storage = MemoryLocaleStorage();
    container = ProviderContainer(
      overrides: [localeStorageProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
  });

  LocaleController controller() => container.read(localeProvider.notifier);

  test('Bangla is the default', () {
    expect(container.read(localeProvider), 'bn');
    expect(container.read(isBanglaProvider), isTrue);
  });

  test('toggling switches between Bangla and English and is saved', () async {
    await controller().toggle();
    expect(container.read(localeProvider), 'en');
    expect(container.read(isBanglaProvider), isFalse);
    expect(storage.saved, 'en');

    await controller().toggle();
    expect(container.read(localeProvider), 'bn');
    expect(storage.saved, 'bn');
  });

  test('setLocale accepts only supported languages', () async {
    await controller().setLocale('en');
    expect(container.read(localeProvider), 'en');
    await controller().setLocale('fr');
    expect(container.read(localeProvider), 'en');
    await controller().setLocale('bn');
    expect(container.read(localeProvider), 'bn');
  });

  test('the saved choice is restored, unknown values ignored', () async {
    storage.saved = 'en';
    await controller().restore();
    expect(container.read(localeProvider), 'en');

    storage.saved = 'xx';
    await controller().restore();
    expect(container.read(localeProvider), 'en');
  });

  testWidgets('the language toggle switches the app text', (tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            locale: Locale(ref.watch(localeProvider)),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              appBar: AppBar(actions: const [AppLanguageToggle()]),
              body: Builder(
                builder: (context) =>
                    Text(context.l10n.profileTitle, key: const Key('title')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('আমার প্রোফাইল'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
    expect(container.read(localeProvider), 'en');

    await tester.tap(find.text('বাং'));
    await tester.pumpAndSettle();
    expect(find.text('আমার প্রোফাইল'), findsOneWidget);
    expect(container.read(localeProvider), 'bn');
  });
}
