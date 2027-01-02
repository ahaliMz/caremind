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

  /// No description provided for @chatAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach photo'**
  String get chatAttachPhoto;

  /// No description provided for @chatTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get chatTakePhoto;

  /// No description provided for @chatChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chatChooseGallery;

  /// No description provided for @chatPhotoAttachedHint.
  ///
  /// In en, this message translates to:
  /// **'Photo attached (add caption & send)'**
  String get chatPhotoAttachedHint;

  /// No description provided for @chatRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get chatRemovePhoto;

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

  /// No description provided for @chatUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get chatUndo;

  /// No description provided for @chatPromptSummary.
  ///
  /// In en, this message translates to:
  /// **'What\'s today\'s summary?'**
  String get chatPromptSummary;

  /// No description provided for @chatPromptReport.
  ///
  /// In en, this message translates to:
  /// **'Show 7-day adherence report'**
  String get chatPromptReport;

  /// No description provided for @chatPromptCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Start daily check-in'**
  String get chatPromptCheckIn;

  /// No description provided for @chatCheckInGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello! How are you feeling today? Tap below to confirm a medicine or share your mood.'**
  String get chatCheckInGreeting;

  /// No description provided for @chatCheckInTaken.
  ///
  /// In en, this message translates to:
  /// **'I took my medicine'**
  String get chatCheckInTaken;

  /// No description provided for @chatCheckInMoodGood.
  ///
  /// In en, this message translates to:
  /// **'Feeling good today'**
  String get chatCheckInMoodGood;

  /// No description provided for @chatCheckInLater.
  ///
  /// In en, this message translates to:
  /// **'Show today\'s medicines'**
  String get chatCheckInLater;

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

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @alertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Alerts Center'**
  String get alertsTitle;

  /// No description provided for @alertsUnknownPerson.
  ///
  /// In en, this message translates to:
  /// **'Elderly member'**
  String get alertsUnknownPerson;

  /// No description provided for @alertsUnknownTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get alertsUnknownTopic;

  /// No description provided for @alertsUnknownMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get alertsUnknownMedicine;

  /// No description provided for @alertsOneDose.
  ///
  /// In en, this message translates to:
  /// **'1 dose'**
  String get alertsOneDose;

  /// No description provided for @alertsSosTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Help ({name})'**
  String alertsSosTitle(String name);

  /// No description provided for @alertsConfusionTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Confusion Alert: {topic}'**
  String alertsConfusionTitle(String topic);

  /// No description provided for @alertsMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed Dose: {medicine}'**
  String alertsMissedTitle(String medicine);

  /// No description provided for @alertsConfusionDetail.
  ///
  /// In en, this message translates to:
  /// **'Asked about the same topic {count} times in 24 hours. May indicate memory confusion.'**
  String alertsConfusionDetail(int count);

  /// No description provided for @alertsMissedDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} missed \"{medicine}\" ({dosage}).'**
  String alertsMissedDetail(String name, String medicine, String dosage);

  /// No description provided for @alertsStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active notification • Needs attention'**
  String get alertsStatusActive;

  /// No description provided for @alertsStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'This alert has been resolved'**
  String get alertsStatusResolved;

  /// No description provided for @alertsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get alertsCall;

  /// No description provided for @alertsAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge & Take Action'**
  String get alertsAcknowledge;

  /// No description provided for @alertsAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Alert acknowledged successfully'**
  String get alertsAcknowledged;

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All safe • No active alerts'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Instant alerts will appear here if an SOS is pressed or confusion is detected.'**
  String get alertsEmptyBody;

  /// No description provided for @alertsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This alert is no longer available.'**
  String get alertsNotFound;

  /// No description provided for @sosBadge.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY SOS ALARM'**
  String get sosBadge;

  /// No description provided for @sosBody.
  ///
  /// In en, this message translates to:
  /// **'Has triggered an emergency SOS! Please attend immediately or call the patient.'**
  String get sosBody;

  /// No description provided for @sosCall.
  ///
  /// In en, this message translates to:
  /// **'Call Patient ({phone})'**
  String sosCall(String phone);

  /// No description provided for @sosStop.
  ///
  /// In en, this message translates to:
  /// **'Stop Alarm & Acknowledge'**
  String get sosStop;

  /// No description provided for @sosLater.
  ///
  /// In en, this message translates to:
  /// **'Silence for now'**
  String get sosLater;

  /// No description provided for @sosNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'🚨 Emergency SOS Alert!'**
  String get sosNotificationTitle;

  /// No description provided for @sosNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{name} needs immediate assistance!'**
  String sosNotificationBody(String name);

  /// No description provided for @resetCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Reset Code'**
  String get resetCodeTitle;

  /// No description provided for @resetCodeBody.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to reset their password. Tell them this code (valid for 15 minutes):'**
  String resetCodeBody(String name);

  /// No description provided for @resetCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get resetCodeCopy;

  /// No description provided for @resetCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get resetCodeCopied;

  /// No description provided for @medicalCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Medical ID (ICE)'**
  String get medicalCardTitle;

  /// No description provided for @medicalCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In Case of Emergency (Immediate Access)'**
  String get medicalCardSubtitle;

  /// No description provided for @medicalCardYears.
  ///
  /// In en, this message translates to:
  /// **'{age} years'**
  String medicalCardYears(int age);

  /// No description provided for @medicalCardBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group {group}'**
  String medicalCardBloodGroup(String group);

  /// No description provided for @medicalCardAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies & Drug Precautions'**
  String get medicalCardAllergies;

  /// No description provided for @medicalCardConditions.
  ///
  /// In en, this message translates to:
  /// **'Chronic Conditions'**
  String get medicalCardConditions;

  /// No description provided for @medicalCardNotes.
  ///
  /// In en, this message translates to:
  /// **'Clinical Care Notes'**
  String get medicalCardNotes;

  /// No description provided for @medicalCardContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get medicalCardContacts;

  /// No description provided for @medicalCardFamilyContact.
  ///
  /// In en, this message translates to:
  /// **'Family Contact'**
  String get medicalCardFamilyContact;

  /// No description provided for @medicalCardDoctor.
  ///
  /// In en, this message translates to:
  /// **'Primary Doctor'**
  String get medicalCardDoctor;

  /// No description provided for @medicalCardDoctorName.
  ///
  /// In en, this message translates to:
  /// **'Dr. {name}'**
  String medicalCardDoctorName(String name);

  /// No description provided for @medicalCardNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No emergency contact configured. Set from Profile.'**
  String get medicalCardNoContacts;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get tabMedicine;

  /// No description provided for @tabMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get tabMemory;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String dashboardWelcome(String name);

  /// No description provided for @dashboardCaregiverFallback.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get dashboardCaregiverFallback;

  /// No description provided for @assistantTooltip.
  ///
  /// In en, this message translates to:
  /// **'Voice AI Assistant'**
  String get assistantTooltip;

  /// No description provided for @dashboardAlertsBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 emergency alert active!} other{{count} emergency alerts active!}}'**
  String dashboardAlertsBanner(int count);

  /// No description provided for @dashboardAlertsBannerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to review & take action'**
  String get dashboardAlertsBannerHint;

  /// No description provided for @dashboardAiFallback.
  ///
  /// In en, this message translates to:
  /// **'AI Engine running in fallback mode'**
  String get dashboardAiFallback;

  /// No description provided for @dashboardOffline.
  ///
  /// In en, this message translates to:
  /// **'Showing saved information. Pull down to try again.'**
  String get dashboardOffline;

  /// No description provided for @dashboardElderlyMember.
  ///
  /// In en, this message translates to:
  /// **'Elderly Member'**
  String get dashboardElderlyMember;

  /// No description provided for @dashboardFamilyCode.
  ///
  /// In en, this message translates to:
  /// **'Family code {code}, tap to copy'**
  String dashboardFamilyCode(String code);

  /// No description provided for @dashboardFamilyCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied code: {code}'**
  String dashboardFamilyCodeCopied(String code);

  /// No description provided for @dashboardMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Medical ID'**
  String get dashboardMedicalId;

  /// No description provided for @dashboardNoElderly.
  ///
  /// In en, this message translates to:
  /// **'No elderly member has joined yet. Share the family code so they can join.'**
  String get dashboardNoElderly;

  /// No description provided for @metricMedsTaken.
  ///
  /// In en, this message translates to:
  /// **'Meds Taken'**
  String get metricMedsTaken;

  /// No description provided for @metricMedsPending.
  ///
  /// In en, this message translates to:
  /// **'Meds Pending'**
  String get metricMedsPending;

  /// No description provided for @metricTodayDoses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s doses'**
  String get metricTodayDoses;

  /// No description provided for @metricMemories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get metricMemories;

  /// No description provided for @metricSavedMemories.
  ///
  /// In en, this message translates to:
  /// **'Saved memories'**
  String get metricSavedMemories;

  /// No description provided for @metricAlerts.
  ///
  /// In en, this message translates to:
  /// **'Active Alerts'**
  String get metricAlerts;

  /// No description provided for @metricNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get metricNeedsAttention;

  /// No description provided for @toolReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get toolReminders;

  /// No description provided for @toolReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get toolReport;

  /// No description provided for @toolAssistant.
  ///
  /// In en, this message translates to:
  /// **'Voice AI'**
  String get toolAssistant;

  /// No description provided for @toolTeam.
  ///
  /// In en, this message translates to:
  /// **'Team ({count})'**
  String toolTeam(int count);

  /// No description provided for @dailySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily AI Care Summary'**
  String get dailySummaryTitle;

  /// No description provided for @healthRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Health Reminders'**
  String get healthRemindersTitle;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @latestMemoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest Memories'**
  String get latestMemoriesTitle;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noMemoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No memories added yet.'**
  String get noMemoriesYet;

  /// No description provided for @medicineManagerTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Manager'**
  String get medicineManagerTitle;

  /// No description provided for @memoryBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Bank'**
  String get memoryBankTitle;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More Options'**
  String get moreTitle;

  /// No description provided for @moreCareSpaceFallback.
  ///
  /// In en, this message translates to:
  /// **'Family Care Space'**
  String get moreCareSpaceFallback;

  /// No description provided for @moreRoleLine.
  ///
  /// In en, this message translates to:
  /// **'{space} • Caregiver'**
  String moreRoleLine(String space);

  /// No description provided for @moreEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get moreEditProfile;

  /// No description provided for @moreSectionCare.
  ///
  /// In en, this message translates to:
  /// **'Care & Family'**
  String get moreSectionCare;

  /// No description provided for @moreElderlyProfile.
  ///
  /// In en, this message translates to:
  /// **'Elderly Profile'**
  String get moreElderlyProfile;

  /// No description provided for @moreElderlyProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Elderly health & profile details'**
  String get moreElderlyProfileSub;

  /// No description provided for @moreMembers.
  ///
  /// In en, this message translates to:
  /// **'Care Space Members'**
  String get moreMembers;

  /// No description provided for @moreMembersSub.
  ///
  /// In en, this message translates to:
  /// **'Family members and caregivers'**
  String get moreMembersSub;

  /// No description provided for @moreAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts Center'**
  String get moreAlerts;

  /// No description provided for @moreAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Missed medicines & urgent alerts'**
  String get moreAlertsSub;

  /// No description provided for @moreSectionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule & Reports'**
  String get moreSectionSchedule;

  /// No description provided for @moreReminders.
  ///
  /// In en, this message translates to:
  /// **'Health Reminders & Alarms'**
  String get moreReminders;

  /// No description provided for @moreRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'View, create & manage alarms'**
  String get moreRemindersSub;

  /// No description provided for @moreReport.
  ///
  /// In en, this message translates to:
  /// **'Clinical Adherence Report'**
  String get moreReport;

  /// No description provided for @moreReportSub.
  ///
  /// In en, this message translates to:
  /// **'Adherence history & summary'**
  String get moreReportSub;

  /// No description provided for @moreSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & Security'**
  String get moreSectionAccount;

  /// No description provided for @moreProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile & Change Password'**
  String get moreProfile;

  /// No description provided for @moreProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Personal info & security settings'**
  String get moreProfileSub;

  /// No description provided for @moreSignOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get moreSignOut;

  /// No description provided for @moreSignOutSub.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get moreSignOutSub;

  /// No description provided for @moreFooter.
  ///
  /// In en, this message translates to:
  /// **'CareMind • AI Powered Digital Care Assistant'**
  String get moreFooter;

  /// No description provided for @moreAlertsBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} active alerts'**
  String moreAlertsBadge(int count);

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Logout'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out from CareMind?'**
  String get signOutBody;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get signOutConfirm;

  /// No description provided for @medicinesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No medicines listed'**
  String get medicinesEmptyTitle;

  /// No description provided for @medicinesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to add prescribed medicines.'**
  String get medicinesEmptyBody;

  /// No description provided for @medicineNew.
  ///
  /// In en, this message translates to:
  /// **'New Medicine'**
  String get medicineNew;

  /// No description provided for @medicineAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Medicine'**
  String get medicineAddTitle;

  /// No description provided for @medicineEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Medicine'**
  String get medicineEditTitle;

  /// No description provided for @medicineWhoFor.
  ///
  /// In en, this message translates to:
  /// **'Who is this for?'**
  String get medicineWhoFor;

  /// No description provided for @medicineNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine Name'**
  String get medicineNameLabel;

  /// No description provided for @medicineNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Napa Extra, Seclo 20mg'**
  String get medicineNameHint;

  /// No description provided for @medicineDosageLabel.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get medicineDosageLabel;

  /// No description provided for @medicineDosageDefault.
  ///
  /// In en, this message translates to:
  /// **'1 tablet (after meal)'**
  String get medicineDosageDefault;

  /// No description provided for @medicineInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructions (Optional)'**
  String get medicineInstructionsLabel;

  /// No description provided for @medicineTimesLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule Times'**
  String get medicineTimesLabel;

  /// No description provided for @medicineAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add Time'**
  String get medicineAddTime;

  /// No description provided for @medicineChangeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time {time}'**
  String medicineChangeTime(String time);

  /// No description provided for @medicineRemoveTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time {time}'**
  String medicineRemoveTime(String time);

  /// No description provided for @medicineSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get medicineSave;

  /// No description provided for @medicineSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get medicineSaveChanges;

  /// No description provided for @medicineErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter medicine name'**
  String get medicineErrorName;

  /// No description provided for @medicineErrorPerson.
  ///
  /// In en, this message translates to:
  /// **'Choose who this medicine is for'**
  String get medicineErrorPerson;

  /// No description provided for @medicineSaved.
  ///
  /// In en, this message translates to:
  /// **'Medicine & schedule saved successfully'**
  String get medicineSaved;

  /// No description provided for @medicineSavedWithAlarm.
  ///
  /// In en, this message translates to:
  /// **'Medicine saved & alarm set.'**
  String get medicineSavedWithAlarm;

  /// No description provided for @medicineQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved offline — will sync when online.'**
  String get medicineQueued;

  /// No description provided for @medicineUpdated.
  ///
  /// In en, this message translates to:
  /// **'Medicine updated'**
  String get medicineUpdated;

  /// No description provided for @medicineDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Medicine?'**
  String get medicineDeleteTitle;

  /// No description provided for @medicineDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its schedules will be removed.'**
  String medicineDeleteBody(String name);

  /// No description provided for @medicineDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get medicineDelete;

  /// No description provided for @medicineDeleted.
  ///
  /// In en, this message translates to:
  /// **'Medicine removed'**
  String get medicineDeleted;

  /// No description provided for @medicineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get medicineEdit;

  /// No description provided for @medicineActions.
  ///
  /// In en, this message translates to:
  /// **'Edit / Delete'**
  String get medicineActions;

  /// No description provided for @medicineNoElderly.
  ///
  /// In en, this message translates to:
  /// **'Please connect an elderly member to your Care Space first'**
  String get medicineNoElderly;

  /// No description provided for @medicineNoDosage.
  ///
  /// In en, this message translates to:
  /// **'No dosage specified'**
  String get medicineNoDosage;

  /// No description provided for @medicineNotFound.
  ///
  /// In en, this message translates to:
  /// **'This medicine is no longer on the list.'**
  String get medicineNotFound;

  /// No description provided for @medicineOfflineChange.
  ///
  /// In en, this message translates to:
  /// **'Medicines can\'t be edited or deleted while offline.'**
  String get medicineOfflineChange;

  /// No description provided for @todayMedicinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Medicines'**
  String get todayMedicinesTitle;

  /// No description provided for @todayMedicinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No medicines scheduled for today'**
  String get todayMedicinesEmpty;

  /// No description provided for @offlineCachedBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: Showing cached data'**
  String get offlineCachedBanner;

  /// No description provided for @doseDosage.
  ///
  /// In en, this message translates to:
  /// **'Dose: {dosage}'**
  String doseDosage(String dosage);

  /// No description provided for @doseTime.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String doseTime(String time);

  /// No description provided for @doseStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get doseStatusPending;

  /// No description provided for @doseStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Pending Sync'**
  String get doseStatusWaiting;

  /// No description provided for @doseStatusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get doseStatusTaken;

  /// No description provided for @doseStatusTakenLate.
  ///
  /// In en, this message translates to:
  /// **'Taken late'**
  String get doseStatusTakenLate;

  /// No description provided for @doseStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get doseStatusSkipped;

  /// No description provided for @doseStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get doseStatusMissed;

  /// No description provided for @doseTake.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get doseTake;

  /// No description provided for @doseSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get doseSkip;

  /// No description provided for @doseTookLate.
  ///
  /// In en, this message translates to:
  /// **'Took it late'**
  String get doseTookLate;

  /// No description provided for @doseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get doseRecorded;

  /// No description provided for @doseRecordedOffline.
  ///
  /// In en, this message translates to:
  /// **'Noted on this phone. Your family will see it when the internet is back.'**
  String get doseRecordedOffline;

  /// No description provided for @doseNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Could not record. Please try again.'**
  String get doseNotRecorded;

  /// No description provided for @doseNotFound.
  ///
  /// In en, this message translates to:
  /// **'This dose is no longer on today\'s list.'**
  String get doseNotFound;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Health Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String remindersActive(int count);

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active reminders'**
  String get remindersEmpty;

  /// No description provided for @remindersEmptyCaregiver.
  ///
  /// In en, this message translates to:
  /// **'No reminders saved yet. Add one with the button below.'**
  String get remindersEmptyCaregiver;

  /// No description provided for @reminderNew.
  ///
  /// In en, this message translates to:
  /// **'New Reminder'**
  String get reminderNew;

  /// No description provided for @reminderAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Reminder'**
  String get reminderAddTitle;

  /// No description provided for @reminderEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Reminder'**
  String get reminderEditTitle;

  /// No description provided for @reminderFor.
  ///
  /// In en, this message translates to:
  /// **'Reminder For'**
  String get reminderFor;

  /// No description provided for @reminderEveryone.
  ///
  /// In en, this message translates to:
  /// **'All Elderly Members'**
  String get reminderEveryone;

  /// No description provided for @reminderTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder Title'**
  String get reminderTitleLabel;

  /// No description provided for @reminderTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to be reminded?'**
  String get reminderTitleHint;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time of Day'**
  String get reminderTimeLabel;

  /// No description provided for @reminderRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get reminderRepeatLabel;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once only'**
  String get repeatOnce;

  /// No description provided for @reminderSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Quick Suggestions'**
  String get reminderSuggestions;

  /// No description provided for @reminderSuggestBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Check blood pressure'**
  String get reminderSuggestBloodPressure;

  /// No description provided for @reminderSuggestSugar.
  ///
  /// In en, this message translates to:
  /// **'Insulin & blood sugar test'**
  String get reminderSuggestSugar;

  /// No description provided for @reminderSuggestWalk.
  ///
  /// In en, this message translates to:
  /// **'Afternoon light walk'**
  String get reminderSuggestWalk;

  /// No description provided for @reminderSuggestWater.
  ///
  /// In en, this message translates to:
  /// **'Drink enough water'**
  String get reminderSuggestWater;

  /// No description provided for @reminderSuggestCheckup.
  ///
  /// In en, this message translates to:
  /// **'Regular health checkup'**
  String get reminderSuggestCheckup;

  /// No description provided for @reminderSave.
  ///
  /// In en, this message translates to:
  /// **'Save Reminder'**
  String get reminderSave;

  /// No description provided for @reminderErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a reminder title'**
  String get reminderErrorTitle;

  /// No description provided for @reminderErrorPerson.
  ///
  /// In en, this message translates to:
  /// **'Choose who this reminder is for'**
  String get reminderErrorPerson;

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder scheduled & saved successfully!'**
  String get reminderSaved;

  /// No description provided for @reminderQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved offline — will sync when online.'**
  String get reminderQueued;

  /// No description provided for @reminderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reminder updated'**
  String get reminderUpdated;

  /// No description provided for @reminderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Reminder?'**
  String get reminderDeleteTitle;

  /// No description provided for @reminderDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\"?'**
  String reminderDeleteBody(String title);

  /// No description provided for @reminderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reminder removed'**
  String get reminderDeleted;

  /// No description provided for @reminderNotFound.
  ///
  /// In en, this message translates to:
  /// **'This reminder is no longer active.'**
  String get reminderNotFound;

  /// No description provided for @reminderOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: showing cached reminders'**
  String get reminderOfflineBanner;

  /// No description provided for @reminderDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for your reminder'**
  String get reminderDueTitle;

  /// No description provided for @reminderDueOk.
  ///
  /// In en, this message translates to:
  /// **'OK, got it'**
  String get reminderDueOk;

  /// No description provided for @memoryCategoryMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get memoryCategoryMedicine;

  /// No description provided for @memoryCategoryObjectLocation.
  ///
  /// In en, this message translates to:
  /// **'Object Location'**
  String get memoryCategoryObjectLocation;

  /// No description provided for @memoryCategoryDocumentLocation.
  ///
  /// In en, this message translates to:
  /// **'Document Location'**
  String get memoryCategoryDocumentLocation;

  /// No description provided for @memoryCategoryAppointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get memoryCategoryAppointment;

  /// No description provided for @memoryCategoryPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get memoryCategoryPerson;

  /// No description provided for @memoryCategoryInstruction.
  ///
  /// In en, this message translates to:
  /// **'Instruction'**
  String get memoryCategoryInstruction;

  /// No description provided for @memoryCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get memoryCategoryHealth;

  /// No description provided for @memoryCategoryFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get memoryCategoryFamily;

  /// No description provided for @memoryCategoryPersonalEvent.
  ///
  /// In en, this message translates to:
  /// **'Personal Event'**
  String get memoryCategoryPersonalEvent;

  /// No description provided for @memoryCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get memoryCategoryOther;

  /// No description provided for @memoryCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get memoryCategoryGeneral;

  /// No description provided for @memoryCategoryAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (AI Detect)'**
  String get memoryCategoryAuto;

  /// No description provided for @memoryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String memoryFilterAll(int count);

  /// No description provided for @memoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memories saved'**
  String get memoriesEmpty;

  /// No description provided for @memoriesEmptyCategory.
  ///
  /// In en, this message translates to:
  /// **'No memories in this category'**
  String get memoriesEmptyCategory;

  /// No description provided for @memoriesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Memories appear here when elderly speak or when you add them using the button below.'**
  String get memoriesEmptyBody;

  /// No description provided for @memoryFor.
  ///
  /// In en, this message translates to:
  /// **'For: {name}'**
  String memoryFor(String name);

  /// No description provided for @memoryByCaregiver.
  ///
  /// In en, this message translates to:
  /// **'By Caregiver'**
  String get memoryByCaregiver;

  /// No description provided for @memoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Memory'**
  String get memoryAdd;

  /// No description provided for @memoryAddForElderly.
  ///
  /// In en, this message translates to:
  /// **'Add Memory for Elderly'**
  String get memoryAddForElderly;

  /// No description provided for @memoryAddHint.
  ///
  /// In en, this message translates to:
  /// **'AI will recall this to help elderly'**
  String get memoryAddHint;

  /// No description provided for @memoryWhoFor.
  ///
  /// In en, this message translates to:
  /// **'Select Elderly Member'**
  String get memoryWhoFor;

  /// No description provided for @memoryEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone (Care Space)'**
  String get memoryEveryone;

  /// No description provided for @memoryCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get memoryCategoryLabel;

  /// No description provided for @memoryTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Memory Details'**
  String get memoryTextLabel;

  /// No description provided for @memoryTextHint.
  ///
  /// In en, this message translates to:
  /// **'Enter details (e.g. Glasses and keys are in the second drawer)'**
  String get memoryTextHint;

  /// No description provided for @memoryVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice Input'**
  String get memoryVoice;

  /// No description provided for @memoryVoiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get memoryVoiceStop;

  /// No description provided for @memoryVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available. Please type instead.'**
  String get memoryVoiceUnavailable;

  /// No description provided for @memoryCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get memoryCamera;

  /// No description provided for @memoryGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get memoryGallery;

  /// No description provided for @memoryRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get memoryRemovePhoto;

  /// No description provided for @memorySave.
  ///
  /// In en, this message translates to:
  /// **'Save to Memory Bank'**
  String get memorySave;

  /// No description provided for @memoryErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter text or attach a photo'**
  String get memoryErrorEmpty;

  /// No description provided for @memoryErrorPerson.
  ///
  /// In en, this message translates to:
  /// **'Choose who this memory is for'**
  String get memoryErrorPerson;

  /// No description provided for @memoryErrorOfflinePhoto.
  ///
  /// In en, this message translates to:
  /// **'A photo can\'t be saved offline. Remove it or try again when online.'**
  String get memoryErrorOfflinePhoto;

  /// No description provided for @memorySavedForElderly.
  ///
  /// In en, this message translates to:
  /// **'Memory saved for elderly!'**
  String get memorySavedForElderly;

  /// No description provided for @memorySaved.
  ///
  /// In en, this message translates to:
  /// **'Memory saved successfully!'**
  String get memorySaved;

  /// No description provided for @memoryQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved offline — will sync when online.'**
  String get memoryQueued;

  /// No description provided for @memoryPhotoOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved photo'**
  String get memoryPhotoOnly;

  /// No description provided for @memoryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Memory'**
  String get memoryEditTitle;

  /// No description provided for @memoryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Memory updated'**
  String get memoryUpdated;

  /// No description provided for @memoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete memory?'**
  String get memoryDeleteTitle;

  /// No description provided for @memoryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete this saved memory?'**
  String get memoryDeleteBody;

  /// No description provided for @memoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Memory deleted'**
  String get memoryDeleted;

  /// No description provided for @memoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'This memory is no longer available.'**
  String get memoryNotFound;

  /// No description provided for @memoryOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline mode: Showing cached memories'**
  String get memoryOfflineBanner;

  /// No description provided for @memoryOpenPhoto.
  ///
  /// In en, this message translates to:
  /// **'Open the photo'**
  String get memoryOpenPhoto;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Memories'**
  String get timelineTitle;

  /// No description provided for @timelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memories saved yet'**
  String get timelineEmpty;

  /// No description provided for @timelineWriteNew.
  ///
  /// In en, this message translates to:
  /// **'Write New Memory'**
  String get timelineWriteNew;

  /// No description provided for @loadMoreMemories.
  ///
  /// In en, this message translates to:
  /// **'Load More Memories'**
  String get loadMoreMemories;

  /// No description provided for @loadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more. Tap to try again.'**
  String get loadMoreFailed;

  /// No description provided for @recordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Memory'**
  String get recordTitle;

  /// No description provided for @recordQuestion.
  ///
  /// In en, this message translates to:
  /// **'What do you want to remember?'**
  String get recordQuestion;

  /// No description provided for @recordHint.
  ///
  /// In en, this message translates to:
  /// **'Speak or type... e.g., I put my glasses on the table.'**
  String get recordHint;

  /// No description provided for @recordExamples.
  ///
  /// In en, this message translates to:
  /// **'Suggested Examples:'**
  String get recordExamples;

  /// No description provided for @recordExampleGlasses.
  ///
  /// In en, this message translates to:
  /// **'I kept my glasses in the table drawer'**
  String get recordExampleGlasses;

  /// No description provided for @recordExampleKey.
  ///
  /// In en, this message translates to:
  /// **'Door key is on top of the wardrobe'**
  String get recordExampleKey;

  /// No description provided for @recordExampleWater.
  ///
  /// In en, this message translates to:
  /// **'Drank water after taking blood pressure medicine'**
  String get recordExampleWater;

  /// No description provided for @recordSave.
  ///
  /// In en, this message translates to:
  /// **'Save Memory'**
  String get recordSave;

  /// No description provided for @recordFromGallery.
  ///
  /// In en, this message translates to:
  /// **'From Gallery'**
  String get recordFromGallery;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Care Space Members'**
  String get membersTitle;

  /// No description provided for @membersSpaceFallback.
  ///
  /// In en, this message translates to:
  /// **'Our Care Space'**
  String get membersSpaceFallback;

  /// No description provided for @membersTotal.
  ///
  /// In en, this message translates to:
  /// **'Total active members: {count}'**
  String membersTotal(int count);

  /// No description provided for @familyCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Connect Code'**
  String get familyCodeTitle;

  /// No description provided for @familyCodeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get familyCodeCopy;

  /// No description provided for @familyCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'When a new member signs up, entering this code will instantly connect them to this Care Space.'**
  String get familyCodeHelp;

  /// No description provided for @memberUserFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get memberUserFallback;

  /// No description provided for @memberActive.
  ///
  /// In en, this message translates to:
  /// **'Active Member'**
  String get memberActive;

  /// No description provided for @roleElderly.
  ///
  /// In en, this message translates to:
  /// **'Elderly'**
  String get roleElderly;

  /// No description provided for @roleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get roleCaregiver;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @elderlyProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Elderly Profile'**
  String get elderlyProfileTitle;

  /// No description provided for @elderlyEditMedical.
  ///
  /// In en, this message translates to:
  /// **'Edit Medical Details'**
  String get elderlyEditMedical;

  /// No description provided for @elderlyAgeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Age not set'**
  String get elderlyAgeUnknown;

  /// No description provided for @elderlySpaceLine.
  ///
  /// In en, this message translates to:
  /// **'{age} • Space: {space}'**
  String elderlySpaceLine(String age, String space);

  /// No description provided for @careLevelIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent'**
  String get careLevelIndependent;

  /// No description provided for @careLevelReminders.
  ///
  /// In en, this message translates to:
  /// **'Regular Reminders Needed'**
  String get careLevelReminders;

  /// No description provided for @careLevelFull.
  ///
  /// In en, this message translates to:
  /// **'Full Monitor Needed'**
  String get careLevelFull;

  /// No description provided for @elderlyMedicalSection.
  ///
  /// In en, this message translates to:
  /// **'Medical & Health Condition'**
  String get elderlyMedicalSection;

  /// No description provided for @elderlyCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get elderlyCondition;

  /// No description provided for @elderlyBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood Group'**
  String get elderlyBloodGroup;

  /// No description provided for @elderlyAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get elderlyAllergies;

  /// No description provided for @elderlyChronic.
  ///
  /// In en, this message translates to:
  /// **'Chronic Conditions'**
  String get elderlyChronic;

  /// No description provided for @elderlyEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get elderlyEmail;

  /// No description provided for @elderlyPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get elderlyPhone;

  /// No description provided for @elderlyContactsSection.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get elderlyContactsSection;

  /// No description provided for @elderlyContactSelf.
  ///
  /// In en, this message translates to:
  /// **'{name} - Elderly'**
  String elderlyContactSelf(String name);

  /// No description provided for @elderlyContactCaregiver.
  ///
  /// In en, this message translates to:
  /// **'{name} - Caregiver'**
  String elderlyContactCaregiver(String name);

  /// No description provided for @nationalEmergency.
  ///
  /// In en, this message translates to:
  /// **'National Emergency Line'**
  String get nationalEmergency;

  /// No description provided for @elderlyNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No Elderly Member Connected Yet'**
  String get elderlyNoneTitle;

  /// No description provided for @medicalEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Medical Details'**
  String get medicalEditTitle;

  /// No description provided for @medicalEmergencyName.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact Name'**
  String get medicalEmergencyName;

  /// No description provided for @medicalEmergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency Phone'**
  String get medicalEmergencyPhone;

  /// No description provided for @medicalDoctorName.
  ///
  /// In en, this message translates to:
  /// **'Primary Doctor Name'**
  String get medicalDoctorName;

  /// No description provided for @medicalDoctorPhone.
  ///
  /// In en, this message translates to:
  /// **'Doctor Phone'**
  String get medicalDoctorPhone;

  /// No description provided for @medicalNotes.
  ///
  /// In en, this message translates to:
  /// **'Medical Notes'**
  String get medicalNotes;

  /// No description provided for @medicalSaved.
  ///
  /// In en, this message translates to:
  /// **'Medical profile updated.'**
  String get medicalSaved;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical Adherence Report'**
  String get reportTitle;

  /// No description provided for @reportChoosePerson.
  ///
  /// In en, this message translates to:
  /// **'Select Elderly Member'**
  String get reportChoosePerson;

  /// No description provided for @reportPdf.
  ///
  /// In en, this message translates to:
  /// **'Download Adherence PDF Report'**
  String get reportPdf;

  /// No description provided for @reportPdfOpened.
  ///
  /// In en, this message translates to:
  /// **'Clinical PDF report opened in browser'**
  String get reportPdfOpened;

  /// No description provided for @reportPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open PDF. Check network connection.'**
  String get reportPdfFailed;

  /// No description provided for @reportLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get reportLastWeek;

  /// No description provided for @reportScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'7-Day Adherence Score'**
  String get reportScoreTitle;

  /// No description provided for @reportRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}%'**
  String reportRate(int rate);

  /// No description provided for @reportExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent Adherence'**
  String get reportExcellent;

  /// No description provided for @reportModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate Compliance'**
  String get reportModerate;

  /// No description provided for @reportPoor.
  ///
  /// In en, this message translates to:
  /// **'Needs Urgent Attention'**
  String get reportPoor;

  /// No description provided for @reportDoneOf.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {total} scheduled doses administered'**
  String reportDoneOf(int taken, int total);

  /// No description provided for @reportScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get reportScheduled;

  /// No description provided for @reportOnTime.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get reportOnTime;

  /// No description provided for @reportLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get reportLate;

  /// No description provided for @reportMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get reportMissed;

  /// No description provided for @reportAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Clinical Observation'**
  String get reportAiTitle;

  /// No description provided for @reportSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety & Confusion Overview (7 Days)'**
  String get reportSafetyTitle;

  /// No description provided for @reportConfusion.
  ///
  /// In en, this message translates to:
  /// **'Confusion events'**
  String get reportConfusion;

  /// No description provided for @reportSos.
  ///
  /// In en, this message translates to:
  /// **'SOS Alerts'**
  String get reportSos;

  /// No description provided for @reportDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'7-Day Daily Adherence'**
  String get reportDailyTitle;

  /// No description provided for @reportDayLine.
  ///
  /// In en, this message translates to:
  /// **'{taken}/{total}'**
  String reportDayLine(int taken, int total);

  /// No description provided for @reportDaySemantics.
  ///
  /// In en, this message translates to:
  /// **'{day}: {taken} of {total} doses taken'**
  String reportDaySemantics(String day, int taken, int total);

  /// No description provided for @reportLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication Logs (Last 7 Days)'**
  String get reportLogsTitle;

  /// No description provided for @reportLogsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} doses'**
  String reportLogsCount(int count);

  /// No description provided for @reportLogsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No medicine logs found for the last 7 days'**
  String get reportLogsEmpty;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileTitle;

  /// No description provided for @profileSpaceLine.
  ///
  /// In en, this message translates to:
  /// **'Care space: {space}'**
  String profileSpaceLine(String space);

  /// No description provided for @profileSwitchSpace.
  ///
  /// In en, this message translates to:
  /// **'Change family code / caregiver'**
  String get profileSwitchSpace;

  /// No description provided for @profilePersonalSection.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get profilePersonalSection;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhoneLabel;

  /// No description provided for @profileEmailReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Email address (cannot be changed)'**
  String get profileEmailReadOnly;

  /// No description provided for @profileHealthSection.
  ///
  /// In en, this message translates to:
  /// **'Health & care level'**
  String get profileHealthSection;

  /// No description provided for @profileCareLevel.
  ///
  /// In en, this message translates to:
  /// **'Care level'**
  String get profileCareLevel;

  /// No description provided for @profileNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. mild memory loss, high blood pressure'**
  String get profileNotesHint;

  /// No description provided for @profileContactsSection.
  ///
  /// In en, this message translates to:
  /// **'Emergency & doctor contacts'**
  String get profileContactsSection;

  /// No description provided for @profilePasswordSection.
  ///
  /// In en, this message translates to:
  /// **'Change password (optional)'**
  String get profilePasswordSection;

  /// No description provided for @profilePasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Keep current password'**
  String get profilePasswordHide;

  /// No description provided for @profileCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPassword;

  /// No description provided for @profileNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password (at least 6 characters)'**
  String get profileNewPassword;

  /// No description provided for @profileConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get profileConfirmPassword;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileSaved;

  /// No description provided for @profileFirstNameMissing.
  ///
  /// In en, this message translates to:
  /// **'First name is required.'**
  String get profileFirstNameMissing;

  /// No description provided for @profilePasswordShort.
  ///
  /// In en, this message translates to:
  /// **'The new password must be at least 6 characters.'**
  String get profilePasswordShort;

  /// No description provided for @profilePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The new passwords do not match.'**
  String get profilePasswordMismatch;

  /// No description provided for @profileCurrentPasswordMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to change it.'**
  String get profileCurrentPasswordMissing;

  /// No description provided for @switchSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch care space'**
  String get switchSpaceTitle;

  /// No description provided for @switchSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the family connect code from your new caregiver to move to their care space. Your medicines and memories move with you.'**
  String get switchSpaceBody;

  /// No description provided for @switchSpaceCode.
  ///
  /// In en, this message translates to:
  /// **'New family code'**
  String get switchSpaceCode;

  /// No description provided for @switchSpaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Switch space'**
  String get switchSpaceConfirm;

  /// No description provided for @switchSpaceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter the family code.'**
  String get switchSpaceEmpty;

  /// No description provided for @switchSpaceDone.
  ///
  /// In en, this message translates to:
  /// **'You moved to the new care space.'**
  String get switchSpaceDone;

  /// No description provided for @homeQuickGlasses.
  ///
  /// In en, this message translates to:
  /// **'Glasses?'**
  String get homeQuickGlasses;

  /// No description provided for @homeQuickMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines?'**
  String get homeQuickMedicines;

  /// No description provided for @homeQuickHowAreYou.
  ///
  /// In en, this message translates to:
  /// **'How are you?'**
  String get homeQuickHowAreYou;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String homeGreetingMorning(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String homeGreetingAfternoon(String name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String homeGreetingEvening(String name);

  /// No description provided for @homeGreetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night, {name}'**
  String homeGreetingNight(String name);

  /// No description provided for @homeNameFallback.
  ///
  /// In en, this message translates to:
  /// **'dear member'**
  String get homeNameFallback;

  /// No description provided for @homeHelpPrompt.
  ///
  /// In en, this message translates to:
  /// **'How can I help you today?'**
  String get homeHelpPrompt;

  /// No description provided for @homeVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to CareMind'**
  String get homeVoiceTitle;

  /// No description provided for @homeVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone and ask anything'**
  String get homeVoiceHint;

  /// No description provided for @homeVoiceButton.
  ///
  /// In en, this message translates to:
  /// **'Tap and speak'**
  String get homeVoiceButton;

  /// No description provided for @homeOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get homeOpenChat;

  /// No description provided for @homeServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick services'**
  String get homeServicesTitle;

  /// No description provided for @homeServiceMedicines.
  ///
  /// In en, this message translates to:
  /// **'Today\'s medicines'**
  String get homeServiceMedicines;

  /// No description provided for @homeServiceMedicinesSub.
  ///
  /// In en, this message translates to:
  /// **'Take, edit and delete'**
  String get homeServiceMedicinesSub;

  /// No description provided for @homeServiceRecord.
  ///
  /// In en, this message translates to:
  /// **'Save a memory'**
  String get homeServiceRecord;

  /// No description provided for @homeServiceRecordSub.
  ///
  /// In en, this message translates to:
  /// **'A note or a photo'**
  String get homeServiceRecordSub;

  /// No description provided for @homeServiceTimeline.
  ///
  /// In en, this message translates to:
  /// **'Saved memories'**
  String get homeServiceTimeline;

  /// No description provided for @homeServiceTimelineSub.
  ///
  /// In en, this message translates to:
  /// **'View, edit and delete'**
  String get homeServiceTimelineSub;

  /// No description provided for @homeServiceMedicalCard.
  ///
  /// In en, this message translates to:
  /// **'Medical card'**
  String get homeServiceMedicalCard;

  /// No description provided for @homeServiceMedicalCardSub.
  ///
  /// In en, this message translates to:
  /// **'Blood group, allergies, contacts'**
  String get homeServiceMedicalCardSub;

  /// No description provided for @homeMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get homeMenuTooltip;

  /// No description provided for @homeMedicalCardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Emergency medical card'**
  String get homeMedicalCardTooltip;

  /// No description provided for @homeDrawerRole.
  ///
  /// In en, this message translates to:
  /// **'{name} (Elderly)'**
  String homeDrawerRole(String name);

  /// No description provided for @homeDrawerMedicalCardSub.
  ///
  /// In en, this message translates to:
  /// **'Blood group, allergies and contacts'**
  String get homeDrawerMedicalCardSub;

  /// No description provided for @homeDrawerProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Your details and password'**
  String get homeDrawerProfileSub;

  /// No description provided for @homeDrawerReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get homeDrawerReminders;

  /// No description provided for @homeDrawerRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'View, add and manage reminders'**
  String get homeDrawerRemindersSub;

  /// No description provided for @homeDrawerTimeline.
  ///
  /// In en, this message translates to:
  /// **'Memory timeline'**
  String get homeDrawerTimeline;

  /// No description provided for @homeDrawerSignOutSub.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get homeDrawerSignOutSub;

  /// No description provided for @nextDoseTitle.
  ///
  /// In en, this message translates to:
  /// **'Next medicine'**
  String get nextDoseTitle;

  /// No description provided for @nextDoseLine.
  ///
  /// In en, this message translates to:
  /// **'{name} ({time})'**
  String nextDoseLine(String name, String time);

  /// No description provided for @nextDoseTaken.
  ///
  /// In en, this message translates to:
  /// **'I took it'**
  String get nextDoseTaken;

  /// No description provided for @nextDoseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Medicine marked as taken. Stay well!'**
  String get nextDoseRecorded;

  /// No description provided for @nextDoseMissed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dose was not taken on time today.} other{{count} doses were not taken on time today.}} Ask your caregiver or doctor before taking a late dose.'**
  String nextDoseMissed(int count);

  /// No description provided for @nextDoseAllDone.
  ///
  /// In en, this message translates to:
  /// **'No medicines left for today. Stay healthy!'**
  String get nextDoseAllDone;

  /// No description provided for @nextDoseOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved medicines'**
  String get nextDoseOffline;

  /// No description provided for @upcomingRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily health reminders'**
  String get upcomingRemindersTitle;

  /// No description provided for @upcomingRemindersManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get upcomingRemindersManage;

  /// No description provided for @sosBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency help'**
  String get sosBannerTitle;

  /// No description provided for @sosBannerSub.
  ///
  /// In en, this message translates to:
  /// **'One touch sends an alert to your family and caregivers'**
  String get sosBannerSub;

  /// No description provided for @sosConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Need emergency help?'**
  String get sosConfirmTitle;

  /// No description provided for @sosConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Tapping yes alerts your family and caregivers at once.'**
  String get sosConfirmBody;

  /// No description provided for @sosSend.
  ///
  /// In en, this message translates to:
  /// **'Yes, send emergency alert'**
  String get sosSend;

  /// No description provided for @sosCallContact.
  ///
  /// In en, this message translates to:
  /// **'Call {name} directly'**
  String sosCallContact(String name);

  /// No description provided for @sosCancel.
  ///
  /// In en, this message translates to:
  /// **'No, cancel'**
  String get sosCancel;

  /// No description provided for @sosSent.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert sent to your family and caregivers!'**
  String get sosSent;

  /// No description provided for @sosSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency help'**
  String get sosSentTitle;

  /// No description provided for @sosFailedOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection, so the alert could not be sent. Call your caregiver directly.'**
  String get sosFailedOffline;

  /// No description provided for @sosFailed.
  ///
  /// In en, this message translates to:
  /// **'The alert could not be sent. Call your caregiver directly.'**
  String get sosFailed;

  /// No description provided for @sosCallEmergency.
  ///
  /// In en, this message translates to:
  /// **'Call 999'**
  String get sosCallEmergency;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'CareMind Admin'**
  String get adminTitle;

  /// No description provided for @adminTabUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminTabUsers;

  /// No description provided for @adminTabAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminTabAudit;

  /// No description provided for @adminTabTemplates.
  ///
  /// In en, this message translates to:
  /// **'Prompts'**
  String get adminTabTemplates;

  /// No description provided for @adminRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get adminRefresh;

  /// No description provided for @adminUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get adminUsersEmpty;

  /// No description provided for @adminSelf.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get adminSelf;

  /// No description provided for @adminActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminActive;

  /// No description provided for @adminInactive.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get adminInactive;

  /// No description provided for @adminUserEnabled.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s account is active.'**
  String adminUserEnabled(String name);

  /// No description provided for @adminUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s account is disabled.'**
  String adminUserDisabled(String name);

  /// No description provided for @adminStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'The account status could not be changed.'**
  String get adminStatusFailed;

  /// No description provided for @adminToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Account of {name} is active'**
  String adminToggleLabel(String name);

  /// No description provided for @adminAuditEmpty.
  ///
  /// In en, this message translates to:
  /// **'No audit log entries yet.'**
  String get adminAuditEmpty;

  /// No description provided for @adminAuditBy.
  ///
  /// In en, this message translates to:
  /// **'By {admin} • {target}'**
  String adminAuditBy(String admin, String target);

  /// No description provided for @adminAuditSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get adminAuditSystem;

  /// No description provided for @adminTemplatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No prompt templates.'**
  String get adminTemplatesEmpty;

  /// No description provided for @adminTemplateEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit template'**
  String get adminTemplateEdit;

  /// No description provided for @adminTemplateText.
  ///
  /// In en, this message translates to:
  /// **'Template text'**
  String get adminTemplateText;

  /// No description provided for @adminTemplateEmpty.
  ///
  /// In en, this message translates to:
  /// **'The template text cannot be empty.'**
  String get adminTemplateEmpty;

  /// No description provided for @adminTemplateSave.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get adminTemplateSave;

  /// No description provided for @adminTemplateSaved.
  ///
  /// In en, this message translates to:
  /// **'Template updated.'**
  String get adminTemplateSaved;

  /// No description provided for @adminDrawerRole.
  ///
  /// In en, this message translates to:
  /// **'{name} - Admin'**
  String adminDrawerRole(String name);

  /// No description provided for @adminDrawerSignOutSub.
  ///
  /// In en, this message translates to:
  /// **'Sign out of the admin session'**
  String get adminDrawerSignOutSub;

  /// No description provided for @brainTitle.
  ///
  /// In en, this message translates to:
  /// **'Brain exercises'**
  String get brainTitle;

  /// No description provided for @brainEntryBody.
  ///
  /// In en, this message translates to:
  /// **'A few easy questions with pictures, numbers and days. Take all the time you need.'**
  String get brainEntryBody;

  /// No description provided for @brainStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get brainStart;

  /// No description provided for @brainIntro.
  ///
  /// In en, this message translates to:
  /// **'Five easy questions. There is no hurry, take your time.'**
  String get brainIntro;

  /// No description provided for @brainProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {index} of {total}'**
  String brainProgress(int index, int total);

  /// No description provided for @brainAskOdd.
  ///
  /// In en, this message translates to:
  /// **'Which one is different from the others?'**
  String get brainAskOdd;

  /// No description provided for @brainLook.
  ///
  /// In en, this message translates to:
  /// **'Look at these and remember them'**
  String get brainLook;

  /// No description provided for @brainLooked.
  ///
  /// In en, this message translates to:
  /// **'I have looked'**
  String get brainLooked;

  /// No description provided for @brainAskRemember.
  ///
  /// In en, this message translates to:
  /// **'Which of these did you just see?'**
  String get brainAskRemember;

  /// No description provided for @brainAskSum.
  ///
  /// In en, this message translates to:
  /// **'How much is {a} + {b}?'**
  String brainAskSum(int a, int b);

  /// No description provided for @brainAskNextDay.
  ///
  /// In en, this message translates to:
  /// **'Which day comes after {day}?'**
  String brainAskNextDay(String day);

  /// No description provided for @brainRight.
  ///
  /// In en, this message translates to:
  /// **'Well done! That is right.'**
  String get brainRight;

  /// No description provided for @brainTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not this one. Take another look.'**
  String get brainTryAgain;

  /// No description provided for @brainNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get brainNext;

  /// No description provided for @brainFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get brainFinish;

  /// No description provided for @brainDone.
  ///
  /// In en, this message translates to:
  /// **'Lovely! You finished {count} questions.'**
  String brainDone(int count);

  /// No description provided for @brainAgain.
  ///
  /// In en, this message translates to:
  /// **'Do it again'**
  String get brainAgain;

  /// No description provided for @brainHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get brainHome;

  /// No description provided for @brainApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get brainApple;

  /// No description provided for @brainBanana.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get brainBanana;

  /// No description provided for @brainMango.
  ///
  /// In en, this message translates to:
  /// **'Mango'**
  String get brainMango;

  /// No description provided for @brainGrapes.
  ///
  /// In en, this message translates to:
  /// **'Grapes'**
  String get brainGrapes;

  /// No description provided for @brainCow.
  ///
  /// In en, this message translates to:
  /// **'Cow'**
  String get brainCow;

  /// No description provided for @brainCat.
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get brainCat;

  /// No description provided for @brainHen.
  ///
  /// In en, this message translates to:
  /// **'Hen'**
  String get brainHen;

  /// No description provided for @brainFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get brainFish;

  /// No description provided for @brainBus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get brainBus;

  /// No description provided for @brainBicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get brainBicycle;

  /// No description provided for @brainTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get brainTrain;

  /// No description provided for @brainBoat.
  ///
  /// In en, this message translates to:
  /// **'Boat'**
  String get brainBoat;

  /// No description provided for @activitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activitiesTitle;

  /// No description provided for @activitiesStories.
  ///
  /// In en, this message translates to:
  /// **'Stories from the old days'**
  String get activitiesStories;

  /// No description provided for @activitiesCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm space'**
  String get activitiesCalm;

  /// No description provided for @activitiesDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On 1 day} other{On {count} days}}'**
  String activitiesDays(int count);

  /// No description provided for @activitiesNone.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get activitiesNone;

  /// No description provided for @activitiesBrainScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} right at the first try'**
  String activitiesBrainScore(int correct, int total);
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
