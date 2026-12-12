import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'CareMind'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goHome;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or is no longer available.'**
  String get notFoundMessage;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your connection.'**
  String get errorOffline;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorSession.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorSession;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'CareMind AI'**
  String get chatTitle;

  /// No description provided for @chatStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Assistant is ready'**
  String get chatStatusReady;

  /// No description provided for @chatStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the assistant'**
  String get chatStatusConnecting;

  /// No description provided for @chatReadAloudOn.
  ///
  /// In en, this message translates to:
  /// **'Reading answers aloud: on'**
  String get chatReadAloudOn;

  /// No description provided for @chatReadAloudOff.
  ///
  /// In en, this message translates to:
  /// **'Reading answers aloud: off'**
  String get chatReadAloudOff;

  /// No description provided for @chatSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search the chat'**
  String get chatSearchTooltip;

  /// No description provided for @chatNewTooltip.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get chatNewTooltip;

  /// No description provided for @chatWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'How can I help you?'**
  String get chatWelcomeTitle;

  /// No description provided for @chatWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything, or just talk with me. I\'m here with you.'**
  String get chatWelcomeSubtitle;

  /// No description provided for @chatPromptGlasses.
  ///
  /// In en, this message translates to:
  /// **'Where are my glasses?'**
  String get chatPromptGlasses;

  /// No description provided for @chatPromptTodayMedicine.
  ///
  /// In en, this message translates to:
  /// **'Which medicines today?'**
  String get chatPromptTodayMedicine;

  /// No description provided for @chatPromptSaveMemory.
  ///
  /// In en, this message translates to:
  /// **'I want to save a memory'**
  String get chatPromptSaveMemory;

  /// No description provided for @chatPromptHowAreYou.
  ///
  /// In en, this message translates to:
  /// **'How are you?'**
  String get chatPromptHowAreYou;

  /// No description provided for @chatPromptSetMedicine.
  ///
  /// In en, this message translates to:
  /// **'Set Napa 500mg at 9 AM'**
  String get chatPromptSetMedicine;

  /// No description provided for @chatPromptMedicineStatus.
  ///
  /// In en, this message translates to:
  /// **'What\'s today\'s medicine status?'**
  String get chatPromptMedicineStatus;

  /// No description provided for @chatPromptWalkReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind to walk at 5 PM'**
  String get chatPromptWalkReminder;

  /// No description provided for @chatComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Type, or tap the mic and speak…'**
  String get chatComposerHint;

  /// No description provided for @chatComposerListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… please speak'**
  String get chatComposerListening;

  /// No description provided for @chatMicStart.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get chatMicStart;

  /// No description provided for @chatMicStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get chatMicStop;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatHandsFree.
  ///
  /// In en, this message translates to:
  /// **'Conversation mode'**
  String get chatHandsFree;

  /// No description provided for @chatHandsFreeHint.
  ///
  /// In en, this message translates to:
  /// **'After each answer is read aloud, the mic opens again by itself.'**
  String get chatHandsFreeHint;

  /// No description provided for @chatThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get chatThinking;

  /// No description provided for @chatReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get chatReadAloud;

  /// No description provided for @chatStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get chatStopReading;

  /// No description provided for @chatOfflineAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answered offline'**
  String get chatOfflineAnswer;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send this message.'**
  String get chatSendFailed;

  /// No description provided for @chatEarlierFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load earlier messages.'**
  String get chatEarlierFailed;

  /// No description provided for @chatHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the conversation.'**
  String get chatHistoryFailed;

  /// No description provided for @chatViewMedicine.
  ///
  /// In en, this message translates to:
  /// **'View medicines'**
  String get chatViewMedicine;

  /// No description provided for @chatReminderSet.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {title} at {time}'**
  String chatReminderSet(String title, String time);

  /// No description provided for @chatViewMemories.
  ///
  /// In en, this message translates to:
  /// **'View memories'**
  String get chatViewMemories;

  /// No description provided for @chatCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String chatCall(String name);

  /// No description provided for @chatOpenPhoto.
  ///
  /// In en, this message translates to:
  /// **'Open the photo'**
  String get chatOpenPhoto;

  /// No description provided for @chatMicPermission.
  ///
  /// In en, this message translates to:
  /// **'The microphone permission is needed to talk. You can still type your question.'**
  String get chatMicPermission;

  /// No description provided for @chatSpeechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input isn\'t available on this phone. Please type instead.'**
  String get chatSpeechUnavailable;

  /// No description provided for @chatMessageOptions.
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get chatMessageOptions;

  /// No description provided for @chatNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new chat?'**
  String get chatNewTitle;

  /// No description provided for @chatNewBody.
  ///
  /// In en, this message translates to:
  /// **'This conversation will be cleared. Saved memories, medicines and reminders stay as they are.'**
  String get chatNewBody;

  /// No description provided for @chatNewConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start new'**
  String get chatNewConfirm;

  /// No description provided for @chatNewFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear the chat. Please try again.'**
  String get chatNewFailed;

  /// No description provided for @chatSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your conversations'**
  String get chatSearchHint;

  /// No description provided for @chatSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a word to search past conversations.'**
  String get chatSearchEmpty;

  /// No description provided for @chatSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”.'**
  String chatSearchNoResults(String query);

  /// No description provided for @chatSearchYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatSearchYou;

  /// No description provided for @chatSearchAssistant.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get chatSearchAssistant;

  /// No description provided for @chatPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved photo'**
  String get chatPhotoTitle;

  /// No description provided for @chatPhotoMissing.
  ///
  /// In en, this message translates to:
  /// **'This photo is no longer available.'**
  String get chatPhotoMissing;

  /// No description provided for @chatMessageCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get chatMessageCopy;

  /// No description provided for @chatMessageCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get chatMessageCopied;

  /// No description provided for @chatMessageAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get chatMessageAskAgain;

  /// No description provided for @chatMessageMissing.
  ///
  /// In en, this message translates to:
  /// **'This message is no longer in the chat.'**
  String get chatMessageMissing;

  /// No description provided for @moodQuestion.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling today?'**
  String get moodQuestion;

  /// No description provided for @moodQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one. Your family will know how you are.'**
  String get moodQuestionHint;

  /// No description provided for @moodGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get moodGood;

  /// No description provided for @moodOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get moodOkay;

  /// No description provided for @moodLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get moodLow;

  /// No description provided for @moodToday.
  ///
  /// In en, this message translates to:
  /// **'Today you feel: {mood}'**
  String moodToday(String mood);

  /// No description provided for @moodChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get moodChange;

  /// No description provided for @moodSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your answer.'**
  String get moodSaveFailed;

  /// No description provided for @moodLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load today\'s mood.'**
  String get moodLoadFailed;

  /// No description provided for @moodCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String moodCall(String name);

  /// No description provided for @moodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get moodTitle;

  /// No description provided for @moodWeekTab.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get moodWeekTab;

  /// No description provided for @moodMonthTab.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get moodMonthTab;

  /// No description provided for @moodNoData.
  ///
  /// In en, this message translates to:
  /// **'No mood check-ins in these days yet.'**
  String get moodNoData;

  /// No description provided for @moodLowStreak.
  ///
  /// In en, this message translates to:
  /// **'Low for {days} days in a row. Please call and check on them.'**
  String moodLowStreak(String days);

  /// No description provided for @moodDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String moodDays(String days);

  /// No description provided for @moodLatestNote.
  ///
  /// In en, this message translates to:
  /// **'In their words: “{note}”'**
  String moodLatestNote(String note);

  /// No description provided for @moodFromChat.
  ///
  /// In en, this message translates to:
  /// **'said to the assistant'**
  String get moodFromChat;

  /// No description provided for @moodNoEntry.
  ///
  /// In en, this message translates to:
  /// **'No check-in'**
  String get moodNoEntry;

  /// No description provided for @moodDayByDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get moodDayByDay;

  /// No description provided for @moodCellLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}: {mood}'**
  String moodCellLabel(String date, String mood);

  /// No description provided for @moodSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood, last 7 days'**
  String get moodSummaryTitle;

  /// No description provided for @moodSeeDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get moodSeeDetails;

  /// No description provided for @moodTodayNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked in today'**
  String get moodTodayNotYet;

  /// No description provided for @moodLegend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get moodLegend;

  /// No description provided for @calmTitle.
  ///
  /// In en, this message translates to:
  /// **'Calm space'**
  String get calmTitle;

  /// No description provided for @calmSafe.
  ///
  /// In en, this message translates to:
  /// **'You are safe.'**
  String get calmSafe;

  /// No description provided for @calmToday.
  ///
  /// In en, this message translates to:
  /// **'Today is {weekday}'**
  String calmToday(String weekday);

  /// No description provided for @calmNow.
  ///
  /// In en, this message translates to:
  /// **'It is {period}, {time}'**
  String calmNow(String period, String time);

  /// No description provided for @calmPeriodMorning.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get calmPeriodMorning;

  /// No description provided for @calmPeriodNoon.
  ///
  /// In en, this message translates to:
  /// **'midday'**
  String get calmPeriodNoon;

  /// No description provided for @calmPeriodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'afternoon'**
  String get calmPeriodAfternoon;

  /// No description provided for @calmPeriodEvening.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get calmPeriodEvening;

  /// No description provided for @calmPeriodNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get calmPeriodNight;

  /// No description provided for @calmFamilyNear.
  ///
  /// In en, this message translates to:
  /// **'People who care for you: {names}'**
  String calmFamilyNear(String names);

  /// No description provided for @calmGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}.'**
  String calmGreeting(String name);

  /// No description provided for @calmReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read this to me'**
  String get calmReadAloud;

  /// No description provided for @calmBreathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Slow breathing'**
  String get calmBreathingTitle;

  /// No description provided for @calmBreathingHint.
  ///
  /// In en, this message translates to:
  /// **'Breathe in for 4 seconds, hold for 4, breathe out slowly for 6. Five times, about a minute.'**
  String get calmBreathingHint;

  /// No description provided for @calmBreatheIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get calmBreatheIn;

  /// No description provided for @calmHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get calmHold;

  /// No description provided for @calmBreatheOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe out slowly'**
  String get calmBreatheOut;

  /// No description provided for @calmCycle.
  ///
  /// In en, this message translates to:
  /// **'Round {current} of {total}'**
  String calmCycle(String current, String total);

  /// No description provided for @calmStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get calmStart;

  /// No description provided for @calmStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get calmStop;

  /// No description provided for @calmAgain.
  ///
  /// In en, this message translates to:
  /// **'Do it again'**
  String get calmAgain;

  /// No description provided for @calmDone.
  ///
  /// In en, this message translates to:
  /// **'Well done. Breathing slowly calms the body. How do you feel now?'**
  String get calmDone;

  /// No description provided for @calmVoiceGuide.
  ///
  /// In en, this message translates to:
  /// **'Spoken guidance'**
  String get calmVoiceGuide;

  /// No description provided for @calmCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to someone'**
  String get calmCallTitle;

  /// No description provided for @calmCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String calmCall(String name);

  /// No description provided for @calmKindFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get calmKindFamily;

  /// No description provided for @calmKindEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get calmKindEmergency;

  /// No description provided for @calmKindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get calmKindDoctor;

  /// No description provided for @calmNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No phone numbers saved yet. Your family can add them in the app.'**
  String get calmNoContacts;

  /// No description provided for @calmOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved contacts.'**
  String get calmOffline;

  /// No description provided for @calmEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Feeling restless?'**
  String get calmEntryTitle;

  /// No description provided for @calmEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Let\'s breathe slowly for a minute together, and look at today\'s day and date.'**
  String get calmEntryBody;

  /// No description provided for @calmEntryEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'The evening is here'**
  String get calmEntryEveningTitle;

  /// No description provided for @calmEntryEveningBody.
  ///
  /// In en, this message translates to:
  /// **'Feeling a little unsettled at the end of the day is normal. Let\'s breathe slowly together.'**
  String get calmEntryEveningBody;

  /// No description provided for @calmEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Calm down'**
  String get calmEntryButton;

  /// No description provided for @calmOpenBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing exercise'**
  String get calmOpenBreathing;

  /// No description provided for @chatPromptReminisce.
  ///
  /// In en, this message translates to:
  /// **'Let\'s talk about the old days'**
  String get chatPromptReminisce;

  /// No description provided for @reminisceEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories from the old days'**
  String get reminisceEntryTitle;

  /// No description provided for @reminisceEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Let\'s talk a little about your own memories and photos.'**
  String get reminisceEntryBody;

  /// No description provided for @reminisceEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Start talking'**
  String get reminisceEntryButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
