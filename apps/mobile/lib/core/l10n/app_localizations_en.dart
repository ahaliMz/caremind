// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CareMind';

  @override
  String get loading => 'Loading…';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Try again';

  @override
  String get back => 'Back';

  @override
  String get goHome => 'Go to home';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage =>
      'This page doesn\'t exist or is no longer available.';

  @override
  String get errorOffline =>
      'No internet connection. Please check your connection.';

  @override
  String get errorTimeout => 'The server is taking too long. Please try again.';

  @override
  String get errorSession => 'Your session has ended. Please sign in again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get chatTitle => 'CareMind AI';

  @override
  String get chatStatusReady => 'Assistant is ready';

  @override
  String get chatStatusConnecting => 'Connecting to the assistant';

  @override
  String get chatReadAloudOn => 'Reading answers aloud: on';

  @override
  String get chatReadAloudOff => 'Reading answers aloud: off';

  @override
  String get chatSearchTooltip => 'Search the chat';

  @override
  String get chatNewTooltip => 'New chat';

  @override
  String get chatWelcomeTitle => 'How can I help you?';

  @override
  String get chatWelcomeSubtitle =>
      'Ask me anything, or just talk with me. I\'m here with you.';

  @override
  String get chatPromptGlasses => 'Where are my glasses?';

  @override
  String get chatPromptTodayMedicine => 'Which medicines today?';

  @override
  String get chatPromptSaveMemory => 'I want to save a memory';

  @override
  String get chatPromptHowAreYou => 'How are you?';

  @override
  String get chatPromptSetMedicine => 'Set Napa 500mg at 9 AM';

  @override
  String get chatPromptMedicineStatus => 'What\'s today\'s medicine status?';

  @override
  String get chatPromptWalkReminder => 'Remind to walk at 5 PM';

  @override
  String get chatComposerHint => 'Type, or tap the mic and speak…';

  @override
  String get chatComposerListening => 'Listening… please speak';

  @override
  String get chatMicStart => 'Speak';

  @override
  String get chatMicStop => 'Stop listening';

  @override
  String get chatSend => 'Send';

  @override
  String get chatHandsFree => 'Conversation mode';

  @override
  String get chatHandsFreeHint =>
      'After each answer is read aloud, the mic opens again by itself.';

  @override
  String get chatThinking => 'Thinking…';

  @override
  String get chatReadAloud => 'Read aloud';

  @override
  String get chatStopReading => 'Stop reading';

  @override
  String get chatOfflineAnswer => 'Answered offline';

  @override
  String get chatSendFailed => 'Couldn\'t send this message.';

  @override
  String get chatEarlierFailed => 'Couldn\'t load earlier messages.';

  @override
  String get chatHistoryFailed => 'Couldn\'t load the conversation.';

  @override
  String get chatViewMedicine => 'View medicines';

  @override
  String chatReminderSet(String title, String time) {
    return 'Reminder: $title at $time';
  }

  @override
  String get chatViewMemories => 'View memories';

  @override
  String chatCall(String name) {
    return 'Call $name';
  }

  @override
  String get chatOpenPhoto => 'Open the photo';

  @override
  String get chatMicPermission =>
      'The microphone permission is needed to talk. You can still type your question.';

  @override
  String get chatSpeechUnavailable =>
      'Voice input isn\'t available on this phone. Please type instead.';

  @override
  String get chatMessageOptions => 'Message options';

  @override
  String get chatNewTitle => 'Start a new chat?';

  @override
  String get chatNewBody =>
      'This conversation will be cleared. Saved memories, medicines and reminders stay as they are.';

  @override
  String get chatNewConfirm => 'Start new';

  @override
  String get chatNewFailed => 'Couldn\'t clear the chat. Please try again.';

  @override
  String get chatSearchHint => 'Search your conversations';

  @override
  String get chatSearchEmpty => 'Type a word to search past conversations.';

  @override
  String chatSearchNoResults(String query) {
    return 'Nothing found for “$query”.';
  }

  @override
  String get chatSearchYou => 'You';

  @override
  String get chatSearchAssistant => 'Assistant';

  @override
  String get chatPhotoTitle => 'Saved photo';

  @override
  String get chatPhotoMissing => 'This photo is no longer available.';

  @override
  String get chatMessageCopy => 'Copy text';

  @override
  String get chatMessageCopied => 'Copied';

  @override
  String get chatMessageAskAgain => 'Ask again';

  @override
  String get chatMessageMissing => 'This message is no longer in the chat.';
}
