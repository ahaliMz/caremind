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
  String get chatAttachPhoto => 'Attach photo';

  @override
  String get chatTakePhoto => 'Take a photo';

  @override
  String get chatChooseGallery => 'Choose from gallery';

  @override
  String get chatPhotoAttachedHint => 'Photo attached (add caption & send)';

  @override
  String get chatRemovePhoto => 'Remove photo';

  @override
  String get chatMessageCopy => 'Copy text';

  @override
  String get chatMessageCopied => 'Copied';

  @override
  String get chatMessageAskAgain => 'Ask again';

  @override
  String get chatMessageMissing => 'This message is no longer in the chat.';

  @override
  String get chatUndo => 'Undo';

  @override
  String get chatPromptSummary => 'What\'s today\'s summary?';

  @override
  String get chatPromptReport => 'Show 7-day adherence report';

  @override
  String get chatPromptCheckIn => 'Start daily check-in';

  @override
  String get chatCheckInGreeting =>
      'Hello! How are you feeling today? Tap below to confirm a medicine or share your mood.';

  @override
  String get chatCheckInTaken => 'I took my medicine';

  @override
  String get chatCheckInMoodGood => 'Feeling good today';

  @override
  String get chatCheckInLater => 'Show today\'s medicines';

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

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageToggleLabel => 'App language';

  @override
  String get authTagline => 'Digital Memory & Care Assistant';

  @override
  String get authTabSignIn => 'Sign In';

  @override
  String get authTabSignUp => 'Sign Up';

  @override
  String get authWelcomeTitle => 'Welcome Back';

  @override
  String get authWelcomeSubtitle => 'Enter your email and password to log in';

  @override
  String get authEmailLabel => 'Email Address';

  @override
  String get authEmailHint => 'name@caremind.app';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authSignInButton => 'Log In';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authCreateAccountLink => 'Create New Account';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign In';

  @override
  String get authSignUpTitle => 'Create New Account';

  @override
  String get authSignUpSubtitle =>
      'Provide the required information for your role';

  @override
  String get authRoleQuestion => 'Select Your Account Role:';

  @override
  String get authRoleCaregiver => 'Caregiver';

  @override
  String get authRoleElderly => 'Elderly';

  @override
  String get authRoleCaregiverInfo =>
      'As a Caregiver, you can monitor medications, memory confusion, and receive alerts.';

  @override
  String get authRoleElderlyInfo =>
      'As an Elderly member, register with your family connect code to connect with your caregiver.';

  @override
  String get authFirstNameLabel => 'First Name *';

  @override
  String get authFirstNameHint => 'e.g. Nira';

  @override
  String get authLastNameLabel => 'Last Name';

  @override
  String get authLastNameHint => 'e.g. Rahman';

  @override
  String get authSignUpEmailLabel => 'Email Address *';

  @override
  String get authSignUpEmailHint => 'example@caremind.app';

  @override
  String get authSignUpPasswordLabel => 'Password (min 6 characters) *';

  @override
  String get authCaregiverPhoneLabel => 'Caregiver Phone Number (For Alerts) *';

  @override
  String get authPhoneHint => '017XXXXXXXX';

  @override
  String get authRelationshipLabel => 'Relationship to Elderly';

  @override
  String get authRelationshipHint => 'e.g. Son, Daughter, Grandchild, Nurse';

  @override
  String get authCareSpaceLabel => 'Care Space / Family Name';

  @override
  String get authCareSpaceHint => 'e.g. Rahman Family Care';

  @override
  String authDefaultCareSpaceName(String name) {
    return '$name Family';
  }

  @override
  String get authAgeLabel => 'Age (Years) *';

  @override
  String get authAgeHint => 'e.g. 72';

  @override
  String get authEmergencyContactLabel => 'Caregiver Phone *';

  @override
  String get authMedicalConditionLabel => 'Memory or Health Condition';

  @override
  String get authMedicalConditionHint =>
      'e.g. Mild Memory Loss, Early Dementia';

  @override
  String get authFamilyCodeLabel => 'Family Connect Code *';

  @override
  String get authFamilyCodeHint =>
      'Enter invite code from Caregiver (e.g. CARE-7KQ2PM)';

  @override
  String get authSignUpButton => 'Complete Registration';

  @override
  String get authFooter => 'CareMind v1.0 • BUBT Capstone Project';

  @override
  String get authErrorMissingCredentials =>
      'Both email and password are required';

  @override
  String get authErrorWrongCredentials =>
      'Incorrect email or password. Please try again.';

  @override
  String get authErrorLocked =>
      'Account temporarily locked due to multiple failed attempts (wait 15 min)';

  @override
  String get authErrorDeactivated =>
      'Account is deactivated. Please contact admin.';

  @override
  String get authErrorFirstName => 'Please provide your first name';

  @override
  String get authErrorSignUpCredentials =>
      'Please provide both email and password';

  @override
  String get authErrorInvalidEmail =>
      'Please enter a valid email (e.g. name@example.com)';

  @override
  String get authErrorShortPassword => 'Password must be at least 6 characters';

  @override
  String get authErrorCaregiverPhone =>
      'Caregiver phone number is required for emergency alerts';

  @override
  String get authErrorAge => 'Age is required for Elderly registration';

  @override
  String get authErrorEmergencyContact =>
      'Emergency contact phone number is required';

  @override
  String get authErrorFamilyCode =>
      'Family Connect Code is required for Elderly registration';

  @override
  String get authResetTitle => 'Reset Password';

  @override
  String get authResetIntro =>
      'Enter your registered email address to receive an OTP or verify with phone & family code.';

  @override
  String get authResetCodeToEmail =>
      'A 6-digit verification code has been sent to your email.';

  @override
  String get authResetCodeToCaregiver =>
      'A 6-digit code was sent to your caregiver app, or verify using your phone & family code.';

  @override
  String get authResetPhoneOnly =>
      'Verify your identity using your registered phone number and Family Code (CARE-XXXXXX).';

  @override
  String get authResetUseCode => 'OTP Code';

  @override
  String get authResetUsePhone => 'Phone + Code';

  @override
  String get authResetCodeLabel => '6-Digit OTP Code *';

  @override
  String get authResetCodeHint => '123456';

  @override
  String get authResetPhoneLabel => 'Registered Phone *';

  @override
  String get authResetFamilyCodeLabel => 'Family Connect Code *';

  @override
  String get authResetFamilyCodeHint => 'CARE-XXXXXX';

  @override
  String get authResetNewPasswordLabel => 'New Password (min 6 chars) *';

  @override
  String get authResetConfirmPasswordLabel => 'Confirm New Password *';

  @override
  String get authResetContinue => 'Continue';

  @override
  String get authResetSubmit => 'Reset Password';

  @override
  String get authResetInvalidEmail => 'Enter a valid email';

  @override
  String get authResetPasswordMismatch => 'Passwords do not match';

  @override
  String get authResetMissingCode => 'Enter OTP code';

  @override
  String get authResetMissingPhone => 'Enter both phone number and family code';

  @override
  String get authResetDone =>
      'Password reset successfully! Please log in with your new password.';

  @override
  String get languageBanglaShort => 'বাং';

  @override
  String get languageEnglishShort => 'EN';

  @override
  String get authErrorRoleWithoutApp =>
      'This type of account can\'t use the mobile app yet.';

  @override
  String get refresh => 'Refresh';

  @override
  String get alertsTitle => 'Emergency Alerts Center';

  @override
  String get alertsUnknownPerson => 'Elderly member';

  @override
  String get alertsUnknownTopic => 'Topic';

  @override
  String get alertsUnknownMedicine => 'Medicine';

  @override
  String get alertsOneDose => '1 dose';

  @override
  String alertsSosTitle(String name) {
    return 'Emergency Help ($name)';
  }

  @override
  String alertsConfusionTitle(String topic) {
    return 'Memory Confusion Alert: $topic';
  }

  @override
  String alertsMissedTitle(String medicine) {
    return 'Missed Dose: $medicine';
  }

  @override
  String alertsConfusionDetail(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Asked about the same topic $countString times in 24 hours. May indicate memory confusion.';
  }

  @override
  String alertsMissedDetail(String name, String medicine, String dosage) {
    return '$name missed \"$medicine\" ($dosage).';
  }

  @override
  String get alertsStatusActive => 'Active notification • Needs attention';

  @override
  String get alertsStatusResolved => 'This alert has been resolved';

  @override
  String get alertsCall => 'Call';

  @override
  String get alertsAcknowledge => 'Acknowledge & Take Action';

  @override
  String get alertsAcknowledged => 'Alert acknowledged successfully';

  @override
  String get alertsEmptyTitle => 'All safe • No active alerts';

  @override
  String get alertsEmptyBody =>
      'Instant alerts will appear here if an SOS is pressed or confusion is detected.';

  @override
  String get alertsNotFound => 'This alert is no longer available.';

  @override
  String get sosBadge => 'EMERGENCY SOS ALARM';

  @override
  String get sosBody =>
      'Has triggered an emergency SOS! Please attend immediately or call the patient.';

  @override
  String sosCall(String phone) {
    return 'Call Patient ($phone)';
  }

  @override
  String get sosStop => 'Stop Alarm & Acknowledge';

  @override
  String get sosLater => 'Silence for now';

  @override
  String get sosNotificationTitle => '🚨 Emergency SOS Alert!';

  @override
  String sosNotificationBody(String name) {
    return '$name needs immediate assistance!';
  }

  @override
  String get resetCodeTitle => 'Password Reset Code';

  @override
  String resetCodeBody(String name) {
    return '$name asked to reset their password. Tell them this code (valid for 15 minutes):';
  }

  @override
  String get resetCodeCopy => 'Copy code';

  @override
  String get resetCodeCopied => 'Code copied';

  @override
  String get medicalCardTitle => 'Emergency Medical ID (ICE)';

  @override
  String get medicalCardSubtitle => 'In Case of Emergency (Immediate Access)';

  @override
  String medicalCardYears(int age) {
    final intl.NumberFormat ageNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String ageString = ageNumberFormat.format(age);

    return '$ageString years';
  }

  @override
  String medicalCardBloodGroup(String group) {
    return 'Blood group $group';
  }

  @override
  String get medicalCardAllergies => 'Allergies & Drug Precautions';

  @override
  String get medicalCardConditions => 'Chronic Conditions';

  @override
  String get medicalCardNotes => 'Clinical Care Notes';

  @override
  String get medicalCardContacts => 'Emergency Contacts';

  @override
  String get medicalCardFamilyContact => 'Family Contact';

  @override
  String get medicalCardDoctor => 'Primary Doctor';

  @override
  String medicalCardDoctorName(String name) {
    return 'Dr. $name';
  }

  @override
  String get medicalCardNoContacts =>
      'No emergency contact configured. Set from Profile.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabMedicine => 'Medicine';

  @override
  String get tabMemory => 'Memory';

  @override
  String get tabMore => 'More';

  @override
  String get dashboardTitle => 'Caregiver Dashboard';

  @override
  String dashboardWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get dashboardCaregiverFallback => 'Caregiver';

  @override
  String get assistantTooltip => 'Voice AI Assistant';

  @override
  String dashboardAlertsBanner(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString emergency alerts active!',
      one: '1 emergency alert active!',
    );
    return '$_temp0';
  }

  @override
  String get dashboardAlertsBannerHint => 'Tap to review & take action';

  @override
  String get dashboardAiFallback => 'AI Engine running in fallback mode';

  @override
  String get dashboardOffline =>
      'Showing saved information. Pull down to try again.';

  @override
  String get dashboardElderlyMember => 'Elderly Member';

  @override
  String dashboardFamilyCode(String code) {
    return 'Family code $code, tap to copy';
  }

  @override
  String dashboardFamilyCodeCopied(String code) {
    return 'Copied code: $code';
  }

  @override
  String get dashboardMedicalId => 'Medical ID';

  @override
  String get dashboardNoElderly =>
      'No elderly member has joined yet. Share the family code so they can join.';

  @override
  String get metricMedsTaken => 'Meds Taken';

  @override
  String get metricMedsPending => 'Meds Pending';

  @override
  String get metricTodayDoses => 'Today\'s doses';

  @override
  String get metricMemories => 'Memories';

  @override
  String get metricSavedMemories => 'Saved memories';

  @override
  String get metricAlerts => 'Active Alerts';

  @override
  String get metricNeedsAttention => 'Needs attention';

  @override
  String get toolReminders => 'Reminders';

  @override
  String get toolReport => 'Report';

  @override
  String get toolAssistant => 'Voice AI';

  @override
  String toolTeam(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Team ($countString)';
  }

  @override
  String get dailySummaryTitle => 'Daily AI Care Summary';

  @override
  String get healthRemindersTitle => 'Daily Health Reminders';

  @override
  String get manage => 'Manage';

  @override
  String get latestMemoriesTitle => 'Latest Memories';

  @override
  String get viewAll => 'View All';

  @override
  String get noMemoriesYet => 'No memories added yet.';

  @override
  String get medicineManagerTitle => 'Medicine Manager';

  @override
  String get memoryBankTitle => 'Memory Bank';

  @override
  String get moreTitle => 'More Options';

  @override
  String get moreCareSpaceFallback => 'Family Care Space';

  @override
  String moreRoleLine(String space) {
    return '$space • Caregiver';
  }

  @override
  String get moreEditProfile => 'Edit Profile';

  @override
  String get moreSectionCare => 'Care & Family';

  @override
  String get moreElderlyProfile => 'Elderly Profile';

  @override
  String get moreElderlyProfileSub => 'Elderly health & profile details';

  @override
  String get moreMembers => 'Care Space Members';

  @override
  String get moreMembersSub => 'Family members and caregivers';

  @override
  String get moreAlerts => 'Alerts Center';

  @override
  String get moreAlertsSub => 'Missed medicines & urgent alerts';

  @override
  String get moreSectionSchedule => 'Schedule & Reports';

  @override
  String get moreReminders => 'Health Reminders & Alarms';

  @override
  String get moreRemindersSub => 'View, create & manage alarms';

  @override
  String get moreReport => 'Clinical Adherence Report';

  @override
  String get moreReportSub => 'Adherence history & summary';

  @override
  String get moreSectionAccount => 'Account & Security';

  @override
  String get moreProfile => 'My Profile & Change Password';

  @override
  String get moreProfileSub => 'Personal info & security settings';

  @override
  String get moreSignOut => 'Log Out';

  @override
  String get moreSignOutSub => 'Sign out of your account';

  @override
  String get moreFooter => 'CareMind • AI Powered Digital Care Assistant';

  @override
  String moreAlertsBadge(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString active alerts';
  }

  @override
  String get signOutTitle => 'Confirm Logout';

  @override
  String get signOutBody => 'Are you sure you want to log out from CareMind?';

  @override
  String get signOutConfirm => 'Log Out';

  @override
  String get medicinesEmptyTitle => 'No medicines listed';

  @override
  String get medicinesEmptyBody =>
      'Tap the button below to add prescribed medicines.';

  @override
  String get medicineNew => 'New Medicine';

  @override
  String get medicineAddTitle => 'Add New Medicine';

  @override
  String get medicineEditTitle => 'Edit Medicine';

  @override
  String get medicineWhoFor => 'Who is this for?';

  @override
  String get medicineNameLabel => 'Medicine Name';

  @override
  String get medicineNameHint => 'e.g. Napa Extra, Seclo 20mg';

  @override
  String get medicineDosageLabel => 'Dosage';

  @override
  String get medicineDosageDefault => '1 tablet (after meal)';

  @override
  String get medicineInstructionsLabel => 'Instructions (Optional)';

  @override
  String get medicineTimesLabel => 'Schedule Times';

  @override
  String get medicineAddTime => 'Add Time';

  @override
  String medicineChangeTime(String time) {
    return 'Change time $time';
  }

  @override
  String medicineRemoveTime(String time) {
    return 'Remove time $time';
  }

  @override
  String get medicineSave => 'Save';

  @override
  String get medicineSaveChanges => 'Save Changes';

  @override
  String get medicineErrorName => 'Enter medicine name';

  @override
  String get medicineErrorPerson => 'Choose who this medicine is for';

  @override
  String get medicineSaved => 'Medicine & schedule saved successfully';

  @override
  String get medicineSavedWithAlarm => 'Medicine saved & alarm set.';

  @override
  String get medicineQueued => 'Saved offline — will sync when online.';

  @override
  String get medicineUpdated => 'Medicine updated';

  @override
  String get medicineDeleteTitle => 'Delete Medicine?';

  @override
  String medicineDeleteBody(String name) {
    return '\"$name\" and its schedules will be removed.';
  }

  @override
  String get medicineDelete => 'Delete';

  @override
  String get medicineDeleted => 'Medicine removed';

  @override
  String get medicineEdit => 'Edit';

  @override
  String get medicineActions => 'Edit / Delete';

  @override
  String get medicineNoElderly =>
      'Please connect an elderly member to your Care Space first';

  @override
  String get medicineNoDosage => 'No dosage specified';

  @override
  String get medicineNotFound => 'This medicine is no longer on the list.';

  @override
  String get medicineOfflineChange =>
      'Medicines can\'t be edited or deleted while offline.';

  @override
  String get todayMedicinesTitle => 'Today\'s Medicines';

  @override
  String get todayMedicinesEmpty => 'No medicines scheduled for today';

  @override
  String get offlineCachedBanner => 'Offline mode: Showing cached data';

  @override
  String doseDosage(String dosage) {
    return 'Dose: $dosage';
  }

  @override
  String doseTime(String time) {
    return 'Time: $time';
  }

  @override
  String get doseStatusPending => 'Pending';

  @override
  String get doseStatusWaiting => 'Pending Sync';

  @override
  String get doseStatusTaken => 'Taken';

  @override
  String get doseStatusTakenLate => 'Taken late';

  @override
  String get doseStatusSkipped => 'Skipped';

  @override
  String get doseStatusMissed => 'Missed';

  @override
  String get doseTake => 'Taken';

  @override
  String get doseSkip => 'Skip';

  @override
  String get doseTookLate => 'Took it late';

  @override
  String get doseRecorded => 'Recorded';

  @override
  String get doseRecordedOffline =>
      'Noted on this phone. Your family will see it when the internet is back.';

  @override
  String get doseNotRecorded => 'Could not record. Please try again.';

  @override
  String get doseNotFound => 'This dose is no longer on today\'s list.';

  @override
  String get remindersTitle => 'Health Reminders';

  @override
  String remindersActive(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString active';
  }

  @override
  String get remindersEmpty => 'No active reminders';

  @override
  String get remindersEmptyCaregiver =>
      'No reminders saved yet. Add one with the button below.';

  @override
  String get reminderNew => 'New Reminder';

  @override
  String get reminderAddTitle => 'Add New Reminder';

  @override
  String get reminderEditTitle => 'Edit Reminder';

  @override
  String get reminderFor => 'Reminder For';

  @override
  String get reminderEveryone => 'All Elderly Members';

  @override
  String get reminderTitleLabel => 'Reminder Title';

  @override
  String get reminderTitleHint => 'What needs to be reminded?';

  @override
  String get reminderTimeLabel => 'Time of Day';

  @override
  String get reminderRepeatLabel => 'Frequency';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatOnce => 'Once only';

  @override
  String get reminderSuggestions => 'Quick Suggestions';

  @override
  String get reminderSuggestBloodPressure => 'Check blood pressure';

  @override
  String get reminderSuggestSugar => 'Insulin & blood sugar test';

  @override
  String get reminderSuggestWalk => 'Afternoon light walk';

  @override
  String get reminderSuggestWater => 'Drink enough water';

  @override
  String get reminderSuggestCheckup => 'Regular health checkup';

  @override
  String get reminderSave => 'Save Reminder';

  @override
  String get reminderErrorTitle => 'Please enter a reminder title';

  @override
  String get reminderErrorPerson => 'Choose who this reminder is for';

  @override
  String get reminderSaved => 'Reminder scheduled & saved successfully!';

  @override
  String get reminderQueued => 'Saved offline — will sync when online.';

  @override
  String get reminderUpdated => 'Reminder updated';

  @override
  String get reminderDeleteTitle => 'Delete Reminder?';

  @override
  String reminderDeleteBody(String title) {
    return 'Remove \"$title\"?';
  }

  @override
  String get reminderDeleted => 'Reminder removed';

  @override
  String get reminderNotFound => 'This reminder is no longer active.';

  @override
  String get reminderOfflineBanner => 'Offline mode: showing cached reminders';

  @override
  String get reminderDueTitle => 'Time for your reminder';

  @override
  String get reminderDueOk => 'OK, got it';

  @override
  String get memoryCategoryMedicine => 'Medicine';

  @override
  String get memoryCategoryObjectLocation => 'Object Location';

  @override
  String get memoryCategoryDocumentLocation => 'Document Location';

  @override
  String get memoryCategoryAppointment => 'Appointment';

  @override
  String get memoryCategoryPerson => 'Person';

  @override
  String get memoryCategoryInstruction => 'Instruction';

  @override
  String get memoryCategoryHealth => 'Health';

  @override
  String get memoryCategoryFamily => 'Family';

  @override
  String get memoryCategoryPersonalEvent => 'Personal Event';

  @override
  String get memoryCategoryOther => 'Other';

  @override
  String get memoryCategoryGeneral => 'General';

  @override
  String get memoryCategoryAuto => 'Auto (AI Detect)';

  @override
  String memoryFilterAll(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'All ($countString)';
  }

  @override
  String get memoriesEmpty => 'No memories saved';

  @override
  String get memoriesEmptyCategory => 'No memories in this category';

  @override
  String get memoriesEmptyBody =>
      'Memories appear here when elderly speak or when you add them using the button below.';

  @override
  String memoryFor(String name) {
    return 'For: $name';
  }

  @override
  String get memoryByCaregiver => 'By Caregiver';

  @override
  String get memoryAdd => 'Add Memory';

  @override
  String get memoryAddForElderly => 'Add Memory for Elderly';

  @override
  String get memoryAddHint => 'AI will recall this to help elderly';

  @override
  String get memoryWhoFor => 'Select Elderly Member';

  @override
  String get memoryEveryone => 'Everyone (Care Space)';

  @override
  String get memoryCategoryLabel => 'Category';

  @override
  String get memoryTextLabel => 'Memory Details';

  @override
  String get memoryTextHint =>
      'Enter details (e.g. Glasses and keys are in the second drawer)';

  @override
  String get memoryVoice => 'Voice Input';

  @override
  String get memoryVoiceStop => 'Stop listening';

  @override
  String get memoryVoiceUnavailable =>
      'Voice input is not available. Please type instead.';

  @override
  String get memoryCamera => 'Camera';

  @override
  String get memoryGallery => 'Gallery';

  @override
  String get memoryRemovePhoto => 'Remove photo';

  @override
  String get memorySave => 'Save to Memory Bank';

  @override
  String get memoryErrorEmpty => 'Please enter text or attach a photo';

  @override
  String get memoryErrorPerson => 'Choose who this memory is for';

  @override
  String get memoryErrorOfflinePhoto =>
      'A photo can\'t be saved offline. Remove it or try again when online.';

  @override
  String get memorySavedForElderly => 'Memory saved for elderly!';

  @override
  String get memorySaved => 'Memory saved successfully!';

  @override
  String get memoryQueued => 'Saved offline — will sync when online.';

  @override
  String get memoryPhotoOnly => 'Saved photo';

  @override
  String get memoryEditTitle => 'Edit Memory';

  @override
  String get memoryUpdated => 'Memory updated';

  @override
  String get memoryDeleteTitle => 'Delete memory?';

  @override
  String get memoryDeleteBody => 'Do you want to delete this saved memory?';

  @override
  String get memoryDeleted => 'Memory deleted';

  @override
  String get memoryNotFound => 'This memory is no longer available.';

  @override
  String get memoryOfflineBanner => 'Offline mode: Showing cached memories';

  @override
  String get memoryOpenPhoto => 'Open the photo';

  @override
  String get timelineTitle => 'Saved Memories';

  @override
  String get timelineEmpty => 'No memories saved yet';

  @override
  String get timelineWriteNew => 'Write New Memory';

  @override
  String get loadMoreMemories => 'Load More Memories';

  @override
  String get loadMoreFailed => 'Couldn\'t load more. Tap to try again.';

  @override
  String get recordTitle => 'Record Memory';

  @override
  String get recordQuestion => 'What do you want to remember?';

  @override
  String get recordHint =>
      'Speak or type... e.g., I put my glasses on the table.';

  @override
  String get recordExamples => 'Suggested Examples:';

  @override
  String get recordExampleGlasses => 'I kept my glasses in the table drawer';

  @override
  String get recordExampleKey => 'Door key is on top of the wardrobe';

  @override
  String get recordExampleWater =>
      'Drank water after taking blood pressure medicine';

  @override
  String get recordSave => 'Save Memory';

  @override
  String get recordFromGallery => 'From Gallery';

  @override
  String get membersTitle => 'Care Space Members';

  @override
  String get membersSpaceFallback => 'Our Care Space';

  @override
  String membersTotal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Total active members: $countString';
  }

  @override
  String get familyCodeTitle => 'Family Connect Code';

  @override
  String get familyCodeCopy => 'Copy Code';

  @override
  String get familyCodeHelp =>
      'When a new member signs up, entering this code will instantly connect them to this Care Space.';

  @override
  String get memberUserFallback => 'User';

  @override
  String get memberActive => 'Active Member';

  @override
  String get roleElderly => 'Elderly';

  @override
  String get roleCaregiver => 'Caregiver';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Member';

  @override
  String get elderlyProfileTitle => 'Elderly Profile';

  @override
  String get elderlyEditMedical => 'Edit Medical Details';

  @override
  String get elderlyAgeUnknown => 'Age not set';

  @override
  String elderlySpaceLine(String age, String space) {
    return '$age • Space: $space';
  }

  @override
  String get careLevelIndependent => 'Independent';

  @override
  String get careLevelReminders => 'Regular Reminders Needed';

  @override
  String get careLevelFull => 'Full Monitor Needed';

  @override
  String get elderlyMedicalSection => 'Medical & Health Condition';

  @override
  String get elderlyCondition => 'Condition';

  @override
  String get elderlyBloodGroup => 'Blood Group';

  @override
  String get elderlyAllergies => 'Allergies';

  @override
  String get elderlyChronic => 'Chronic Conditions';

  @override
  String get elderlyEmail => 'Email';

  @override
  String get elderlyPhone => 'Phone';

  @override
  String get elderlyContactsSection => 'Emergency Contacts';

  @override
  String elderlyContactSelf(String name) {
    return '$name - Elderly';
  }

  @override
  String elderlyContactCaregiver(String name) {
    return '$name - Caregiver';
  }

  @override
  String get nationalEmergency => 'National Emergency Line';

  @override
  String get elderlyNoneTitle => 'No Elderly Member Connected Yet';

  @override
  String get medicalEditTitle => 'Edit Medical Details';

  @override
  String get medicalEmergencyName => 'Emergency Contact Name';

  @override
  String get medicalEmergencyPhone => 'Emergency Phone';

  @override
  String get medicalDoctorName => 'Primary Doctor Name';

  @override
  String get medicalDoctorPhone => 'Doctor Phone';

  @override
  String get medicalNotes => 'Medical Notes';

  @override
  String get medicalSaved => 'Medical profile updated.';

  @override
  String get reportTitle => 'Clinical Adherence Report';

  @override
  String get reportChoosePerson => 'Select Elderly Member';

  @override
  String get reportPdf => 'Download Adherence PDF Report';

  @override
  String get reportPdfOpened => 'Clinical PDF report opened in browser';

  @override
  String get reportPdfFailed => 'Failed to open PDF. Check network connection.';

  @override
  String get reportLastWeek => 'Last 7 Days';

  @override
  String get reportScoreTitle => '7-Day Adherence Score';

  @override
  String reportRate(int rate) {
    final intl.NumberFormat rateNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rateString = rateNumberFormat.format(rate);

    return '$rateString%';
  }

  @override
  String get reportExcellent => 'Excellent Adherence';

  @override
  String get reportModerate => 'Moderate Compliance';

  @override
  String get reportPoor => 'Needs Urgent Attention';

  @override
  String reportDoneOf(int taken, int total) {
    final intl.NumberFormat takenNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String takenString = takenNumberFormat.format(taken);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$takenString of $totalString scheduled doses administered';
  }

  @override
  String get reportScheduled => 'Scheduled';

  @override
  String get reportOnTime => 'Taken';

  @override
  String get reportLate => 'Late';

  @override
  String get reportMissed => 'Missed';

  @override
  String get reportAiTitle => 'AI Clinical Observation';

  @override
  String get reportSafetyTitle => 'Safety & Confusion Overview (7 Days)';

  @override
  String get reportConfusion => 'Confusion events';

  @override
  String get reportSos => 'SOS Alerts';

  @override
  String get reportDailyTitle => '7-Day Daily Adherence';

  @override
  String reportDayLine(int taken, int total) {
    final intl.NumberFormat takenNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String takenString = takenNumberFormat.format(taken);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$takenString/$totalString';
  }

  @override
  String reportDaySemantics(String day, int taken, int total) {
    final intl.NumberFormat takenNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String takenString = takenNumberFormat.format(taken);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$day: $takenString of $totalString doses taken';
  }

  @override
  String get reportLogsTitle => 'Medication Logs (Last 7 Days)';

  @override
  String reportLogsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString doses';
  }

  @override
  String get reportLogsEmpty => 'No medicine logs found for the last 7 days';

  @override
  String get profileTitle => 'My Profile';

  @override
  String profileSpaceLine(String space) {
    return 'Care space: $space';
  }

  @override
  String get profileSwitchSpace => 'Change family code / caregiver';

  @override
  String get profilePersonalSection => 'Personal information';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profileEmailReadOnly => 'Email address (cannot be changed)';

  @override
  String get profileHealthSection => 'Health & care level';

  @override
  String get profileCareLevel => 'Care level';

  @override
  String get profileNotesHint => 'e.g. mild memory loss, high blood pressure';

  @override
  String get profileContactsSection => 'Emergency & doctor contacts';

  @override
  String get profilePasswordSection => 'Change password (optional)';

  @override
  String get profilePasswordHide => 'Keep current password';

  @override
  String get profileCurrentPassword => 'Current password';

  @override
  String get profileNewPassword => 'New password (at least 6 characters)';

  @override
  String get profileConfirmPassword => 'Confirm new password';

  @override
  String get profileSave => 'Save changes';

  @override
  String get profileSaved => 'Profile updated.';

  @override
  String get profileFirstNameMissing => 'First name is required.';

  @override
  String get profilePasswordShort =>
      'The new password must be at least 6 characters.';

  @override
  String get profilePasswordMismatch => 'The new passwords do not match.';

  @override
  String get profileCurrentPasswordMissing =>
      'Enter your current password to change it.';

  @override
  String get switchSpaceTitle => 'Switch care space';

  @override
  String get switchSpaceBody =>
      'Enter the family connect code from your new caregiver to move to their care space. Your medicines and memories move with you.';

  @override
  String get switchSpaceCode => 'New family code';

  @override
  String get switchSpaceConfirm => 'Switch space';

  @override
  String get switchSpaceEmpty => 'Please enter the family code.';

  @override
  String get switchSpaceDone => 'You moved to the new care space.';

  @override
  String get homeQuickGlasses => 'Glasses?';

  @override
  String get homeQuickMedicines => 'Medicines?';

  @override
  String get homeQuickHowAreYou => 'How are you?';

  @override
  String homeGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String homeGreetingNight(String name) {
    return 'Good night, $name';
  }

  @override
  String get homeNameFallback => 'dear member';

  @override
  String get homeHelpPrompt => 'How can I help you today?';

  @override
  String get homeVoiceTitle => 'Talk to CareMind';

  @override
  String get homeVoiceHint => 'Tap the microphone and ask anything';

  @override
  String get homeVoiceButton => 'Tap and speak';

  @override
  String get homeOpenChat => 'Chat';

  @override
  String get homeServicesTitle => 'Quick services';

  @override
  String get homeServiceMedicines => 'Today\'s medicines';

  @override
  String get homeServiceMedicinesSub => 'Take, edit and delete';

  @override
  String get homeServiceRecord => 'Save a memory';

  @override
  String get homeServiceRecordSub => 'A note or a photo';

  @override
  String get homeServiceTimeline => 'Saved memories';

  @override
  String get homeServiceTimelineSub => 'View, edit and delete';

  @override
  String get homeServiceMedicalCard => 'Medical card';

  @override
  String get homeServiceMedicalCardSub => 'Blood group, allergies, contacts';

  @override
  String get homeMenuTooltip => 'Menu';

  @override
  String get homeMedicalCardTooltip => 'Emergency medical card';

  @override
  String homeDrawerRole(String name) {
    return '$name (Elderly)';
  }

  @override
  String get homeDrawerMedicalCardSub => 'Blood group, allergies and contacts';

  @override
  String get homeDrawerProfileSub => 'Your details and password';

  @override
  String get homeDrawerReminders => 'Daily reminders';

  @override
  String get homeDrawerRemindersSub => 'View, add and manage reminders';

  @override
  String get homeDrawerTimeline => 'Memory timeline';

  @override
  String get homeDrawerSignOutSub => 'Sign out of your account';

  @override
  String get nextDoseTitle => 'Next medicine';

  @override
  String nextDoseLine(String name, String time) {
    return '$name ($time)';
  }

  @override
  String get nextDoseTaken => 'I took it';

  @override
  String get nextDoseRecorded => 'Medicine marked as taken. Stay well!';

  @override
  String nextDoseMissed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString doses were not taken on time today.',
      one: '1 dose was not taken on time today.',
    );
    return '$_temp0 Ask your caregiver or doctor before taking a late dose.';
  }

  @override
  String get nextDoseAllDone => 'No medicines left for today. Stay healthy!';

  @override
  String get nextDoseOffline => 'Offline: showing saved medicines';

  @override
  String get upcomingRemindersTitle => 'Daily health reminders';

  @override
  String get upcomingRemindersManage => 'Manage';

  @override
  String get sosBannerTitle => 'Emergency help';

  @override
  String get sosBannerSub =>
      'One touch sends an alert to your family and caregivers';

  @override
  String get sosConfirmTitle => 'Need emergency help?';

  @override
  String get sosConfirmBody =>
      'Tapping yes alerts your family and caregivers at once.';

  @override
  String get sosSend => 'Yes, send emergency alert';

  @override
  String sosCallContact(String name) {
    return 'Call $name directly';
  }

  @override
  String get sosCancel => 'No, cancel';

  @override
  String get sosSent => 'Emergency alert sent to your family and caregivers!';

  @override
  String get sosSentTitle => 'Emergency help';

  @override
  String get sosFailedOffline =>
      'No internet connection, so the alert could not be sent. Call your caregiver directly.';

  @override
  String get sosFailed =>
      'The alert could not be sent. Call your caregiver directly.';

  @override
  String get sosCallEmergency => 'Call 999';

  @override
  String get adminTitle => 'CareMind Admin';

  @override
  String get adminTabUsers => 'Users';

  @override
  String get adminTabAudit => 'Audit log';

  @override
  String get adminTabTemplates => 'Prompts';

  @override
  String get adminRefresh => 'Refresh';

  @override
  String get adminUsersEmpty => 'No users found.';

  @override
  String get adminSelf => 'You';

  @override
  String get adminActive => 'Active';

  @override
  String get adminInactive => 'Disabled';

  @override
  String adminUserEnabled(String name) {
    return '$name\'s account is active.';
  }

  @override
  String adminUserDisabled(String name) {
    return '$name\'s account is disabled.';
  }

  @override
  String get adminStatusFailed => 'The account status could not be changed.';

  @override
  String adminToggleLabel(String name) {
    return 'Account of $name is active';
  }

  @override
  String get adminAuditEmpty => 'No audit log entries yet.';

  @override
  String adminAuditBy(String admin, String target) {
    return 'By $admin • $target';
  }

  @override
  String get adminAuditSystem => 'System';

  @override
  String get adminTemplatesEmpty => 'No prompt templates.';

  @override
  String get adminTemplateEdit => 'Edit template';

  @override
  String get adminTemplateText => 'Template text';

  @override
  String get adminTemplateEmpty => 'The template text cannot be empty.';

  @override
  String get adminTemplateSave => 'Update';

  @override
  String get adminTemplateSaved => 'Template updated.';

  @override
  String adminDrawerRole(String name) {
    return '$name - Admin';
  }

  @override
  String get adminDrawerSignOutSub => 'Sign out of the admin session';

  @override
  String get brainTitle => 'Brain exercises';

  @override
  String get brainEntryBody =>
      'A few easy questions with pictures, numbers and days. Take all the time you need.';

  @override
  String get brainStart => 'Start';

  @override
  String get brainIntro =>
      'Five easy questions. There is no hurry, take your time.';

  @override
  String brainProgress(int index, int total) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Question $indexString of $totalString';
  }

  @override
  String get brainAskOdd => 'Which one is different from the others?';

  @override
  String get brainLook => 'Look at these and remember them';

  @override
  String get brainLooked => 'I have looked';

  @override
  String get brainAskRemember => 'Which of these did you just see?';

  @override
  String brainAskSum(int a, int b) {
    final intl.NumberFormat aNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String aString = aNumberFormat.format(a);
    final intl.NumberFormat bNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String bString = bNumberFormat.format(b);

    return 'How much is $aString + $bString?';
  }

  @override
  String brainAskNextDay(String day) {
    return 'Which day comes after $day?';
  }

  @override
  String get brainRight => 'Well done! That is right.';

  @override
  String get brainTryAgain => 'Not this one. Take another look.';

  @override
  String get brainNext => 'Next';

  @override
  String get brainFinish => 'Finish';

  @override
  String brainDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Lovely! You finished $countString questions.';
  }

  @override
  String get brainAgain => 'Do it again';

  @override
  String get brainHome => 'Back to home';

  @override
  String get brainApple => 'Apple';

  @override
  String get brainBanana => 'Banana';

  @override
  String get brainMango => 'Mango';

  @override
  String get brainGrapes => 'Grapes';

  @override
  String get brainCow => 'Cow';

  @override
  String get brainCat => 'Cat';

  @override
  String get brainHen => 'Hen';

  @override
  String get brainFish => 'Fish';

  @override
  String get brainBus => 'Bus';

  @override
  String get brainBicycle => 'Bicycle';

  @override
  String get brainTrain => 'Train';

  @override
  String get brainBoat => 'Boat';

  @override
  String get activitiesTitle => 'Activities';

  @override
  String get activitiesStories => 'Stories from the old days';

  @override
  String get activitiesCalm => 'Calm space';

  @override
  String activitiesDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'On $countString days',
      one: 'On 1 day',
    );
    return '$_temp0';
  }

  @override
  String get activitiesNone => 'Not yet';

  @override
  String activitiesBrainScore(int correct, int total) {
    final intl.NumberFormat correctNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String correctString = correctNumberFormat.format(correct);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$correctString of $totalString right at the first try';
  }
}
