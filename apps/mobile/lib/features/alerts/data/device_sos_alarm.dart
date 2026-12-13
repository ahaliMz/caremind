import 'dart:async';

import 'package:caremind_device/caremind_device.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/notifications/notification_service.dart';
import '../domain/alert.dart';
import '../domain/alerts_repository.dart';

final sosAlarmProvider = Provider<SosAlarm>((ref) => DeviceSosAlarm.instance);

/// The SOS siren on this phone: an alarm-channel notification (it follows the
/// ring mode), a vibration loop, and showing over the lock screen.
class DeviceSosAlarm implements SosAlarm {
  DeviceSosAlarm._();

  /// One alarm for the whole app, so a push and the alert poll never ring twice.
  static final instance = DeviceSosAlarm._();

  static const _lockScreen = MethodChannel('app.caremind.caremind/lockscreen');
  static const _notificationId = 9991;
  static const _vibrationInterval = Duration(milliseconds: 600);

  final _acknowledged = <int>{};
  Timer? _vibration;
  int? _ringingFor;

  /// The SOS ringing now, or null.
  int? get ringingFor => _ringingFor;

  bool get isRinging => _ringingFor != null;

  @override
  bool isAcknowledged(int alertId) => _acknowledged.contains(alertId);

  @override
  void markAcknowledged(int alertId) {
    _acknowledged.add(alertId);
    stop();
  }

  @override
  void silence(int alertId) => markAcknowledged(alertId);

  @override
  Future<void> start(
    CareAlert alert, {
    required String title,
    required String body,
  }) async {
    if (isAcknowledged(alert.id) || _ringingFor == alert.id) return;
    _ringingFor = alert.id;
    await _setShowWhenLocked(true);
    try {
      await NotificationService().showEmergencyAlarmNotification(
        id: _notificationId,
        title: title,
        body: body,
        data: {
          'type': 'EMERGENCY_SOS_ALARM',
          'alert_id': alert.id,
          'patient_name': alert.patientName,
        },
      );
    } on Exception catch (error) {
      AppLogger.warn('SOS notification failed', error);
    }
    _vibration?.cancel();
    _vibration = Timer.periodic(
      _vibrationInterval,
      (_) => HapticFeedback.heavyImpact(),
    );
  }

  @override
  void stop() {
    _ringingFor = null;
    _vibration?.cancel();
    _vibration = null;
    unawaited(_setShowWhenLocked(false));
    // Stops the silent/vibrate-mode alarm vibration (no-op after the siren).
    CaremindDevice.stopAlarmVibration();
    unawaited(NotificationService().cancelNotification(_notificationId));
  }

  Future<void> _setShowWhenLocked(bool enabled) async {
    try {
      await _lockScreen.invokeMethod<void>('setShowWhenLocked', {
        'enabled': enabled,
      });
    } on Exception catch (error) {
      // Includes MissingPluginException where the channel does not exist.
      AppLogger.warn('Lock-screen mode unavailable', error);
    }
  }
}
