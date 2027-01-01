import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/locale_provider.dart';
import '../core/logger/app_logger.dart';
import '../core/network/dio_client.dart';
import '../core/notifications/notification_service.dart';
import '../core/storage/offline_store.dart';
import '../core/storage/token_store.dart';
import '../features/alerts/presentation/state/alerts_controller.dart';
import '../features/ai_chat/presentation/state/chat_controller.dart';
import '../features/auth/presentation/state/session_controller.dart';
import '../features/medicines/presentation/state/medicines_providers.dart';
import '../features/memories/presentation/state/memories_providers.dart';
import '../features/reminders/presentation/state/reminders_providers.dart';
import 'app.dart';
import 'device_session_effects.dart';
import 'push_messaging.dart';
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

  late final ProviderContainer container;
  container = ProviderContainer(
    overrides: [
      sessionEffectsProvider.overrideWithValue(
        DeviceSessionEffects(OfflineStore()),
      ),
      // The server refused to refresh the session: sign out on this phone.
      sessionExpiredCallbackProvider.overrideWithValue(
        () => unawaited(
          container.read(sessionControllerProvider.notifier).sessionExpired(),
        ),
      ),
      onAssistantMutationProvider.overrideWithValue((action) {
        if (const {
          'medicine_added',
          'medicine_updated',
          'medicine_deleted',
          'medicine_taken',
          'medicine_skipped',
        }.contains(action)) {
          if (container.exists(todayDosesProvider)) {
            unawaited(container.read(todayDosesProvider.notifier).refresh());
          }
        } else if (const {
          'reminder_created',
          'reminder_updated',
          'reminder_cancelled',
        }.contains(action)) {
          if (container.exists(remindersProvider)) {
            unawaited(container.read(remindersProvider.notifier).refresh());
          }
        } else if (const {
          'memory_saved',
          'memory_updated',
          'memory_deleted',
        }.contains(action)) {
          if (container.exists(memoriesProvider)) {
            container.invalidate(memoriesProvider);
          }
        } else if (const {
          'sos_triggered',
          'alerts_acknowledged',
        }.contains(action)) {
          unawaited(
            container.read(alertsControllerProvider.notifier).refresh(),
          );
        }
      }),
      if (launchLocation != null)
        initialLocationProvider.overrideWithValue(launchLocation),
    ],
  );
  // The saved language before the first frame, so nothing flips on start.
  await container.read(localeProvider.notifier).restore();

  // Created once; it follows the session through the controller.
  final router = container.read(appRouterProvider);
  final push = FcmService()
    ..openLocation = router.go
    ..hasSession = (() async =>
        await container.read(tokenStoreProvider).accessToken() != null)
    ..tokenSender = ((token, deviceType) async {
      await container
          .read(dioProvider)
          .post<Object?>(
            '/alerts/device-token',
            data: {'fcm_token': token, 'device_type': deviceType},
          );
    })
    ..onSosPush = () =>
        unawaited(container.read(alertsControllerProvider.notifier).refresh());
  unawaited(push.init());
  unawaited(container.read(sessionControllerProvider.notifier).restore());

  runApp(
    UncontrolledProviderScope(container: container, child: const CareMindApp()),
  );
}
