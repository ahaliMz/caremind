import 'package:firebase_messaging/firebase_messaging.dart';

import '../core/logger/app_logger.dart';
import '../features/auth/domain/session_effects.dart';
import '../features/alerts/data/device_sos_alarm.dart';
import 'push_messaging.dart';
import '../core/notifications/notification_service.dart';
import '../core/storage/offline_store.dart';

/// Push registration, alarms and offline data around a session on this phone.
class DeviceSessionEffects implements SessionEffects {
  const DeviceSessionEffects(this._store);

  final OfflineStore _store;

  @override
  Future<void> onSignedIn() => FcmService().syncDeviceToken();

  @override
  Future<void> onSignedOut() async {
    // The next person using this phone must never get this user's SOS or
    // medicine alerts, so the push token goes first.
    await FcmService().unregisterDevice();
    await NotificationService().cancelAll();
    DeviceSosAlarm.instance.stop();
    await _store.clearAll();
  }

  @override
  Future<void> onCareSpaceChanged() async {
    // Alarms of the old space must not ring; the new space's are scheduled
    // again when its medicines and reminders load.
    await NotificationService().cancelAll();
    await _store.clearAll();
  }

  @override
  Future<String?> pushToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } on Exception catch (error) {
      AppLogger.warn('Push token unavailable', error);
      return null;
    }
  }
}
