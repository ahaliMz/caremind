import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:caremind/theme.dart';
import 'package:caremind/config.dart';
import 'package:caremind/locale_state.dart';
import 'package:caremind/services/emergency_alarm_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('CareMind App Theme & Config Unit Tests', () {
    test('AppTheme defines healthcare primary and alert colors', () {
      expect(AppTheme.primary, const Color(0xFF0D9488));
      expect(AppTheme.dangerSOS, const Color(0xFFE11D48));
      expect(AppTheme.success, const Color(0xFF10B981));
    });

    test('AppConfig provides valid API base URL', () {
      final apiBase = AppConfig.apiBase;
      expect(apiBase.startsWith('http://') || apiBase.startsWith('https://'), isTrue);
      expect(apiBase.endsWith('/api'), isTrue);
    });

    test('AppTheme generates valid theme colors and background definitions', () {
      expect(AppTheme.bg, const Color(0xFFF8FAFC));
      expect(AppTheme.cardBg, Colors.white);
      expect(AppTheme.textDark, const Color(0xFF0F172A));
      expect(AppTheme.amber, const Color(0xFFF59E0B));
    });
  });

  group('CareMind LocaleState & Bilingual Translation Tests', () {
    test('LocaleState defaults to Bengali (bn)', () {
      final state = LocaleState();
      expect(state.locale, 'bn');
      expect(state.isBengali, isTrue);
      expect(state.isEnglish, isFalse);
    });

    test('LocaleState toggles between Bengali and English', () async {
      final state = LocaleState();
      await state.toggleLocale();
      expect(state.locale, 'en');
      expect(state.isBengali, isFalse);
      expect(state.isEnglish, isTrue);

      await state.toggleLocale();
      expect(state.locale, 'bn');
      expect(state.isBengali, isTrue);
      expect(state.isEnglish, isFalse);
    });

    test('LocaleState setLocale updates correctly', () async {
      final state = LocaleState();
      await state.setLocale('en');
      expect(state.locale, 'en');
      await state.setLocale('bn');
      expect(state.locale, 'bn');
    });

    testWidgets('LanguageToggle widget renders and toggles dynamically',
        (tester) async {
      final state = LocaleState();

      await tester.pumpWidget(
        ChangeNotifierProvider<LocaleState>.value(
          value: state,
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(
                actions: const [
                  LanguageToggle(expanded: false),
                ],
              ),
              body: Builder(
                builder: (context) {
                  return Center(
                    child: Text(
                      context.t('স্বাগতম', 'Welcome'),
                      key: const Key('welcome_text'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Initially in Bengali
      expect(find.text('বাং'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('স্বাগতম'), findsOneWidget);
      expect(find.text('Welcome'), findsNothing);

      // Tap English toggle button 'EN'
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      // UI reactively updates to English
      expect(find.text('Welcome'), findsOneWidget);
      expect(find.text('স্বাগতম'), findsNothing);
      expect(state.isEnglish, isTrue);

      // Tap Bengali toggle button 'বাং'
      await tester.tap(find.text('বাং'));
      await tester.pumpAndSettle();

      // UI reactively returns to Bengali
      expect(find.text('স্বাগতম'), findsOneWidget);
      expect(find.text('Welcome'), findsNothing);
      expect(state.isBengali, isTrue);
    });
  });

  group('CareMind Emergency Alarm Service Tests', () {
    test('EmergencyAlarmService initializes as singleton with default inactive state', () {
      final service1 = EmergencyAlarmService();
      final service2 = EmergencyAlarmService();
      expect(identical(service1, service2), isTrue);
      expect(service1.isAlarmPlaying, isFalse);
      expect(service1.activeAlertId, isNull);
    });

    test('EmergencyAlarmService stopAlarm resets state correctly', () {
      final service = EmergencyAlarmService();
      service.stopAlarm();
      expect(service.isAlarmPlaying, isFalse);
      expect(service.activeAlertId, isNull);
    });
  });
}
