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

  @override
  String get moodQuestion => 'How are you feeling today?';

  @override
  String get moodQuestionHint => 'Pick one. Your family will know how you are.';

  @override
  String get moodGood => 'Good';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodLow => 'Low';

  @override
  String moodToday(String mood) {
    return 'Today you feel: $mood';
  }

  @override
  String get moodChange => 'Change';

  @override
  String get moodSaveFailed => 'Couldn\'t save your answer.';

  @override
  String get moodLoadFailed => 'Couldn\'t load today\'s mood.';

  @override
  String moodCall(String name) {
    return 'Call $name';
  }

  @override
  String get moodTitle => 'Mood';

  @override
  String get moodWeekTab => '7 days';

  @override
  String get moodMonthTab => '30 days';

  @override
  String get moodNoData => 'No mood check-ins in these days yet.';

  @override
  String moodLowStreak(String days) {
    return 'Low for $days days in a row. Please call and check on them.';
  }

  @override
  String moodDays(String days) {
    return '$days days';
  }

  @override
  String moodLatestNote(String note) {
    return 'In their words: “$note”';
  }

  @override
  String get moodFromChat => 'said to the assistant';

  @override
  String get moodNoEntry => 'No check-in';

  @override
  String get moodDayByDay => 'Day by day';

  @override
  String moodCellLabel(String date, String mood) {
    return '$date: $mood';
  }

  @override
  String get moodSummaryTitle => 'Mood, last 7 days';

  @override
  String get moodSeeDetails => 'See details';

  @override
  String get moodTodayNotYet => 'Not checked in today';

  @override
  String get moodLegend => 'Legend';

  @override
  String get calmTitle => 'Calm space';

  @override
  String get calmSafe => 'You are safe.';

  @override
  String calmToday(String weekday) {
    return 'Today is $weekday';
  }

  @override
  String calmNow(String period, String time) {
    return 'It is $period, $time';
  }

  @override
  String get calmPeriodMorning => 'morning';

  @override
  String get calmPeriodNoon => 'midday';

  @override
  String get calmPeriodAfternoon => 'afternoon';

  @override
  String get calmPeriodEvening => 'evening';

  @override
  String get calmPeriodNight => 'night';

  @override
  String calmFamilyNear(String names) {
    return 'People who care for you: $names';
  }

  @override
  String calmGreeting(String name) {
    return 'Hello, $name.';
  }

  @override
  String get calmReadAloud => 'Read this to me';

  @override
  String get calmBreathingTitle => 'Slow breathing';

  @override
  String get calmBreathingHint =>
      'Breathe in for 4 seconds, hold for 4, breathe out slowly for 6. Five times, about a minute.';

  @override
  String get calmBreatheIn => 'Breathe in';

  @override
  String get calmHold => 'Hold';

  @override
  String get calmBreatheOut => 'Breathe out slowly';

  @override
  String calmCycle(String current, String total) {
    return 'Round $current of $total';
  }

  @override
  String get calmStart => 'Start';

  @override
  String get calmStop => 'Stop';

  @override
  String get calmAgain => 'Do it again';

  @override
  String get calmDone =>
      'Well done. Breathing slowly calms the body. How do you feel now?';

  @override
  String get calmVoiceGuide => 'Spoken guidance';

  @override
  String get calmCallTitle => 'Talk to someone';

  @override
  String calmCall(String name) {
    return 'Call $name';
  }

  @override
  String get calmKindFamily => 'Family';

  @override
  String get calmKindEmergency => 'Emergency contact';

  @override
  String get calmKindDoctor => 'Doctor';

  @override
  String get calmNoContacts =>
      'No phone numbers saved yet. Your family can add them in the app.';

  @override
  String get calmOffline => 'Offline: showing saved contacts.';

  @override
  String get calmEntryTitle => 'Feeling restless?';

  @override
  String get calmEntryBody =>
      'Let\'s breathe slowly for a minute together, and look at today\'s day and date.';

  @override
  String get calmEntryEveningTitle => 'The evening is here';

  @override
  String get calmEntryEveningBody =>
      'Feeling a little unsettled at the end of the day is normal. Let\'s breathe slowly together.';

  @override
  String get calmEntryButton => 'Calm down';

  @override
  String get calmOpenBreathing => 'Breathing exercise';

  @override
  String get chatPromptReminisce => 'Let\'s talk about the old days';

  @override
  String get reminisceEntryTitle => 'Stories from the old days';

  @override
  String get reminisceEntryBody =>
      'Let\'s talk a little about your own memories and photos.';

  @override
  String get reminisceEntryButton => 'Start talking';
}
