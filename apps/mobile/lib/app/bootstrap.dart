import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as legacy;

import '../api_client.dart';
import '../auth_state.dart';
import '../core/l10n/locale_provider.dart';
import '../core/logger/app_logger.dart';
import '../features/auth/presentation/state/session_controller.dart';
import '../locale_state.dart';
import '../services/fcm_service.dart';
import '../services/notification_service.dart';
import '../features/alerts/presentation/state/alerts_controller.dart';
import 'app.dart';
import 'device_session_effects.dart';
import 'router.dart';

/// Starts the app: error handlers, notifications, session, router, then the UI.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('Flutter error', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught error', error, stack);
    return true;
  };

  await NotificationService().init();
  // A tap on a notification that launched the app opens its target directly.
  final launchLocation = await FcmService().launchLocation();
  FcmService().init();

  // The language state is still the pre-migration LocaleState (see
  // localeStateProvider); one instance serves both state systems.
  final locale = LocaleState()..init();
  final container = ProviderContainer(
    overrides: [
      sessionEffectsProvider.overrideWithValue(const DeviceSessionEffects()),
      localeStateProvider.overrideWith((ref) => locale),
      if (launchLocation != null)
        initialLocationProvider.overrideWithValue(launchLocation),
    ],
  );
  final session = container.read(sessionControllerProvider.notifier);
  // The pre-migration HTTP client reports a refused token refresh here.
  ApiClient.onSessionExpired = () => unawaited(session.sessionExpired());
  FcmService().onSosPush = () =>
      unawaited(container.read(alertsControllerProvider.notifier).refresh());
  unawaited(session.restore());
  // Created once; it follows the session through the controller.
  container.read(appRouterProvider);

  // Shared with the screens that still use provider.
  final auth = AuthState(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: legacy.MultiProvider(
        providers: [
          legacy.ChangeNotifierProvider<AuthState>.value(value: auth),
          legacy.ChangeNotifierProvider<LocaleState>.value(value: locale),
        ],
        child: const CareMindApp(),
      ),
    ),
  );
}
