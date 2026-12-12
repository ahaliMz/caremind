import '../l10n/app_localizations.dart';
import 'failure.dart';

/// A short, friendly sentence for a failure. Technical details stay in the logs.
String failureMessage(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      OfflineFailure() => l10n.errorOffline,
      TimeoutFailure() => l10n.errorTimeout,
      UnauthorizedFailure() => l10n.errorSession,
      RequestFailure(:final message?) when message.trim().isNotEmpty => message,
      _ => l10n.errorGeneric,
    };
