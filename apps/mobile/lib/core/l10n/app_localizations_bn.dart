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
  String get chatMessageCopy => 'লেখাটা কপি করুন';

  @override
  String get chatMessageCopied => 'কপি হয়েছে';

  @override
  String get chatMessageAskAgain => 'আবার জিজ্ঞেস করুন';

  @override
  String get chatMessageMissing => 'এই বার্তাটি আর চ্যাটে নেই।';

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
}
