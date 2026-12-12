import '../l10n/app_localizations.dart';
import 'failure.dart';

/// A short, friendly sentence for a failure. Technical details stay in the logs.
String failureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      OfflineFailure() => l10n.errorOffline,
      TimeoutFailure() => l10n.errorTimeout,
      UnauthorizedFailure() => l10n.errorSession,
      RequestFailure(:final message?) when message.trim().isNotEmpty =>
        serverText(message, l10n.localeName),
      _ => l10n.errorGeneric,
    };

final _bilingual = RegExp(r'^(.*\S)\s*\(([^()]*[A-Za-z][^()]*)\)\.?\s*$');
final _bengali = RegExp(r'[ঀ-৿]');

/// The server writes many messages as "বাংলা (English)"; this keeps the part in
/// the app's language. Any other text is returned unchanged.
String serverText(String message, String localeName) {
  final text = message.trim();
  final match = _bilingual.firstMatch(text);
  if (match == null) return text;
  final bengali = match.group(1) ?? '';
  final english = match.group(2) ?? '';
  if (!_bengali.hasMatch(bengali)) return text;
  return localeName.startsWith('en') ? english.trim() : bengali.trim();
}
