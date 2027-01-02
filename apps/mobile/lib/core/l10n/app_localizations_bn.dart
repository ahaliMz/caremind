// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'CareMind';

  @override
  String get loading => 'লোড হচ্ছে…';

  @override
  String get cancel => 'বাতিল';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get back => 'ফিরে যান';

  @override
  String get goHome => 'হোমে যান';

  @override
  String get notFoundTitle => 'পাতাটি পাওয়া যায়নি';

  @override
  String get notFoundMessage => 'এই পাতাটি নেই, অথবা আর পাওয়া যাচ্ছে না।';

  @override
  String get errorOffline => 'ইন্টারনেট সংযোগ নেই। সংযোগটা একবার দেখে নিন।';

  @override
  String get errorTimeout => 'সার্ভার সাড়া দিতে দেরি করছে। আবার চেষ্টা করুন।';

  @override
  String get errorSession => 'আপনার সেশন শেষ হয়ে গেছে। আবার লগইন করুন।';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get chatTitle => 'CareMind এআই';

  @override
  String get chatStatusReady => 'সহকারী প্রস্তুত';

  @override
  String get chatStatusConnecting => 'সহকারীর সাথে সংযোগ হচ্ছে';

  @override
  String get chatReadAloudOn => 'উত্তর পড়ে শোনানো: চালু';

  @override
  String get chatReadAloudOff => 'উত্তর পড়ে শোনানো: বন্ধ';

  @override
  String get chatSearchTooltip => 'চ্যাটে খুঁজুন';

  @override
  String get chatNewTooltip => 'নতুন চ্যাট';

  @override
  String get chatWelcomeTitle => 'কীভাবে সাহায্য করতে পারি?';

  @override
  String get chatWelcomeSubtitle =>
      'যা খুশি জিজ্ঞেস করুন, বা এমনিই গল্প করুন। আমি আপনার পাশেই আছি।';

  @override
  String get chatPromptGlasses => 'আমার চশমা কোথায়?';

  @override
  String get chatPromptTodayMedicine => 'আজ কি ওষুধ?';

  @override
  String get chatPromptSaveMemory => 'স্মৃতি অ্যাড করতে চাই';

  @override
  String get chatPromptHowAreYou => 'কেমন আছো?';

  @override
  String get chatPromptSetMedicine => 'সকাল ৯টায় নাপা ৫০০mg সেট কর';

  @override
  String get chatPromptMedicineStatus => 'আজকের ওষুধের অবস্থা কী?';

  @override
  String get chatPromptWalkReminder => 'বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও';

  @override
  String get chatComposerHint => 'লিখুন, বা মাইকে চাপ দিয়ে বলুন…';

  @override
  String get chatComposerListening => 'শুনছি… বলুন';

  @override
  String get chatMicStart => 'কথা বলুন';

  @override
  String get chatMicStop => 'শোনা বন্ধ করুন';

  @override
  String get chatSend => 'পাঠান';

  @override
  String get chatHandsFree => 'কথোপকথন মোড';

  @override
  String get chatHandsFreeHint =>
      'প্রতিটা উত্তর পড়ে শোনানোর পর মাইক নিজে থেকেই আবার চালু হবে।';

  @override
  String get chatThinking => 'ভাবছি…';

  @override
  String get chatReadAloud => 'পড়ে শোনাও';

  @override
  String get chatStopReading => 'পড়া থামাও';

  @override
  String get chatOfflineAnswer => 'অফলাইনে উত্তর';

  @override
  String get chatSendFailed => 'বার্তাটি পাঠানো যায়নি।';

  @override
  String get chatEarlierFailed => 'আগের কথাগুলো আনা যায়নি।';

  @override
  String get chatHistoryFailed => 'কথোপকথনটি আনা যায়নি।';

  @override
  String get chatViewMedicine => 'ওষুধগুলো দেখুন';

  @override
  String chatReminderSet(String title, String time) {
    return 'রিমাইন্ডার: $title, $time';
  }

  @override
  String get chatViewMemories => 'স্মৃতিগুলো দেখুন';

  @override
  String chatCall(String name) {
    return '$name-কে কল করুন';
  }

  @override
  String get chatOpenPhoto => 'ছবিটা বড় করে দেখুন';

  @override
  String get chatMicPermission =>
      'কথা বলতে মাইকের অনুমতি লাগবে। চাইলে লিখেও জিজ্ঞেস করতে পারেন।';

  @override
  String get chatSpeechUnavailable =>
      'এই ফোনে ভয়েস ইনপুট পাওয়া যাচ্ছে না। লিখে জিজ্ঞেস করুন।';

  @override
  String get chatMessageOptions => 'বার্তার অপশন';

  @override
  String get chatNewTitle => 'নতুন চ্যাট শুরু করবেন?';

  @override
  String get chatNewBody =>
      'এখনকার কথোপকথন মুছে যাবে। সেভ করা স্মৃতি, ওষুধ আর রিমাইন্ডার যেমন আছে তেমনই থাকবে।';

  @override
  String get chatNewConfirm => 'নতুন শুরু করুন';

  @override
  String get chatNewFailed => 'চ্যাট মোছা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get chatSearchHint => 'আগের কথাবার্তায় খুঁজুন';

  @override
  String get chatSearchEmpty => 'আগের কথাবার্তায় খুঁজতে একটা শব্দ লিখুন।';

  @override
  String chatSearchNoResults(String query) {
    return '“$query” দিয়ে কিছু পাওয়া যায়নি।';
  }

  @override
  String get chatSearchYou => 'আপনি';

  @override
  String get chatSearchAssistant => 'সহকারী';

  @override
  String get chatPhotoTitle => 'সংরক্ষিত ছবি';

  @override
  String get chatPhotoMissing => 'ছবিটি আর পাওয়া যাচ্ছে না।';

  @override
  String get chatAttachPhoto => 'ছবি যুক্ত করুন';

  @override
  String get chatTakePhoto => 'ক্যামেরা থেকে ছবি তুলুন';

  @override
  String get chatChooseGallery => 'গ্যালারি থেকে ছবি বাছাই করুন';

  @override
  String get chatPhotoAttachedHint =>
      'ছবি যুক্ত করা হয়েছে (ক্যাপশন লিখে পাঠান)';

  @override
  String get chatRemovePhoto => 'ছবি সরান';

  @override
  String get chatMessageCopy => 'লেখাটা কপি করুন';

  @override
  String get chatMessageCopied => 'কপি হয়েছে';

  @override
  String get chatMessageAskAgain => 'আবার জিজ্ঞেস করুন';

  @override
  String get chatMessageMissing => 'এই বার্তাটি আর চ্যাটে নেই।';

  @override
  String get chatUndo => 'বাতিল (Undo)';

  @override
  String get chatPromptSummary => 'আজকের সামারি বলো';

  @override
  String get chatPromptReport => 'গত ৭ দিনের রিপোর্ট বলো';

  @override
  String get chatPromptCheckIn => 'স্মার্ট চেক-ইন শুরু করো';

  @override
  String get chatCheckInGreeting =>
      'হ্যালো! আজ শরীর ও মন কেমন আছে? কোনো ওষুধ খেয়ে থাকলে বা কিছু সেভ করতে চাইলে নিচে চাপুন।';

  @override
  String get chatCheckInTaken => 'ওষুধ খেয়েছি';

  @override
  String get chatCheckInMoodGood => 'আজ মন ভালো';

  @override
  String get chatCheckInLater => 'আজকের ওষুধ দেখাও';

  @override
  String get moodQuestion => 'আজ মনটা কেমন?';

  @override
  String get moodQuestionHint =>
      'একটা বেছে নিন। আপনি কেমন আছেন, পরিবার জানতে পারবে।';

  @override
  String get moodGood => 'ভালো';

  @override
  String get moodOkay => 'মোটামুটি';

  @override
  String get moodLow => 'মন খারাপ';

  @override
  String moodToday(String mood) {
    return 'আজ আপনার মন: $mood';
  }

  @override
  String get moodChange => 'বদলান';

  @override
  String get moodSaveFailed => 'উত্তরটা সেভ করা যায়নি।';

  @override
  String get moodLoadFailed => 'আজকের মন আনা যায়নি।';

  @override
  String moodCall(String name) {
    return '$name-কে কল করুন';
  }

  @override
  String get moodTitle => 'মনের অবস্থা';

  @override
  String get moodWeekTab => '৭ দিন';

  @override
  String get moodMonthTab => '৩০ দিন';

  @override
  String get moodNoData => 'এই কয় দিনে এখনো মন জানানো হয়নি।';

  @override
  String moodLowStreak(String days) {
    return 'টানা $days দিন মন খারাপ। সময় করে একটু ফোন করে খোঁজ নিন।';
  }

  @override
  String moodDays(String days) {
    return '$days দিন';
  }

  @override
  String moodLatestNote(String note) {
    return 'নিজের কথায়: “$note”';
  }

  @override
  String get moodFromChat => 'সহকারীকে বলেছেন';

  @override
  String get moodNoEntry => 'জানানো হয়নি';

  @override
  String get moodDayByDay => 'প্রতিদিনের হিসাব';

  @override
  String moodCellLabel(String date, String mood) {
    return '$date: $mood';
  }

  @override
  String get moodSummaryTitle => 'মনের অবস্থা, গত ৭ দিন';

  @override
  String get moodSeeDetails => 'বিস্তারিত দেখুন';

  @override
  String get moodTodayNotYet => 'আজ এখনো জানাননি';

  @override
  String get moodLegend => 'চিহ্নের মানে';

  @override
  String get calmTitle => 'শান্ত থাকুন';

  @override
  String get calmSafe => 'আপনি নিরাপদে আছেন।';

  @override
  String calmToday(String weekday) {
    return 'আজ $weekday';
  }

  @override
  String calmNow(String period, String time) {
    return 'এখন $period $time';
  }

  @override
  String get calmPeriodMorning => 'সকাল';

  @override
  String get calmPeriodNoon => 'দুপুর';

  @override
  String get calmPeriodAfternoon => 'বিকাল';

  @override
  String get calmPeriodEvening => 'সন্ধ্যা';

  @override
  String get calmPeriodNight => 'রাত';

  @override
  String calmFamilyNear(String names) {
    return 'যাঁরা আপনার খেয়াল রাখেন: $names';
  }

  @override
  String calmGreeting(String name) {
    return 'আসসালামু আলাইকুম, $name।';
  }

  @override
  String get calmReadAloud => 'পড়ে শোনাও';

  @override
  String get calmBreathingTitle => 'ধীরে শ্বাসের ব্যায়াম';

  @override
  String get calmBreathingHint =>
      '৪ সেকেন্ড শ্বাস নিন, ৪ সেকেন্ড ধরে রাখুন, ৬ সেকেন্ড ধীরে ছাড়ুন। পাঁচ বার, প্রায় এক মিনিট।';

  @override
  String get calmBreatheIn => 'শ্বাস নিন';

  @override
  String get calmHold => 'ধরে রাখুন';

  @override
  String get calmBreatheOut => 'ধীরে ছাড়ুন';

  @override
  String calmCycle(String current, String total) {
    return '$total বারের $current নম্বর';
  }

  @override
  String get calmStart => 'শুরু করুন';

  @override
  String get calmStop => 'থামান';

  @override
  String get calmAgain => 'আবার করুন';

  @override
  String get calmDone =>
      'চমৎকার! ধীরে শ্বাস নিলে শরীর শান্ত হয়। এখন কেমন লাগছে?';

  @override
  String get calmVoiceGuide => 'কণ্ঠে নির্দেশনা';

  @override
  String get calmCallTitle => 'কারো সাথে কথা বলুন';

  @override
  String calmCall(String name) {
    return '$name-কে কল করুন';
  }

  @override
  String get calmKindFamily => 'পরিবার';

  @override
  String get calmKindEmergency => 'জরুরি যোগাযোগ';

  @override
  String get calmKindDoctor => 'ডাক্তার';

  @override
  String get calmNoContacts =>
      'এখনো কোনো ফোন নম্বর সেভ করা নেই। পরিবার অ্যাপে নম্বর যোগ করতে পারবে।';

  @override
  String get calmOffline => 'অফলাইন: সেভ করা নম্বর দেখানো হচ্ছে।';

  @override
  String get calmEntryTitle => 'মন অস্থির লাগছে?';

  @override
  String get calmEntryBody =>
      'চলুন, এক মিনিট একসাথে ধীরে শ্বাস নিই, আর আজকের দিন-তারিখটা দেখে নিই।';

  @override
  String get calmEntryEveningTitle => 'সন্ধ্যা হয়ে এসেছে';

  @override
  String get calmEntryEveningBody =>
      'দিনের শেষে একটু অস্থির লাগা স্বাভাবিক। চলুন, একসাথে ধীরে শ্বাস নিই।';

  @override
  String get calmEntryButton => 'শান্ত হোন';

  @override
  String get calmOpenBreathing => 'শ্বাসের ব্যায়াম করুন';

  @override
  String get chatPromptReminisce => 'পুরনো দিনের গল্প করি';

  @override
  String get reminisceEntryTitle => 'পুরনো দিনের গল্প';

  @override
  String get reminisceEntryBody =>
      'চলুন, আপনার নিজের স্মৃতি আর ছবি নিয়ে একটু গল্প করি।';

  @override
  String get reminisceEntryButton => 'গল্প শুরু করুন';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageToggleLabel => 'অ্যাপের ভাষা';

  @override
  String get authTagline => 'স্মৃতি ও সেবার ডিজিটাল সঙ্গী';

  @override
  String get authTabSignIn => 'লগইন';

  @override
  String get authTabSignUp => 'নিবন্ধন';

  @override
  String get authWelcomeTitle => 'স্বাগতম';

  @override
  String get authWelcomeSubtitle => 'আপনার অ্যাকাউন্টে প্রবেশ করতে তথ্য দিন';

  @override
  String get authEmailLabel => 'ইমেইল অ্যাড্রেস';

  @override
  String get authEmailHint => 'name@caremind.app';

  @override
  String get authPasswordLabel => 'পাসওয়ার্ড';

  @override
  String get authShowPassword => 'পাসওয়ার্ড দেখান';

  @override
  String get authHidePassword => 'পাসওয়ার্ড লুকান';

  @override
  String get authForgotPassword => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get authSignInButton => 'লগইন করুন';

  @override
  String get authNoAccount => 'অ্যাকাউন্ট নেই?';

  @override
  String get authCreateAccountLink => 'নতুন অ্যাকাউন্ট তৈরি করুন';

  @override
  String get authHaveAccount => 'ইতিমধ্যে অ্যাকাউন্ট আছে?';

  @override
  String get authSignInLink => 'লগইন করুন';

  @override
  String get authSignUpTitle => 'নতুন অ্যাকাউন্ট তৈরি';

  @override
  String get authSignUpSubtitle => 'আপনার ভূমিকার প্রয়োজনীয় তথ্য প্রদান করুন';

  @override
  String get authRoleQuestion => 'আপনার ভূমিকা নির্বাচন করুন:';

  @override
  String get authRoleCaregiver => 'সেবাকারী';

  @override
  String get authRoleElderly => 'বয়োজ্যেষ্ঠ';

  @override
  String get authRoleCaregiverInfo =>
      'পরিচর্যাকারী হিসেবে পরিবারের সদস্যদের ওষুধ ও বিভ্রান্তি ট্র্যাক করতে পারবেন।';

  @override
  String get authRoleElderlyInfo =>
      'বয়োজ্যেষ্ঠ হিসেবে যোগ দিতে সেবাকারীর ফ্যামিলি কোড দিয়ে নিবন্ধন সম্পন্ন করুন।';

  @override
  String get authFirstNameLabel => 'প্রথম নাম *';

  @override
  String get authFirstNameHint => 'যেমন: নিরা';

  @override
  String get authLastNameLabel => 'শেষ নাম';

  @override
  String get authLastNameHint => 'যেমন: রহমান';

  @override
  String get authSignUpEmailLabel => 'ইমেইল অ্যাড্রেস *';

  @override
  String get authSignUpEmailHint => 'example@caremind.app';

  @override
  String get authSignUpPasswordLabel => 'পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর) *';

  @override
  String get authCaregiverPhoneLabel => 'জরুরি ফোন নম্বর (অ্যালার্টের জন্য) *';

  @override
  String get authPhoneHint => '017XXXXXXXX';

  @override
  String get authRelationshipLabel => 'বয়োজ্যেষ্ঠের সাথে সম্পর্ক';

  @override
  String get authRelationshipHint => 'যেমন: সন্তান, মেয়ে, নাতি, সেবিকা';

  @override
  String get authCareSpaceLabel => 'পরিবার / কেয়ার স্পেস নাম';

  @override
  String get authCareSpaceHint => 'যেমন: রহমান পরিবার';

  @override
  String authDefaultCareSpaceName(String name) {
    return '$name পরিবার';
  }

  @override
  String get authAgeLabel => 'বয়স (বছর) *';

  @override
  String get authAgeHint => 'যেমন: ৭২';

  @override
  String get authEmergencyContactLabel => 'জরুরি সেবাকারীর নম্বর *';

  @override
  String get authMedicalConditionLabel => 'স্মৃতি বা শারীরিক অবস্থা';

  @override
  String get authMedicalConditionHint =>
      'যেমন: মৃদু স্মৃতিভ্রম, প্রাথমিক ডিমেনশিয়া';

  @override
  String get authFamilyCodeLabel => 'পারিবারিক কানেক্ট কোড *';

  @override
  String get authFamilyCodeHint =>
      'সেবাকারীর শেয়ার করা কোড দিন (যেমন: CARE-7KQ2PM)';

  @override
  String get authSignUpButton => 'নিবন্ধন সম্পন্ন করুন';

  @override
  String get authFooter => 'CareMind v1.0 • BUBT Capstone Project';

  @override
  String get authErrorMissingCredentials => 'ইমেইল এবং পাসওয়ার্ড উভয়ই আবশ্যক';

  @override
  String get authErrorWrongCredentials =>
      'ভুল ইমেইল বা পাসওয়ার্ড। অনুগ্রহ করে সঠিক তথ্য দিন।';

  @override
  String get authErrorLocked =>
      'অতিরিক্ত ভুল প্রচেষ্টার কারণে অ্যাকাউন্টটি সাময়িকভাবে লক হয়েছে (১৫ মিনিট অপেক্ষা করুন)';

  @override
  String get authErrorDeactivated =>
      'অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে। অ্যাডমিনের সাথে যোগাযোগ করুন।';

  @override
  String get authErrorFirstName => 'অনুগ্রহ করে আপনার নাম প্রদান করুন';

  @override
  String get authErrorSignUpCredentials =>
      'ইমেইল এবং পাসওয়ার্ড উভয়ই পূরণ করুন';

  @override
  String get authErrorInvalidEmail =>
      'সঠিক ইমেইল ফরম্যাট দিন (যেমন: name@example.com)';

  @override
  String get authErrorShortPassword => 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে';

  @override
  String get authErrorCaregiverPhone =>
      'জরুরি সতর্কবার্তা পাওয়ার জন্য সেবাকারীর ফোন নম্বর আবশ্যক';

  @override
  String get authErrorAge => 'বয়োজ্যেষ্ঠের বয়স প্রদান করা আবশ্যক';

  @override
  String get authErrorEmergencyContact =>
      'জরুরি যোগাযোগ বা সেবাকারীর নম্বর প্রদান করা আবশ্যক';

  @override
  String get authErrorFamilyCode =>
      'বয়োজ্যেষ্ঠ নিবন্ধনের জন্য ফ্যামিলি কানেক্ট কোড আবশ্যক';

  @override
  String get authResetTitle => 'পাসওয়ার্ড পুনরুদ্ধার';

  @override
  String get authResetIntro =>
      'আপনার নিবন্ধিত ইমেইল অ্যাড্রেস লিখুন। এরপর OTP কোড অথবা ফোন ও ফ্যামিলি কোড দিয়ে পাসওয়ার্ড রিসেট করতে পারবেন।';

  @override
  String get authResetCodeToEmail =>
      'আপনার ইমেইলে ৬-অঙ্কের ভেরিফিকেশন কোড পাঠানো হয়েছে।';

  @override
  String get authResetCodeToCaregiver =>
      'আপনার কেয়ারগিভারের অ্যাপে ৬-অঙ্কের কোড পাঠানো হয়েছে, অথবা নিবন্ধিত ফোন ও ফ্যামিলি কোড দিয়ে রিসেট করুন।';

  @override
  String get authResetPhoneOnly =>
      'আপনার নিবন্ধিত ফোন নম্বর ও ফ্যামিলি কোড (CARE-XXXXXX) দিয়ে পরিচয় যাচাই করুন।';

  @override
  String get authResetUseCode => 'OTP কোড';

  @override
  String get authResetUsePhone => 'ফোন + কোড';

  @override
  String get authResetCodeLabel => '৬-অঙ্কের OTP কোড *';

  @override
  String get authResetCodeHint => '123456';

  @override
  String get authResetPhoneLabel => 'নিবন্ধিত ফোন নম্বর *';

  @override
  String get authResetFamilyCodeLabel => 'ফ্যামিলি কানেক্ট কোড *';

  @override
  String get authResetFamilyCodeHint => 'CARE-XXXXXX';

  @override
  String get authResetNewPasswordLabel => 'নতুন পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর) *';

  @override
  String get authResetConfirmPasswordLabel => 'নতুন পাসওয়ার্ড নিশ্চিত করুন *';

  @override
  String get authResetContinue => 'পরবর্তী ধাপ';

  @override
  String get authResetSubmit => 'পাসওয়ার্ড পরিবর্তন';

  @override
  String get authResetInvalidEmail => 'সঠিক ইমেইল লিখুন';

  @override
  String get authResetPasswordMismatch => 'দুটি পাসওয়ার্ড মেলেনি';

  @override
  String get authResetMissingCode => 'OTP কোড প্রদান করুন';

  @override
  String get authResetMissingPhone => 'ফোন নম্বর ও ফ্যামিলি কোড উভয়ই দিন';

  @override
  String get authResetDone =>
      'পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে! নতুন পাসওয়ার্ড দিয়ে লগইন করুন।';

  @override
  String get languageBanglaShort => 'বাং';

  @override
  String get languageEnglishShort => 'EN';

  @override
  String get authErrorRoleWithoutApp =>
      'এই ধরনের অ্যাকাউন্ট দিয়ে এখনো মোবাইল অ্যাপ ব্যবহার করা যায় না।';

  @override
  String get refresh => 'রিফ্রেশ';

  @override
  String get alertsTitle => 'জরুরি অ্যালার্ট কেন্দ্র';

  @override
  String get alertsUnknownPerson => 'প্রবীণ সদস্য';

  @override
  String get alertsUnknownTopic => 'বিষয়';

  @override
  String get alertsUnknownMedicine => 'ওষুধ';

  @override
  String get alertsOneDose => '১ ডোজ';

  @override
  String alertsSosTitle(String name) {
    return 'জরুরি সাহায্য বার্তা ($name)';
  }

  @override
  String alertsConfusionTitle(String topic) {
    return 'স্মৃতি বিভ্রান্তি অ্যালার্ট: $topic';
  }

  @override
  String alertsMissedTitle(String medicine) {
    return 'মিসড ওষুধ: $medicine';
  }

  @override
  String alertsConfusionDetail(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'গত ২৪ ঘণ্টায় একই বিষয়ে $countString বার প্রশ্ন করেছেন। ডিমেনশিয়া/স্মৃতিবিলোপ সংক্রান্ত লক্ষণ হতে পারে।';
  }

  @override
  String alertsMissedDetail(String name, String medicine, String dosage) {
    return '$name-এর \"$medicine\" ($dosage) সেবনের সময় অতিক্রান্ত হয়েছে।';
  }

  @override
  String get alertsStatusActive => 'সক্রিয় নোটিফিকেশন • জরুরি মনোযোগ প্রয়োজন';

  @override
  String get alertsStatusResolved => 'এই অ্যালার্টটির সমাধান করা হয়েছে';

  @override
  String get alertsCall => 'কল';

  @override
  String get alertsAcknowledge => 'ব্যবস্থা গ্রহণ করুন';

  @override
  String get alertsAcknowledged => 'অ্যালার্টটি গ্রহণ করা হয়েছে';

  @override
  String get alertsEmptyTitle => 'সব নিরাপদ • কোনো সক্রিয় অ্যালার্ট নেই';

  @override
  String get alertsEmptyBody =>
      'বয়োজ্যেষ্ঠরা কোনো SOS চাপলে বা স্মৃতি বিভ্রান্তি দেখা দিলে এখানে তাৎক্ষণিক অ্যালার্ট পাবেন।';

  @override
  String get alertsNotFound => 'এই অ্যালার্টটি আর পাওয়া যাচ্ছে না।';

  @override
  String get sosBadge => 'জরুরি SOS অ্যালার্ম';

  @override
  String get sosBody =>
      'সাহায্য চেয়ে জরুরি বোতাম চেপেছেন! অবিলম্বে রোগীর সাথে যোগাযোগ করুন অথবা সাহায্য নিশ্চিত করুন।';

  @override
  String sosCall(String phone) {
    return 'সরাসরি কল করুন ($phone)';
  }

  @override
  String get sosStop => 'অ্যালার্ম বন্ধ করুন ও সাহায্য নিশ্চিত করুন';

  @override
  String get sosLater => 'এখন শব্দ বন্ধ করুন';

  @override
  String get sosNotificationTitle => '🚨 জরুরি SOS সতর্কতা!';

  @override
  String sosNotificationBody(String name) {
    return '$name জরুরি সাহায্য চেয়েছেন! দ্রুত ব্যবস্থা নিন।';
  }

  @override
  String get resetCodeTitle => 'পাসওয়ার্ড রিসেট কোড';

  @override
  String resetCodeBody(String name) {
    return '$name পাসওয়ার্ড রিসেট করতে চেয়েছেন। তাঁকে এই কোডটি বলুন (১৫ মিনিট মেয়াদ):';
  }

  @override
  String get resetCodeCopy => 'কোড কপি করুন';

  @override
  String get resetCodeCopied => 'কোড কপি হয়েছে';

  @override
  String get medicalCardTitle => 'জরুরি মেডিকেল কার্ড (ICE)';

  @override
  String get medicalCardSubtitle =>
      'ইন কেস অব ইমার্জেন্সি (জরুরি মুহূর্তে অ্যাক্সেসযোগ্য)';

  @override
  String medicalCardYears(int age) {
    final intl.NumberFormat ageNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String ageString = ageNumberFormat.format(age);

    return '$ageString বছর';
  }

  @override
  String medicalCardBloodGroup(String group) {
    return 'রক্তের গ্রুপ $group';
  }

  @override
  String get medicalCardAllergies => 'অ্যালার্জি ও ড্রাগ রিয়্যাকশন';

  @override
  String get medicalCardConditions => 'বিদ্যমান শারীরিক কন্ডিশন';

  @override
  String get medicalCardNotes => 'চিকিৎসা নোট ও বিশেষ যত্ন';

  @override
  String get medicalCardContacts => 'জরুরি যোগাযোগ';

  @override
  String get medicalCardFamilyContact => 'পারিবারিক যোগাযোগ';

  @override
  String get medicalCardDoctor => 'পারিবারিক চিকিৎসক';

  @override
  String medicalCardDoctorName(String name) {
    return 'ডা. $name';
  }

  @override
  String get medicalCardNoContacts =>
      'কোনো জরুরি ফোন নম্বর যোগ করা হয়নি। প্রোফাইল থেকে সেট করুন।';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabMedicine => 'ওষুধ';

  @override
  String get tabMemory => 'স্মৃতি';

  @override
  String get tabMore => 'আরও';

  @override
  String get dashboardTitle => 'কেয়ারগিভার ড্যাশবোর্ড';

  @override
  String dashboardWelcome(String name) {
    return 'স্বাগতম, $name';
  }

  @override
  String get dashboardCaregiverFallback => 'সেবাকারী';

  @override
  String get assistantTooltip => 'ভয়েস AI সহকারী';

  @override
  String dashboardAlertsBanner(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString টি জরুরি অ্যালার্ট সক্রিয়!',
    );
    return '$_temp0';
  }

  @override
  String get dashboardAlertsBannerHint =>
      'এখনই দেখতে ও ব্যবস্থা নিতে ট্যাপ করুন';

  @override
  String get dashboardAiFallback => 'এআই ইঞ্জিন ফলব্যাক মোডে চলছে';

  @override
  String get dashboardOffline =>
      'সংরক্ষিত তথ্য দেখানো হচ্ছে। আবার চেষ্টা করতে নিচে টানুন।';

  @override
  String get dashboardElderlyMember => 'বয়োজ্যেষ্ঠ সদস্য';

  @override
  String dashboardFamilyCode(String code) {
    return 'ফ্যামিলি কোড $code, কপি করতে ট্যাপ করুন';
  }

  @override
  String dashboardFamilyCodeCopied(String code) {
    return 'ফ্যামিলি কোড কপি হয়েছে: $code';
  }

  @override
  String get dashboardMedicalId => 'মেডিকেল কার্ড';

  @override
  String get dashboardNoElderly =>
      'এখনো কোনো বয়োজ্যেষ্ঠ সদস্য যুক্ত হননি। ফ্যামিলি কোড দিয়ে তাঁকে যুক্ত করুন।';

  @override
  String get metricMedsTaken => 'ওষুধ সম্পন্ন';

  @override
  String get metricMedsPending => 'বাকি ওষুধ';

  @override
  String get metricTodayDoses => 'আজকের ডোজ';

  @override
  String get metricMemories => 'মোট স্মৃতি';

  @override
  String get metricSavedMemories => 'সংরক্ষিত স্মৃতি';

  @override
  String get metricAlerts => 'সক্রিয় অ্যালার্ট';

  @override
  String get metricNeedsAttention => 'জরুরি সতর্কতা';

  @override
  String get toolReminders => 'রিমাইন্ডার';

  @override
  String get toolReport => 'রিপোর্ট';

  @override
  String get toolAssistant => 'AI সহকারী';

  @override
  String toolTeam(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'সদস্য ($countString)';
  }

  @override
  String get dailySummaryTitle => 'দৈনিক এআই সারাংশ';

  @override
  String get healthRemindersTitle => 'দৈনিক স্বাস্থ্য রিমাইন্ডার';

  @override
  String get manage => 'পরিচালনা';

  @override
  String get latestMemoriesTitle => 'সাম্প্রতিক স্মৃতিসমূহ';

  @override
  String get viewAll => 'সব দেখুন';

  @override
  String get noMemoriesYet => 'কোনো স্মৃতি এখনও যুক্ত করা হয়নি।';

  @override
  String get medicineManagerTitle => 'ওষুধ ব্যবস্থাপনা';

  @override
  String get memoryBankTitle => 'স্মৃতি ব্যাংক';

  @override
  String get moreTitle => 'আরও অপশন';

  @override
  String get moreCareSpaceFallback => 'পরিবার কেয়ার স্পেস';

  @override
  String moreRoleLine(String space) {
    return '$space • সেবাকারী';
  }

  @override
  String get moreEditProfile => 'প্রোফাইল সম্পাদনা';

  @override
  String get moreSectionCare => 'পরিবার ও পরিচর্যা';

  @override
  String get moreElderlyProfile => 'বয়োজ্যেষ্ঠ প্রোফাইল';

  @override
  String get moreElderlyProfileSub =>
      'সংযুক্ত বয়োজ্যেষ্ঠের বিবরণ ও স্বাস্থ্য তথ্য';

  @override
  String get moreMembers => 'কেয়ার স্পেস সদস্যবৃন্দ';

  @override
  String get moreMembersSub => 'পরিবারের সদস্য ও কেয়ারগিভার তালিকা';

  @override
  String get moreAlerts => 'জরুরি অ্যালার্ট কেন্দ্র';

  @override
  String get moreAlertsSub => 'মিসড ওষুধ ও জরুরি সতর্কবার্তা';

  @override
  String get moreSectionSchedule => 'শিডিউল ও ক্লিনিক্যাল রিপোর্ট';

  @override
  String get moreReminders => 'স্বাস্থ্য রিমাইন্ডার ও অ্যালার্ম';

  @override
  String get moreRemindersSub => 'রিমাইন্ডার দেখুন, যোগ করুন ও পরিচালনা করুন';

  @override
  String get moreReport => 'ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট';

  @override
  String get moreReportSub => 'ওষুধ সেবনের হিস্ট্রি ও সারাংশ';

  @override
  String get moreSectionAccount => 'অ্যাকাউন্ট ও নিরাপত্তা';

  @override
  String get moreProfile => 'আমার প্রোফাইল ও পাসওয়ার্ড পরিবর্তন';

  @override
  String get moreProfileSub => 'ব্যক্তিগত তথ্য ও নিরাপত্তা সেটিংস';

  @override
  String get moreSignOut => 'লগআউট করুন';

  @override
  String get moreSignOutSub => 'ডিভাইস থেকে নিরাপদে প্রস্থান করুন';

  @override
  String get moreFooter => 'কেয়ারমাইন্ড • এআই চালিত ডিজিটাল পরিচর্যা সহকারী';

  @override
  String moreAlertsBadge(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি সক্রিয় অ্যালার্ট';
  }

  @override
  String get signOutTitle => 'লগআউট নিশ্চিতকরণ';

  @override
  String get signOutBody =>
      'আপনি কি নিশ্চিত যে আপনি CareMind অ্যাপ থেকে লগআউট করতে চান?';

  @override
  String get signOutConfirm => 'লগআউট করুন';

  @override
  String get medicinesEmptyTitle => 'কোনো ওষুধ তালিকাভুক্ত নেই';

  @override
  String get medicinesEmptyBody =>
      'নতুন প্রেসক্রিপশনের ওষুধ যোগ করতে নিচের বাটনে চাপ দিন।';

  @override
  String get medicineNew => 'নতুন ওষুধ';

  @override
  String get medicineAddTitle => 'নতুন ওষুধ যোগ করুন';

  @override
  String get medicineEditTitle => 'ওষুধ সম্পাদনা করুন';

  @override
  String get medicineWhoFor => 'কার জন্য? বেছে নিন';

  @override
  String get medicineNameLabel => 'ওষুধের নাম';

  @override
  String get medicineNameHint => 'যেমন: Napa Extra, Seclo 20mg';

  @override
  String get medicineDosageLabel => 'ডোজ / পরিমাণ';

  @override
  String get medicineDosageDefault => '১টি ট্যাবলেট (খাওয়ার পরে)';

  @override
  String get medicineInstructionsLabel => 'নির্দেশনা (ঐচ্ছিক)';

  @override
  String get medicineTimesLabel => 'খাওয়ার সময়সূচি';

  @override
  String get medicineAddTime => 'সময় যোগ';

  @override
  String medicineChangeTime(String time) {
    return 'সময় $time পরিবর্তন করুন';
  }

  @override
  String medicineRemoveTime(String time) {
    return 'সময় $time বাদ দিন';
  }

  @override
  String get medicineSave => 'সংরক্ষণ করুন';

  @override
  String get medicineSaveChanges => 'আপডেট সংরক্ষণ করুন';

  @override
  String get medicineErrorName => 'ওষুধের নাম লিখুন';

  @override
  String get medicineErrorPerson => 'ওষুধটি কার জন্য, আগে বেছে নিন';

  @override
  String get medicineSaved => 'ওষুধ ও সময়সূচি সফলভাবে যুক্ত করা হয়েছে';

  @override
  String get medicineSavedWithAlarm => 'নতুন ওষুধ যোগ ও অ্যালার্ম সেট হয়েছে।';

  @override
  String get medicineQueued =>
      'অফলাইনে সংরক্ষিত হয়েছে — নেট এলে সার্ভারে যুক্ত হবে।';

  @override
  String get medicineUpdated => 'ওষুধের তথ্য আপডেট হয়েছে';

  @override
  String get medicineDeleteTitle => 'ওষুধ মুছে ফেলবেন?';

  @override
  String medicineDeleteBody(String name) {
    return '\"$name\" ওষুধটি তালিকা ও শিডিউল থেকে মুছে ফেলা হবে।';
  }

  @override
  String get medicineDelete => 'মুছুন';

  @override
  String get medicineDeleted => 'ওষুধ মুছে ফেলা হয়েছে';

  @override
  String get medicineEdit => 'সম্পাদনা করুন';

  @override
  String get medicineActions => 'এডিট / ডিলিট';

  @override
  String get medicineNoElderly =>
      'প্রথমে কেয়ার স্পেসে একজন বয়োজ্যেষ্ঠ সদস্য যুক্ত করুন';

  @override
  String get medicineNoDosage => 'ডোজ উল্লেখ নেই';

  @override
  String get medicineNotFound => 'এই ওষুধটি আর তালিকায় নেই।';

  @override
  String get medicineOfflineChange => 'অফলাইনে ওষুধ এডিট বা ডিলিট করা যাবে না।';

  @override
  String get todayMedicinesTitle => 'আজকের ওষুধের তালিকা';

  @override
  String get todayMedicinesEmpty => 'আজকের কোনো ওষুধ নেই';

  @override
  String get offlineCachedBanner => 'অফলাইন মোড: সংরক্ষিত ডেটা দেখানো হচ্ছে';

  @override
  String doseDosage(String dosage) {
    return 'ডোজ: $dosage';
  }

  @override
  String doseTime(String time) {
    return 'সময়: $time';
  }

  @override
  String get doseStatusPending => 'বাকি আছে';

  @override
  String get doseStatusWaiting => 'সিঙ্ক অপেক্ষমাণ';

  @override
  String get doseStatusTaken => 'খাওয়া হয়েছে';

  @override
  String get doseStatusTakenLate => 'দেরিতে খাওয়া';

  @override
  String get doseStatusSkipped => 'বাদ দেওয়া হয়েছে';

  @override
  String get doseStatusMissed => 'মিস হয়েছে';

  @override
  String get doseTake => 'খেয়েছি';

  @override
  String get doseSkip => 'বাদ দিন';

  @override
  String get doseTookLate => 'দেরিতে খেয়েছি';

  @override
  String get doseRecorded => 'রেকর্ড করা হয়েছে';

  @override
  String get doseRecordedOffline =>
      'ফোনে লিখে রাখা হলো। ইন্টারনেট এলে পরিবার জানতে পারবে।';

  @override
  String get doseNotRecorded => 'রেকর্ড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get doseNotFound => 'এই ডোজটি আজকের তালিকায় আর নেই।';

  @override
  String get remindersTitle => 'স্বাস্থ্য রিমাইন্ডার';

  @override
  String remindersActive(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি সক্রিয়';
  }

  @override
  String get remindersEmpty => 'কোনো সক্রিয় রিমাইন্ডার নেই';

  @override
  String get remindersEmptyCaregiver =>
      'এখনো কোনো রিমাইন্ডার সংরক্ষিত নেই। নিচের বাটন দিয়ে নতুন রিমাইন্ডার যোগ করুন।';

  @override
  String get reminderNew => 'নতুন রিমাইন্ডার';

  @override
  String get reminderAddTitle => 'নতুন রিমাইন্ডার যোগ করুন';

  @override
  String get reminderEditTitle => 'রিমাইন্ডার সম্পাদনা';

  @override
  String get reminderFor => 'কার জন্য রিমাইন্ডার';

  @override
  String get reminderEveryone => 'সব বয়োজ্যেষ্ঠ (সবার জন্য)';

  @override
  String get reminderTitleLabel => 'রিমাইন্ডার বিষয়';

  @override
  String get reminderTitleHint => 'কী বিষয়ে মনে করিয়ে দিতে হবে?';

  @override
  String get reminderTimeLabel => 'সময় নির্ধারণ';

  @override
  String get reminderRepeatLabel => 'পুনরাবৃত্তি';

  @override
  String get repeatDaily => 'প্রতিদিন';

  @override
  String get repeatWeekly => 'সাপ্তাহিক';

  @override
  String get repeatOnce => 'শুধুমাত্র একবার';

  @override
  String get reminderSuggestions => 'নমুনা রিমাইন্ডার তালিকা';

  @override
  String get reminderSuggestBloodPressure => 'রক্তচাপ পরিমাপ করা';

  @override
  String get reminderSuggestSugar => 'ইনসুলিন ও ব্লাড সুগার টেস্ট';

  @override
  String get reminderSuggestWalk => 'বিকেলের হালকা হাঁটাহাঁটি';

  @override
  String get reminderSuggestWater => 'পর্যাপ্ত পানি পান করা';

  @override
  String get reminderSuggestCheckup => 'নিয়মিত স্বাস্থ্য পরীক্ষা';

  @override
  String get reminderSave => 'রিমাইন্ডার সংরক্ষণ করুন';

  @override
  String get reminderErrorTitle => 'অনুগ্রহ করে রিমাইন্ডারের বিষয় লিখুন';

  @override
  String get reminderErrorPerson => 'রিমাইন্ডারটি কার জন্য, আগে বেছে নিন';

  @override
  String get reminderSaved => 'রিমাইন্ডার সফলভাবে শিডিউল ও সেভ করা হয়েছে!';

  @override
  String get reminderQueued =>
      'অফলাইনে সেভ হয়েছে — নেট এলে সার্ভারে যুক্ত হবে।';

  @override
  String get reminderUpdated => 'রিমাইন্ডার আপডেট হয়েছে';

  @override
  String get reminderDeleteTitle => 'রিমাইন্ডার মুছে ফেলবেন?';

  @override
  String reminderDeleteBody(String title) {
    return 'আপনি কি \"$title\" রিমাইন্ডারটি বন্ধ করতে চান?';
  }

  @override
  String get reminderDeleted => 'রিমাইন্ডার মুছে ফেলা হয়েছে';

  @override
  String get reminderNotFound => 'এই রিমাইন্ডারটি আর সক্রিয় নেই।';

  @override
  String get reminderOfflineBanner =>
      'অফলাইন মোড: সংরক্ষিত রিমাইন্ডার দেখানো হচ্ছে';

  @override
  String get reminderDueTitle => 'রিমাইন্ডারের সময় হয়েছে';

  @override
  String get reminderDueOk => 'ঠিক আছে';

  @override
  String get memoryCategoryMedicine => 'ওষুধ';

  @override
  String get memoryCategoryObjectLocation => 'জিনিসের অবস্থান';

  @override
  String get memoryCategoryDocumentLocation => 'কাগজপত্রের অবস্থান';

  @override
  String get memoryCategoryAppointment => 'অ্যাপয়েন্টমেন্ট';

  @override
  String get memoryCategoryPerson => 'পরিচিত ব্যক্তি';

  @override
  String get memoryCategoryInstruction => 'নির্দেশনা';

  @override
  String get memoryCategoryHealth => 'স্বাস্থ্য';

  @override
  String get memoryCategoryFamily => 'পরিবার';

  @override
  String get memoryCategoryPersonalEvent => 'ব্যক্তিগত ঘটনা';

  @override
  String get memoryCategoryOther => 'অন্যান্য';

  @override
  String get memoryCategoryGeneral => 'সাধারণ';

  @override
  String get memoryCategoryAuto => 'স্বয়ংক্রিয় (এআই নির্ধারণ করবে)';

  @override
  String memoryFilterAll(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'সব স্মৃতি ($countString)';
  }

  @override
  String get memoriesEmpty => 'কোনো স্মৃতি সংরক্ষিত নেই';

  @override
  String get memoriesEmptyCategory => 'এই ক্যাটাগরিতে কোনো স্মৃতি নেই';

  @override
  String get memoriesEmptyBody =>
      'বয়োজ্যেষ্ঠরা কথা বললে বা আপনি নিচের বাটন থেকে নতুন স্মৃতি যোগ করলে তা এখানে জমা হবে।';

  @override
  String memoryFor(String name) {
    return 'জন্য: $name';
  }

  @override
  String get memoryByCaregiver => 'সেবাকারী যোগ করেছেন';

  @override
  String get memoryAdd => 'নতুন স্মৃতি যোগ করুন';

  @override
  String get memoryAddForElderly => 'বয়োজ্যেষ্ঠের জন্য স্মৃতি যোগ করুন';

  @override
  String get memoryAddHint => 'এআই এই তথ্য প্রবীণকে মনে করিয়ে দেবে';

  @override
  String get memoryWhoFor => 'কোন বয়োজ্যেষ্ঠের জন্য';

  @override
  String get memoryEveryone => 'সবাই (পুরো পরিবার)';

  @override
  String get memoryCategoryLabel => 'ক্যাটাগরি';

  @override
  String get memoryTextLabel => 'স্মৃতির বিবরণ';

  @override
  String get memoryTextHint =>
      'স্মৃতির বিবরণ লিখুন (যেমন: আলমারির দ্বিতীয় ড্রয়ারে আপনার চশমা ও পাসপোর্ট রাখা আছে)';

  @override
  String get memoryVoice => 'ভয়েস দিয়ে লিখুন';

  @override
  String get memoryVoiceStop => 'শোনা বন্ধ করুন';

  @override
  String get memoryVoiceUnavailable =>
      'ভয়েস ইনপুট পাওয়া যাচ্ছে না। অনুগ্রহ করে লিখে দিন।';

  @override
  String get memoryCamera => 'ছবি তুলুন';

  @override
  String get memoryGallery => 'গ্যালারি';

  @override
  String get memoryRemovePhoto => 'ছবি বাদ দিন';

  @override
  String get memorySave => 'মেমরিতে সংরক্ষণ করুন';

  @override
  String get memoryErrorEmpty => 'দয়া করে কিছু লিখুন বা ছবি যোগ করুন';

  @override
  String get memoryErrorPerson => 'স্মৃতিটি কার জন্য, আগে বেছে নিন';

  @override
  String get memoryErrorOfflinePhoto =>
      'অফলাইনে ছবি সংরক্ষণ করা যায় না। ছবিটি বাদ দিন অথবা নেট এলে আবার চেষ্টা করুন।';

  @override
  String get memorySavedForElderly =>
      'বয়োজ্যেষ্ঠের জন্য স্মৃতি সংরক্ষিত হয়েছে!';

  @override
  String get memorySaved => 'স্মৃতি সফলভাবে সংরক্ষিত হয়েছে!';

  @override
  String get memoryQueued =>
      'অফলাইনে সংরক্ষিত হয়েছে — নেট এলে সার্ভারে যুক্ত হবে।';

  @override
  String get memoryPhotoOnly => 'সংরক্ষিত ছবি';

  @override
  String get memoryEditTitle => 'স্মৃতি সম্পাদনা করুন';

  @override
  String get memoryUpdated => 'স্মৃতি আপডেট হয়েছে';

  @override
  String get memoryDeleteTitle => 'স্মৃতি মুছে ফেলবেন?';

  @override
  String get memoryDeleteBody => 'আপনি কি এই সংরক্ষিত স্মৃতিটি মুছে ফেলতে চান?';

  @override
  String get memoryDeleted => 'স্মৃতি মুছে ফেলা হয়েছে';

  @override
  String get memoryNotFound => 'এই স্মৃতিটি আর পাওয়া যাচ্ছে না।';

  @override
  String get memoryOfflineBanner => 'অফলাইন মোড: সংরক্ষিত স্মৃতি দেখানো হচ্ছে';

  @override
  String get memoryOpenPhoto => 'ছবি বড় করে দেখুন';

  @override
  String get timelineTitle => 'সংরক্ষিত স্মৃতিকথা';

  @override
  String get timelineEmpty => 'কোনো স্মৃতি এখনও সংরক্ষিত নেই';

  @override
  String get timelineWriteNew => 'নতুন স্মৃতি লিখুন';

  @override
  String get loadMoreMemories => 'আরও স্মৃতি দেখুন';

  @override
  String get loadMoreFailed => 'আরও আনা যায়নি। আবার চেষ্টা করতে ট্যাপ করুন।';

  @override
  String get recordTitle => 'স্মৃতি সংরক্ষণ করুন';

  @override
  String get recordQuestion => 'কী মনে রাখতে চান?';

  @override
  String get recordHint =>
      'মুখে বলুন বা লিখে রাখুন... যেমন: আমার চশমা টেবিলের ওপর রেখেছি।';

  @override
  String get recordExamples => 'নমুনা উদাহরণ:';

  @override
  String get recordExampleGlasses => 'আমার চশমা টেবিলের ড্রয়ারে রেখেছি';

  @override
  String get recordExampleKey => 'দরজার চাবি আলমারির উপরে আছে';

  @override
  String get recordExampleWater => 'প্রেসারের ওষুধ খাওয়ার পর পানি খেয়েছি';

  @override
  String get recordSave => 'সংরক্ষণ করুন';

  @override
  String get recordFromGallery => 'গ্যালারি থেকে';

  @override
  String get membersTitle => 'সদস্যবৃন্দ';

  @override
  String get membersSpaceFallback => 'আমাদের কেয়ার স্পেস';

  @override
  String membersTotal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'মোট সক্রিয় সদস্য: $countString জন';
  }

  @override
  String get familyCodeTitle => 'পারিবারিক কানেক্ট কোড';

  @override
  String get familyCodeCopy => 'কপি করুন';

  @override
  String get familyCodeHelp =>
      'নতুন কোনো সদস্য সাইন-আপ করার সময় এই কোডটি ব্যবহার করলে স্বয়ংক্রিয়ভাবে আপনার সাথে যুক্ত হতে পারবেন।';

  @override
  String get memberUserFallback => 'ব্যবহারকারী';

  @override
  String get memberActive => 'অ্যাক্টিভ সদস্য';

  @override
  String get roleElderly => 'বয়োজ্যেষ্ঠ';

  @override
  String get roleCaregiver => 'সেবাকারী';

  @override
  String get roleAdmin => 'অ্যাডমিন';

  @override
  String get roleMember => 'সদস্য';

  @override
  String get elderlyProfileTitle => 'বয়োজ্যেষ্ঠের প্রোফাইল';

  @override
  String get elderlyEditMedical => 'মেডিকেল তথ্য এডিট';

  @override
  String get elderlyAgeUnknown => 'বয়স সংরক্ষিত নয়';

  @override
  String elderlySpaceLine(String age, String space) {
    return '$age • কেয়ার স্পেস: $space';
  }

  @override
  String get careLevelIndependent => 'স্বাভাবিক ও স্বাধীন';

  @override
  String get careLevelReminders => 'নিয়মিত রিমাইন্ডার প্রয়োজন';

  @override
  String get careLevelFull => 'সার্বক্ষণিক নজরদারি প্রয়োজন';

  @override
  String get elderlyMedicalSection => 'চিকিৎসা ও স্বাস্থ্য পরিস্থিতি';

  @override
  String get elderlyCondition => 'প্রধান অবস্থা';

  @override
  String get elderlyBloodGroup => 'রক্তের গ্রুপ';

  @override
  String get elderlyAllergies => 'অ্যালার্জি';

  @override
  String get elderlyChronic => 'দীর্ঘমেয়াদী রোগ';

  @override
  String get elderlyEmail => 'ইমেইল ঠিকানা';

  @override
  String get elderlyPhone => 'ফোন নম্বর';

  @override
  String get elderlyContactsSection => 'জরুরি যোগাযোগ';

  @override
  String elderlyContactSelf(String name) {
    return '$name - বয়োজ্যেষ্ঠ';
  }

  @override
  String elderlyContactCaregiver(String name) {
    return '$name - সেবাকারী';
  }

  @override
  String get nationalEmergency => 'জাতীয় জরুরি সেবা';

  @override
  String get elderlyNoneTitle => 'কোনো বয়োজ্যেষ্ঠ সদস্য যুক্ত হননি';

  @override
  String get medicalEditTitle => 'মেডিকেল তথ্য এডিট';

  @override
  String get medicalEmergencyName => 'জরুরি যোগাযোগের নাম';

  @override
  String get medicalEmergencyPhone => 'জরুরি ফোন নম্বর';

  @override
  String get medicalDoctorName => 'প্রাথমিক চিকিৎসকের নাম';

  @override
  String get medicalDoctorPhone => 'চিকিৎসকের ফোন নম্বর';

  @override
  String get medicalNotes => 'চিকিৎসা নোট';

  @override
  String get medicalSaved => 'মেডিকেল তথ্য আপডেট হয়েছে।';

  @override
  String get reportTitle => 'ক্লিনিক্যাল অ্যাডহেরেন্স রিপোর্ট';

  @override
  String get reportChoosePerson => 'প্রবীণ সদস্য নির্বাচন করুন';

  @override
  String get reportPdf => 'অ্যাডহেরেন্স PDF ডাউনলোড করুন';

  @override
  String get reportPdfOpened => 'ক্লিনিক্যাল PDF রিপোর্ট ব্রাউজারে খোলা হয়েছে';

  @override
  String get reportPdfFailed =>
      'PDF ওপেন করতে সমস্যা হয়েছে। ইন্টারনেট চেক করুন।';

  @override
  String get reportLastWeek => '৭ দিনের রিপোর্ট';

  @override
  String get reportScoreTitle => '৭ দিনের ক্লিনিক্যাল অ্যাডহেরেন্স';

  @override
  String reportRate(int rate) {
    final intl.NumberFormat rateNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rateString = rateNumberFormat.format(rate);

    return '$rateString%';
  }

  @override
  String get reportExcellent => 'চমৎকার ও নিয়মিত';

  @override
  String get reportModerate => 'মাঝারি - তদারকি কাম্য';

  @override
  String get reportPoor => 'অনিয়মিত - যত্ন প্রয়োজন';

  @override
  String reportDoneOf(int taken, int total) {
    final intl.NumberFormat takenNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String takenString = takenNumberFormat.format(taken);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'সর্বমোট $totalString টি ডোজের মধ্যে $takenString টি সম্পন্ন হয়েছে';
  }

  @override
  String get reportScheduled => 'মোট শিডিউল';

  @override
  String get reportOnTime => 'সময়মতো গৃহীত';

  @override
  String get reportLate => 'দেরিতে গ্রহণ';

  @override
  String get reportMissed => 'মিসড ডোজ';

  @override
  String get reportAiTitle => 'এআই পরামর্শ ও পর্যবেক্ষণ';

  @override
  String get reportSafetyTitle => 'নিরাপত্তা ও মানসিক আচরণ (গত ৭ দিন)';

  @override
  String get reportConfusion => 'বিভ্রান্তি ঘটনা';

  @override
  String get reportSos => 'জরুরি অ্যালার্ট';

  @override
  String get reportDailyTitle => '৭ দিনের দৈনিক শিডিউল';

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

    return '$day: $totalStringটির মধ্যে $takenStringটি ডোজ নেওয়া হয়েছে';
  }

  @override
  String get reportLogsTitle => 'ওষুধ সেবনের লগ (বিগত ৭ দিন)';

  @override
  String reportLogsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString ডোজ';
  }

  @override
  String get reportLogsEmpty => 'বিগত ৭ দিনে কোনো ওষুধের লগ পাওয়া যায়নি';

  @override
  String get profileTitle => 'আমার প্রোফাইল';

  @override
  String profileSpaceLine(String space) {
    return 'কেয়ার স্পেস: $space';
  }

  @override
  String get profileSwitchSpace => 'ফ্যামিলি কোড বা সেবাকারী পরিবর্তন করুন';

  @override
  String get profilePersonalSection => 'ব্যক্তিগত তথ্য';

  @override
  String get profilePhoneLabel => 'ফোন নম্বর';

  @override
  String get profileEmailReadOnly => 'ইমেইল ঠিকানা (পরিবর্তনযোগ্য নয়)';

  @override
  String get profileHealthSection => 'স্বাস্থ্য ও কেয়ার লেভেল';

  @override
  String get profileCareLevel => 'কেয়ার লেভেল';

  @override
  String get profileNotesHint => 'যেমন: হালকা স্মৃতিভ্রম, উচ্চ রক্তচাপ';

  @override
  String get profileContactsSection => 'জরুরি যোগাযোগ ও চিকিৎসক';

  @override
  String get profilePasswordSection => 'পাসওয়ার্ড পরিবর্তন করুন (ঐচ্ছিক)';

  @override
  String get profilePasswordHide => 'বর্তমান পাসওয়ার্ড রাখুন';

  @override
  String get profileCurrentPassword => 'বর্তমান পাসওয়ার্ড';

  @override
  String get profileNewPassword => 'নতুন পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)';

  @override
  String get profileConfirmPassword => 'নতুন পাসওয়ার্ড নিশ্চিত করুন';

  @override
  String get profileSave => 'পরিবর্তন সংরক্ষণ করুন';

  @override
  String get profileSaved => 'প্রোফাইল আপডেট করা হয়েছে।';

  @override
  String get profileFirstNameMissing => 'নামের প্রথম অংশ আবশ্যক।';

  @override
  String get profilePasswordShort =>
      'নতুন পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';

  @override
  String get profilePasswordMismatch => 'নতুন পাসওয়ার্ড দুটি মিলছে না।';

  @override
  String get profileCurrentPasswordMissing =>
      'পাসওয়ার্ড পরিবর্তন করতে বর্তমান পাসওয়ার্ড দিন।';

  @override
  String get switchSpaceTitle => 'কেয়ার স্পেস পরিবর্তন';

  @override
  String get switchSpaceBody =>
      'নতুন সেবাকারীর কাছ থেকে পাওয়া ফ্যামিলি কানেক্ট কোডটি দিন। আপনার ওষুধ ও স্মৃতি আপনার সাথেই যাবে।';

  @override
  String get switchSpaceCode => 'নতুন ফ্যামিলি কোড';

  @override
  String get switchSpaceConfirm => 'স্থানান্তরিত হন';

  @override
  String get switchSpaceEmpty => 'ফ্যামিলি কোড দিন।';

  @override
  String get switchSpaceDone => 'নতুন কেয়ার স্পেসে স্থানান্তরিত হয়েছেন।';

  @override
  String get homeQuickGlasses => 'চশমা কোথায়?';

  @override
  String get homeQuickMedicines => 'আজ কি ওষুধ?';

  @override
  String get homeQuickHowAreYou => 'কেমন আছো?';

  @override
  String homeGreetingMorning(String name) {
    return 'শুভ সকাল, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'শুভ দুপুর, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'শুভ সন্ধ্যা, $name';
  }

  @override
  String homeGreetingNight(String name) {
    return 'শুভ রাত্রি, $name';
  }

  @override
  String get homeNameFallback => 'শ্রদ্ধেয় সদস্য';

  @override
  String get homeHelpPrompt => 'আজ আপনাকে কীভাবে সাহায্য করতে পারি?';

  @override
  String get homeVoiceTitle => 'সরাসরি কথা বলুন';

  @override
  String get homeVoiceHint => 'মাইক্রোফোনে চাপ দিয়ে প্রশ্ন করুন';

  @override
  String get homeVoiceButton => 'মাইক চেপে কথা বলুন';

  @override
  String get homeOpenChat => 'চ্যাট';

  @override
  String get homeServicesTitle => 'প্রয়োজনীয় সেবা';

  @override
  String get homeServiceMedicines => 'আজকের ওষুধ';

  @override
  String get homeServiceMedicinesSub => 'খাওয়া, এডিট ও ডিলিট';

  @override
  String get homeServiceRecord => 'স্মৃতি লিখুন';

  @override
  String get homeServiceRecordSub => 'ছবি বা ভয়েস নোট';

  @override
  String get homeServiceTimeline => 'সংরক্ষিত স্মৃতি';

  @override
  String get homeServiceTimelineSub => 'দেখুন, এডিট ও ডিলিট';

  @override
  String get homeServiceMedicalCard => 'মেডিকেল আইডি';

  @override
  String get homeServiceMedicalCardSub => 'রক্তের গ্রুপ ও ডাক্তার';

  @override
  String get homeMenuTooltip => 'মেনু';

  @override
  String get homeMedicalCardTooltip => 'জরুরি মেডিকেল আইডি';

  @override
  String homeDrawerRole(String name) {
    return '$name (বয়োজ্যেষ্ঠ)';
  }

  @override
  String get homeDrawerMedicalCardSub =>
      'রক্তের গ্রুপ, অ্যালার্জি ও জরুরি যোগাযোগ';

  @override
  String get homeDrawerProfileSub => 'নিজের তথ্য ও পাসওয়ার্ড পরিবর্তন';

  @override
  String get homeDrawerReminders => 'দৈনিক রিমাইন্ডার';

  @override
  String get homeDrawerRemindersSub => 'রিমাইন্ডার দেখুন, যোগ ও এডিট করুন';

  @override
  String get homeDrawerTimeline => 'স্মৃতি ও গুরুত্বপূর্ণ তথ্য';

  @override
  String get homeDrawerSignOutSub => 'অ্যাকাউন্ট থেকে প্রস্থান করুন';

  @override
  String get nextDoseTitle => 'পরবর্তী ওষুধের সময়';

  @override
  String nextDoseLine(String name, String time) {
    return '$name ($time)';
  }

  @override
  String get nextDoseTaken => 'ওষুধ খেয়েছি';

  @override
  String get nextDoseRecorded => 'ওষুধ খাওয়া সম্পন্ন হয়েছে! ভালো থাকুন।';

  @override
  String nextDoseMissed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'আজ $countStringটি ওষুধ সময়মতো খাওয়া হয়নি। দেরিতে খাওয়ার আগে সেবাকারী বা ডাক্তারের পরামর্শ নিন।';
  }

  @override
  String get nextDoseAllDone => 'আজকের কোনো ওষুধ বাকি নেই! আপনি সুস্থ আছেন।';

  @override
  String get nextDoseOffline => 'অফলাইন মোড: সংরক্ষিত ওষুধ দেখানো হচ্ছে';

  @override
  String get upcomingRemindersTitle => 'দৈনিক স্বাস্থ্য রিমাইন্ডার';

  @override
  String get upcomingRemindersManage => 'পরিচালনা';

  @override
  String get sosBannerTitle => 'জরুরি সাহায্য';

  @override
  String get sosBannerSub => 'বিপদ হলে এক চাপে পরিবারের কাছে বার্তা পাঠান';

  @override
  String get sosConfirmTitle => 'জরুরি সাহায্য চাইবেন?';

  @override
  String get sosConfirmBody =>
      'হ্যাঁ চাপলে আপনার সেবাকারী ও পরিবারের কাছে তাৎক্ষণিক অ্যালার্ট চলে যাবে।';

  @override
  String get sosSend => 'হ্যাঁ, সাহায্য পাঠান';

  @override
  String sosCallContact(String name) {
    return 'সরাসরি কল করুন: $name';
  }

  @override
  String get sosCancel => 'না, বাতিল করুন';

  @override
  String get sosSent =>
      'আপনার পরিবার ও সেবাকারীকে জরুরি অ্যালার্ট পাঠানো হয়েছে!';

  @override
  String get sosSentTitle => 'জরুরি সহায়তা';

  @override
  String get sosFailedOffline =>
      'ইন্টারনেট না থাকায় অ্যালার্ট পাঠানো যায়নি। সরাসরি ফোন কল করুন।';

  @override
  String get sosFailed => 'অ্যালার্ট পাঠানো যায়নি। সরাসরি ফোন কল করুন।';

  @override
  String get sosCallEmergency => '৯৯৯ এ কল করুন';

  @override
  String get adminTitle => 'কেয়ারমাইন্ড অ্যাডমিন';

  @override
  String get adminTabUsers => 'ইউজার্স';

  @override
  String get adminTabAudit => 'অডিট লগ';

  @override
  String get adminTabTemplates => 'প্রম্পট';

  @override
  String get adminRefresh => 'রিফ্রেশ';

  @override
  String get adminUsersEmpty => 'কোনো ব্যবহারকারী পাওয়া যায়নি।';

  @override
  String get adminSelf => 'আপনি নিজে';

  @override
  String get adminActive => 'সক্রিয়';

  @override
  String get adminInactive => 'নিষ্ক্রিয়';

  @override
  String adminUserEnabled(String name) {
    return '$name এর অ্যাকাউন্ট সক্রিয় করা হয়েছে।';
  }

  @override
  String adminUserDisabled(String name) {
    return '$name এর অ্যাকাউন্ট নিষ্ক্রিয় করা হয়েছে।';
  }

  @override
  String get adminStatusFailed => 'স্ট্যাটাস আপডেট ব্যর্থ হয়েছে।';

  @override
  String adminToggleLabel(String name) {
    return '$name এর অ্যাকাউন্ট সক্রিয়';
  }

  @override
  String get adminAuditEmpty => 'কোনো অডিট লগ রেকর্ড পাওয়া যায়নি।';

  @override
  String adminAuditBy(String admin, String target) {
    return 'অ্যাডমিন: $admin • টার্গেট: $target';
  }

  @override
  String get adminAuditSystem => 'সিস্টেম';

  @override
  String get adminTemplatesEmpty => 'কোনো প্রম্পট টেম্পলেট নেই।';

  @override
  String get adminTemplateEdit => 'টেম্পলেট এডিট করুন';

  @override
  String get adminTemplateText => 'টেম্পলেটের লেখা';

  @override
  String get adminTemplateEmpty => 'টেম্পলেটের লেখা খালি রাখা যাবে না।';

  @override
  String get adminTemplateSave => 'আপডেট করুন';

  @override
  String get adminTemplateSaved => 'টেম্পলেট আপডেট করা হয়েছে।';

  @override
  String adminDrawerRole(String name) {
    return '$name - অ্যাডমিন';
  }

  @override
  String get adminDrawerSignOutSub => 'অ্যাডমিন সেশন থেকে প্রস্থান করুন';

  @override
  String get brainTitle => 'মস্তিষ্কের ব্যায়াম';

  @override
  String get brainEntryBody =>
      'ছবি, সংখ্যা আর বার নিয়ে কয়েকটা সহজ প্রশ্ন। ধীরেসুস্থে উত্তর দিন।';

  @override
  String get brainStart => 'শুরু করুন';

  @override
  String get brainIntro =>
      'পাঁচটা সহজ প্রশ্ন। কোনো তাড়া নেই, সময় নিয়ে উত্তর দিন।';

  @override
  String brainProgress(int index, int total) {
    final intl.NumberFormat indexNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String indexString = indexNumberFormat.format(index);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$totalStringটির মধ্যে $indexString নম্বর প্রশ্ন';
  }

  @override
  String get brainAskOdd => 'কোনটা বাকিগুলোর চেয়ে আলাদা?';

  @override
  String get brainLook => 'এগুলো দেখে মনে রাখুন';

  @override
  String get brainLooked => 'দেখেছি';

  @override
  String get brainAskRemember => 'একটু আগে কোনটা দেখেছিলেন?';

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

    return '$aString + $bString কত হয়?';
  }

  @override
  String brainAskNextDay(String day) {
    return '$day-এর পরের দিন কী বার?';
  }

  @override
  String get brainRight => 'বাহ! একদম ঠিক।';

  @override
  String get brainTryAgain => 'এটা নয়। আরেকবার দেখুন।';

  @override
  String get brainNext => 'পরেরটা';

  @override
  String get brainFinish => 'শেষ করুন';

  @override
  String brainDone(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'খুব ভালো! আপনি $countStringটি প্রশ্ন শেষ করেছেন।';
  }

  @override
  String get brainAgain => 'আবার করুন';

  @override
  String get brainHome => 'হোমে ফিরুন';

  @override
  String get brainApple => 'আপেল';

  @override
  String get brainBanana => 'কলা';

  @override
  String get brainMango => 'আম';

  @override
  String get brainGrapes => 'আঙুর';

  @override
  String get brainCow => 'গরু';

  @override
  String get brainCat => 'বিড়াল';

  @override
  String get brainHen => 'মুরগি';

  @override
  String get brainFish => 'মাছ';

  @override
  String get brainBus => 'বাস';

  @override
  String get brainBicycle => 'সাইকেল';

  @override
  String get brainTrain => 'ট্রেন';

  @override
  String get brainBoat => 'নৌকা';

  @override
  String get activitiesTitle => 'সক্রিয়তা';

  @override
  String get activitiesStories => 'পুরনো দিনের গল্প';

  @override
  String get activitiesCalm => 'শান্ত থাকার জায়গা';

  @override
  String activitiesDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString দিন';
  }

  @override
  String get activitiesNone => 'এখনো নয়';

  @override
  String activitiesBrainScore(int correct, int total) {
    final intl.NumberFormat correctNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String correctString = correctNumberFormat.format(correct);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'প্রথমবারেই ঠিক: $totalStringটির মধ্যে $correctStringটি';
  }
}
