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

  /// Language option, always written in Bangla
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBangla;

  /// Language option, always written in English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageToggleLabel;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Digital Memory & Care Assistant'**
  String get authTagline;

  /// No description provided for @authTabSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authTabSignIn;

  /// No description provided for @authTabSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authTabSignUp;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password to log in'**
  String get authWelcomeSubtitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@caremind.app'**
  String get authEmailHint;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authSignInButton;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get authCreateAccountLink;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInLink;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Provide the required information for your role'**
  String get authSignUpSubtitle;

  /// No description provided for @authRoleQuestion.
  ///
  /// In en, this message translates to:
  /// **'Select Your Account Role:'**
  String get authRoleQuestion;

  /// No description provided for @authRoleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get authRoleCaregiver;

  /// No description provided for @authRoleElderly.
  ///
  /// In en, this message translates to:
  /// **'Elderly'**
  String get authRoleElderly;

  /// No description provided for @authRoleCaregiverInfo.
  ///
  /// In en, this message translates to:
  /// **'As a Caregiver, you can monitor medications, memory confusion, and receive alerts.'**
  String get authRoleCaregiverInfo;

  /// No description provided for @authRoleElderlyInfo.
  ///
  /// In en, this message translates to:
  /// **'As an Elderly member, register with your family connect code to connect with your caregiver.'**
  String get authRoleElderlyInfo;

  /// No description provided for @authFirstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First Name *'**
  String get authFirstNameLabel;

  /// No description provided for @authFirstNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nira'**
  String get authFirstNameHint;

  /// No description provided for @authLastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get authLastNameLabel;

  /// No description provided for @authLastNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rahman'**
  String get authLastNameHint;

  /// No description provided for @authSignUpEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address *'**
  String get authSignUpEmailLabel;

  /// No description provided for @authSignUpEmailHint.
  ///
  /// In en, this message translates to:
  /// **'example@caremind.app'**
  String get authSignUpEmailHint;

  /// No description provided for @authSignUpPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password (min 6 characters) *'**
  String get authSignUpPasswordLabel;

  /// No description provided for @authCaregiverPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Phone Number (For Alerts) *'**
  String get authCaregiverPhoneLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'017XXXXXXXX'**
  String get authPhoneHint;

  /// No description provided for @authRelationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship to Elderly'**
  String get authRelationshipLabel;

  /// No description provided for @authRelationshipHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Son, Daughter, Grandchild, Nurse'**
  String get authRelationshipHint;

  /// No description provided for @authCareSpaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Care Space / Family Name'**
  String get authCareSpaceLabel;

  /// No description provided for @authCareSpaceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Rahman Family Care'**
  String get authCareSpaceHint;

  /// Care space name used when the caregiver leaves it empty
  ///
  /// In en, this message translates to:
  /// **'{name} Family'**
  String authDefaultCareSpaceName(String name);

  /// No description provided for @authAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age (Years) *'**
  String get authAgeLabel;

  /// No description provided for @authAgeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 72'**
  String get authAgeHint;

  /// No description provided for @authEmergencyContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Phone *'**
  String get authEmergencyContactLabel;

  /// No description provided for @authMedicalConditionLabel.
  ///
  /// In en, this message translates to:
  /// **'Memory or Health Condition'**
  String get authMedicalConditionLabel;

  /// No description provided for @authMedicalConditionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mild Memory Loss, Early Dementia'**
  String get authMedicalConditionHint;

  /// No description provided for @authFamilyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Family Connect Code *'**
  String get authFamilyCodeLabel;

  /// No description provided for @authFamilyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter invite code from Caregiver (e.g. CARE-7KQ2PM)'**
  String get authFamilyCodeHint;

  /// No description provided for @authSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Complete Registration'**
  String get authSignUpButton;

  /// No description provided for @authFooter.
  ///
  /// In en, this message translates to:
  /// **'CareMind v1.0 • BUBT Capstone Project'**
  String get authFooter;

  /// No description provided for @authErrorMissingCredentials.
  ///
  /// In en, this message translates to:
  /// **'Both email and password are required'**
  String get authErrorMissingCredentials;

  /// No description provided for @authErrorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. Please try again.'**
  String get authErrorWrongCredentials;

  /// No description provided for @authErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'Account temporarily locked due to multiple failed attempts (wait 15 min)'**
  String get authErrorLocked;

  /// No description provided for @authErrorDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Account is deactivated. Please contact admin.'**
  String get authErrorDeactivated;

  /// No description provided for @authErrorFirstName.
  ///
  /// In en, this message translates to:
  /// **'Please provide your first name'**
  String get authErrorFirstName;

  /// No description provided for @authErrorSignUpCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please provide both email and password'**
  String get authErrorSignUpCredentials;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email (e.g. name@example.com)'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorShortPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authErrorShortPassword;

  /// No description provided for @authErrorCaregiverPhone.
  ///
  /// In en, this message translates to:
  /// **'Caregiver phone number is required for emergency alerts'**
  String get authErrorCaregiverPhone;

  /// No description provided for @authErrorAge.
  ///
  /// In en, this message translates to:
  /// **'Age is required for Elderly registration'**
  String get authErrorAge;

  /// No description provided for @authErrorEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact phone number is required'**
  String get authErrorEmergencyContact;

  /// No description provided for @authErrorFamilyCode.
  ///
  /// In en, this message translates to:
  /// **'Family Connect Code is required for Elderly registration'**
  String get authErrorFamilyCode;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetTitle;

  /// No description provided for @authResetIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email address to receive an OTP or verify with phone & family code.'**
  String get authResetIntro;

  /// No description provided for @authResetCodeToEmail.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit verification code has been sent to your email.'**
  String get authResetCodeToEmail;

  /// No description provided for @authResetCodeToCaregiver.
  ///
  /// In en, this message translates to:
  /// **'A 6-digit code was sent to your caregiver app, or verify using your phone & family code.'**
  String get authResetCodeToCaregiver;

  /// No description provided for @authResetPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity using your registered phone number and Family Code (CARE-XXXXXX).'**
  String get authResetPhoneOnly;

  /// No description provided for @authResetUseCode.
  ///
  /// In en, this message translates to:
  /// **'OTP Code'**
  String get authResetUseCode;

  /// No description provided for @authResetUsePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone + Code'**
  String get authResetUsePhone;

  /// No description provided for @authResetCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-Digit OTP Code *'**
  String get authResetCodeLabel;

  /// No description provided for @authResetCodeHint.
  ///
  /// In en, this message translates to:
  /// **'123456'**
  String get authResetCodeHint;

  /// No description provided for @authResetPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Registered Phone *'**
  String get authResetPhoneLabel;

  /// No description provided for @authResetFamilyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Family Connect Code *'**
  String get authResetFamilyCodeLabel;

  /// No description provided for @authResetFamilyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'CARE-XXXXXX'**
  String get authResetFamilyCodeHint;

  /// No description provided for @authResetNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password (min 6 chars) *'**
  String get authResetNewPasswordLabel;

  /// No description provided for @authResetConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password *'**
  String get authResetConfirmPasswordLabel;

  /// No description provided for @authResetContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authResetContinue;

  /// No description provided for @authResetSubmit.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetSubmit;

  /// No description provided for @authResetInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get authResetInvalidEmail;

  /// No description provided for @authResetPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authResetPasswordMismatch;

  /// No description provided for @authResetMissingCode.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP code'**
  String get authResetMissingCode;

  /// No description provided for @authResetMissingPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter both phone number and family code'**
  String get authResetMissingPhone;

  /// No description provided for @authResetDone.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully! Please log in with your new password.'**
  String get authResetDone;

  /// Short Bangla option in the language toggle
  ///
  /// In en, this message translates to:
  /// **'বাং'**
  String get languageBanglaShort;

  /// Short English option in the language toggle
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageEnglishShort;

  /// No description provided for @authErrorRoleWithoutApp.
  ///
  /// In en, this message translates to:
  /// **'This type of account can\'t use the mobile app yet.'**
  String get authErrorRoleWithoutApp;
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
