import '../../../core/navigation/app_paths.dart';
import '../domain/assistant_destination.dart';
import 'state/chat_state.dart';

/// Where an assistant "open …" command leads for this chat, or null when the
/// screen does not exist for this role.
String? destinationPath(AssistantDestination destination, ChatScope scope) {
  final elderlyId = scope.elderlyId;
  return switch (scope.owner) {
    ChatOwner.elderly => switch (destination) {
      AssistantDestination.memories => AppPaths.elderlyTimeline,
      AssistantDestination.medicines => AppPaths.elderlyMedicines,
      AssistantDestination.reminders => AppPaths.elderlyReminders,
      AssistantDestination.profile => AppPaths.elderlyProfile,
      AssistantDestination.alerts || AssistantDestination.report => null,
    },
    ChatOwner.caregiver => switch (destination) {
      AssistantDestination.memories => AppPaths.caregiverMemories(
        elderlyId: elderlyId,
      ),
      AssistantDestination.medicines => AppPaths.caregiverMedicines(
        elderlyId: elderlyId,
      ),
      AssistantDestination.reminders => AppPaths.caregiverReminders(
        elderlyId: elderlyId,
      ),
      AssistantDestination.alerts => AppPaths.caregiverAlerts,
      AssistantDestination.report => AppPaths.caregiverReport(
        elderlyId: elderlyId,
      ),
      AssistantDestination.profile => AppPaths.caregiverProfile,
    },
  };
}
