import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/offline_ai_assistant.dart';

/// The assistant work done on the phone itself: offline answers and scheduling
/// the alarms of medicines and reminders the server just saved.
abstract interface class OnDeviceAssistant {
  Future<Map<String, dynamic>> answerOffline(String text, {required bool isBn});

  Future<void> applyServerActions(
    Map<String, dynamic> response, {
    required bool isBn,
    required bool scheduleOnDevice,
  });
}

final onDeviceAssistantProvider = Provider<OnDeviceAssistant>(
  (ref) => const LegacyOnDeviceAssistant(),
);

/// Uses the pre-migration offline assistant and alarm scheduling.
class LegacyOnDeviceAssistant implements OnDeviceAssistant {
  const LegacyOnDeviceAssistant();

  @override
  Future<Map<String, dynamic>> answerOffline(
    String text, {
    required bool isBn,
  }) => OfflineAiAssistant.handleQuery(text, isBn: isBn);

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
