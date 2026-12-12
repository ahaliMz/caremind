/// Screens the assistant can open after a command such as "open my medicines".
enum AssistantDestination {
  memories,
  medicines,
  reminders,
  alerts,
  report,
  profile;

  /// The server's `navigate_to` value, or null for anything unknown.
  static AssistantDestination? fromServer(String? value) => switch (value) {
    'timeline' => memories,
    'medicines' => medicines,
    'reminders' => reminders,
    'alerts' => alerts,
    'report' => report,
    'profile' || 'medical_card' => profile,
    _ => null,
  };
}
