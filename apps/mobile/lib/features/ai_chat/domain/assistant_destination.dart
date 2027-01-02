/// Screens the assistant can open after a command such as "open my medicines".
enum AssistantDestination {
  memories,
  medicines,
  reminders,
  alerts,
  report,
  profile,
  medicalCard,
  calm,
  brain,
  members,
  mood,
  sos,
  switchSpace;

  /// The server's `navigate_to` value, or null for anything unknown.
  static AssistantDestination? fromServer(String? value) => switch (value) {
    'timeline' => memories,
    'medicines' => medicines,
    'reminders' => reminders,
    'alerts' => alerts,
    'report' => report,
    'profile' => profile,
    'medical_card' => medicalCard,
    'calm' => calm,
    'brain' => brain,
    'members' => members,
    'mood' => mood,
    'sos' => sos,
    'switch_space' => switchSpace,
    _ => null,
  };
}
