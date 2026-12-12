import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as legacy;

import '../auth_state.dart';
import '../core/logger/app_logger.dart';
import '../locale_state.dart';
import '../services/fcm_service.dart';
import '../services/notification_service.dart';
import 'app.dart';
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
  FcmService().init();

  // Pre-migration state objects, shared with the screens that still use provider.
  final auth = AuthState()..init();
  final locale = LocaleState()..init();
  // Created once; the router follows the session through refreshListenable.
  final router = createAppRouter(auth: auth);

  runApp(
    ProviderScope(
      overrides: [appRouterProvider.overrideWithValue(router)],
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
