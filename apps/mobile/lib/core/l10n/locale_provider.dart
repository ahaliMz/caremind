import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../logger/app_logger.dart';

/// Where the chosen language is kept on the phone. Replaced in tests.
abstract interface class LocaleStorage {
  Future<String?> read();

  Future<void> write(String languageCode);
}

class SecureLocaleStorage implements LocaleStorage {
  const SecureLocaleStorage([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  // The key the app has always used, so an update keeps the language.
  static const _key = 'caremind_selected_locale';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String languageCode) =>
      _storage.write(key: _key, value: languageCode);
}

final localeStorageProvider = Provider<LocaleStorage>(
  (ref) => const SecureLocaleStorage(),
);

/// The app language code: Bangla by default (Decision Record), or English.
/// An app-level setting, so it stays on sign-out.
final localeProvider = NotifierProvider<LocaleController, String>(
  LocaleController.new,
);

class LocaleController extends Notifier<String> {
  static const bangla = 'bn';
  static const english = 'en';
  static const _supported = {bangla, english};

  @override
  String build() => bangla;

  LocaleStorage get _storage => ref.read(localeStorageProvider);

  /// The saved choice, read once at startup before the first frame.
  Future<void> restore() async {
    try {
      final saved = await _storage.read();
      if (saved != null && _supported.contains(saved)) state = saved;
    } on Exception catch (error) {
      AppLogger.warn('Saved language could not be read', error);
    }
  }

  Future<void> setLocale(String languageCode) async {
    if (!_supported.contains(languageCode) || languageCode == state) return;
    state = languageCode;
    try {
      await _storage.write(languageCode);
    } on Exception catch (error) {
      AppLogger.warn('Language could not be saved', error);
    }
  }

  Future<void> toggle() => setLocale(state == bangla ? english : bangla);
}

/// True while the app is in Bangla (for text produced outside widgets, such
/// as alarm notifications).
final isBanglaProvider = Provider<bool>(
  (ref) => ref.watch(localeProvider) == LocaleController.bangla,
);
