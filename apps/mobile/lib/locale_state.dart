import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'theme.dart';

class LocaleState extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _storageKey = 'caremind_selected_locale';

  String _locale = 'bn'; // Default to Bangla ('bn' or 'en')

  String get locale => _locale;
  bool get isBengali => _locale == 'bn';
  bool get isEnglish => _locale == 'en';

  Future<void> init() async {
    try {
      final saved = await _storage.read(key: _storageKey);
      if (saved == 'en' || saved == 'bn') {
        _locale = saved!;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setLocale(String lang) async {
    if (_locale == lang) return;
    _locale = lang;
    notifyListeners();
    try {
      await _storage.write(key: _storageKey, value: lang);
    } catch (_) {}
  }

  Future<void> toggleLocale() async {
    await setLocale(isBengali ? 'en' : 'bn');
  }
}

/// Extension on BuildContext for quick and reliable translations anywhere
extension TranslationHelper on BuildContext {
  LocaleState get localeState {
    try {
      return watch<LocaleState>();
    } catch (_) {
      return read<LocaleState>();
    }
  }

  bool get isBengali => localeState.isBengali;
  bool get isEnglish => localeState.isEnglish;
  bool get isBn => isBengali;
  bool get isEn => isEnglish;

  /// Returns bn if active language is Bengali, otherwise en
  String t(String bn, String en) {
    return isBengali ? bn : en;
  }
}

/// Interactive segmented language toggle pill for AppBar and headers
class LanguageToggle extends StatelessWidget {
  final bool expanded;

  const LanguageToggle({super.key, this.expanded = false});

  @override
  Widget build(BuildContext context) {
    final localeState = context.watch<LocaleState>();
    final isBn = localeState.isBengali;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bengali Option
          GestureDetector(
            onTap: () => localeState.setLocale('bn'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: expanded ? 12 : 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isBn ? AppTheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isBn
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        )
                      ]
                    : null,
              ),
              child: Text(
                expanded ? '🇧🇩 বাংলা' : 'বাং',
                style: TextStyle(
                  fontSize: expanded ? 13 : 11.5,
                  fontWeight: FontWeight.w700,
                  color: isBn ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          // English Option
          GestureDetector(
            onTap: () => localeState.setLocale('en'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: expanded ? 12 : 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: !isBn ? AppTheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: !isBn
                    ? [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        )
                      ]
                    : null,
              ),
              child: Text(
                expanded ? '🇬🇧 English' : 'EN',
                style: TextStyle(
                  fontSize: expanded ? 13 : 11.5,
                  fontWeight: FontWeight.w700,
                  color: !isBn ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
