import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/offline_store.dart';
import 'offline_assistant.dart';

/// The assistant work done on the phone itself: offline answers and scheduling
/// the alarms of medicines and reminders the server just saved.
abstract interface class OnDeviceAssistant {
  Future<Map<String, dynamic>> answerOffline(
    String text, {
    required bool isBn,
    String? imageBase64,
  });

  Future<void> applyServerActions(
    Map<String, dynamic> response, {
    required bool isBn,
    required bool scheduleOnDevice,
  });
}

final onDeviceAssistantProvider = Provider<OnDeviceAssistant>(
  (ref) => PhoneAssistant(OfflineAiAssistant(ref.watch(offlineStoreProvider))),
);

/// Offline answers from the phone's saved data, and the alarms of what the
/// server just saved.
class PhoneAssistant implements OnDeviceAssistant {
  const PhoneAssistant(this._offline);

  final OfflineAiAssistant _offline;

  @override
  Future<Map<String, dynamic>> answerOffline(
    String text, {
    required bool isBn,
    String? imageBase64,
  }) => _offline.handleQuery(text, isBn: isBn, imageBase64: imageBase64);

  @override
  Future<void> applyServerActions(
    Map<String, dynamic> response, {
    required bool isBn,
    required bool scheduleOnDevice,
  }) => OfflineAiAssistant.applyAiResponseActions(
    response,
    isBn: isBn,
    scheduleOnDevice: scheduleOnDevice,
  );
}
