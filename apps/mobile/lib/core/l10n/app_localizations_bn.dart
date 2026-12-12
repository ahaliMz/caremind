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
}
