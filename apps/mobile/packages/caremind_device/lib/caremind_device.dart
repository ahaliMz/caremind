import 'package:flutter/services.dart';

/// The phone's ring mode as set by the user (volume keys / quick settings).
enum RingerMode {
  /// Ringer on: sounds play.
  normal,

  /// Vibrate only.
  vibrate,

  /// Muted (no sound).
  silent,

  /// Could not be read (non-Android or platform error).
  unknown,
}

/// Small Android helper used by the SOS alarm.
///
/// It is a plugin (not a channel in `MainActivity`) so that it is also registered in
/// the headless engine that runs the FCM background handler when the app is closed.
class CaremindDevice {
  CaremindDevice._();

  static const MethodChannel _channel = MethodChannel('app.caremind/device');

  /// Reads the current ring mode. Never throws.
  static Future<RingerMode> ringerMode() async {
    try {
      final mode = await _channel.invokeMethod<int>('getRingerMode');
      switch (mode) {
        case 2:
          return RingerMode.normal;
        case 1:
          return RingerMode.vibrate;
        case 0:
          return RingerMode.silent;
      }
    } on PlatformException {
      return RingerMode.unknown;
    } on MissingPluginException {
      return RingerMode.unknown;
    }
    return RingerMode.unknown;
  }

  /// Starts a repeating alarm-type vibration (it is not muted by silent mode) that
  /// stops on [stopAlarmVibration] or after [timeout], whichever comes first.
  static Future<void> startAlarmVibration({
    List<int> patternMs = const [0, 800, 400, 800, 400, 1200, 600],
    Duration timeout = const Duration(minutes: 5),
  }) async {
    try {
      await _channel.invokeMethod<void>('startAlarmVibration', {
        'pattern': patternMs,
        'timeoutMs': timeout.inMilliseconds,
      });
    } on PlatformException {
      // Vibration is best effort; the notification itself is still shown.
    } on MissingPluginException {
      // Not available on this platform.
    }
  }

  /// Stops the vibration started by [startAlarmVibration]. Safe to call any time.
  static Future<void> stopAlarmVibration() async {
    try {
      await _channel.invokeMethod<void>('stopAlarmVibration');
    } on PlatformException {
      // Nothing to stop.
    } on MissingPluginException {
      // Not available on this platform.
    }
  }
}
