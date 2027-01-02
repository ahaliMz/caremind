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
      AssistantDestination.medicalCard => AppPaths.elderlyMedicalCard,
      AssistantDestination.calm => AppPaths.elderlyCalm,
      AssistantDestination.brain => AppPaths.elderlyBrain,
      AssistantDestination.sos => AppPaths.elderlySos,
      AssistantDestination.switchSpace => AppPaths.elderlyProfileSwitchSpace,
      AssistantDestination.alerts ||
      AssistantDestination.report ||
      AssistantDestination.members ||
      AssistantDestination.mood => null,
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
      AssistantDestination.profile ||
      AssistantDestination.switchSpace => AppPaths.caregiverProfile,
      AssistantDestination.medicalCard =>
        elderlyId != null
            ? AppPaths.caregiverMedicalCard(elderlyId)
            : AppPaths.caregiverProfile,
      AssistantDestination.members => AppPaths.caregiverMembers,
      AssistantDestination.mood => AppPaths.caregiverMood(elderlyId: elderlyId),
      AssistantDestination.calm ||
      AssistantDestination.brain ||
      AssistantDestination.sos => null,
    },
  };
}
