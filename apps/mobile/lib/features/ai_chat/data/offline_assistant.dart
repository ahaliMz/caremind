import '../../../core/notifications/alarm_ids.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/storage/offline_store.dart';

/// On-device offline fallback assistant + shared AI side-effect helpers
/// so Elderly & Caregiver users get local answers, voice scheduling,
/// and direct SOS calls seamlessly.
class OfflineAiAssistant {
  /// Reads what the phone saved for offline use and queues what the person
  /// asks for while offline.
  OfflineAiAssistant(this._store);

  final OfflineStore _store;

  static String actionLabel(String? action, {bool isBn = true}) {
    switch (action) {
      case 'memory_saved':
        return isBn ? 'স্মৃতি সেভ হয়েছে' : 'Memory Saved';
      case 'medicine_added':
        return isBn ? 'নতুন ওষুধ সেভ হয়েছে' : 'Medicine Saved';
      case 'medicine_updated':
        return isBn ? 'ওষুধ আপডেট হয়েছে' : 'Medicine Updated';
      case 'medicine_deleted':
        return isBn ? 'ওষুধ মুছে ফেলা হয়েছে' : 'Medicine Deleted';
      case 'medicine_skipped':
        return isBn ? 'ওষুধ স্কিপ হয়েছে' : 'Medicine Skipped';
      case 'memory_updated':
        return isBn ? 'স্মৃতি আপডেট হয়েছে' : 'Memory Updated';
      case 'memory_deleted':
        return isBn ? 'স্মৃতি মুছে ফেলা হয়েছে' : 'Memory Deleted';
      case 'knowledge_answer':
        return isBn ? 'জ্ঞানভাণ্ডার উত্তর' : 'Knowledge Answer';
      case 'medicine_taken':
      case 'no_pending_medicine':
        return isBn ? 'ওষুধ আপডেট' : 'Medicine Updated';
      case 'reminder_created':
        return isBn ? 'রিমাইন্ডার সেট হয়েছে' : 'Reminder Scheduled';
      case 'reminder_updated':
        return isBn ? 'রিমাইন্ডার আপডেট হয়েছে' : 'Reminder Updated';
      case 'reminder_cancelled':
        return isBn ? 'রিমাইন্ডার বন্ধ হয়েছে' : 'Reminder Cancelled';
      case 'mood_recorded':
        return isBn ? 'মুড সংরক্ষিত হয়েছে' : 'Mood Saved';
      case 'calm_logged':
        return isBn ? 'শ্বাসের ব্যায়াম সম্পন্ন' : 'Breathing Logged';
      case 'alerts_acknowledged':
        return isBn ? 'অ্যালার্ট সমাধান হয়েছে' : 'Alerts Acknowledged';
      case 'profile_updated':
        return isBn ? 'প্রোফাইল আপডেট হয়েছে' : 'Profile Updated';
      case 'sos_triggered':
        return isBn ? 'জরুরি অ্যালার্ট পাঠানো হয়েছে' : 'SOS Alert Sent';
      case 'offer_call':
        return isBn ? 'জরুরি কল' : 'Quick Call';
      case 'navigate':
        return isBn ? 'নেভিগেশন' : 'Opening Screen';
      case 'ask_medicine_details':
        return isBn ? 'ওষুধ সেটআপ' : 'Medicine Setup';
      case 'ask_memory_details':
        return isBn ? 'স্মৃতি সংরক্ষণ' : 'Save Memory';
      case 'ask_reminder_details':
        return isBn ? 'রিমাইন্ডার সেটআপ' : 'Reminder Setup';
      case 'ask_target_elderly':
      case 'needs_clarification':
        return isBn ? 'সঠিক তথ্য নিশ্চিত করুন' : 'Clarification Needed';
      case 'reminisce':
        return isBn ? 'স্মৃতিচারণ' : 'Reminiscence';
      case 'chat':
        return isBn ? 'CareMind সহকারী' : 'CareMind Assistant';
      default:
        return isBn ? 'এআই উত্তর' : 'AI Answer';
    }
  }

  static Future<void> applyAiResponseActions(
    Map<String, dynamic> data, {
    bool isBn = true,
    bool scheduleOnDevice = true,
  }) async {
    if (!scheduleOnDevice) return;
    final action = data['action_taken']?.toString();
    if (action == 'reminder_created' && data['created_reminder'] is Map ||
        action == 'reminder_updated' && data['updated_reminder'] is Map) {
      final rem = Map<String, dynamic>.from(
        (data['created_reminder'] ?? data['updated_reminder']) as Map,
      );
      final parsed = NotificationService.parseTimeOfDay(
        rem['time_of_day']?.toString(),
      );
      final remId = rem['id'] is int
          ? rem['id'] as int
          : int.tryParse('${rem['id']}') ?? 0;
      if (parsed != null && remId > 0) {
        await NotificationService().cancelNotification(
          AlarmIds.reminder(remId),
        );
        await NotificationService().scheduleHealthReminder(
          reminderId: remId,
          title: rem['title']?.toString() ?? 'Health Reminder',
          hour: parsed.hour,
          minute: parsed.minute,
          repeatType: rem['repeat_type']?.toString() ?? 'daily',
          isBn: isBn,
        );
      }
    } else if (action == 'reminder_cancelled') {
      final remId = int.tryParse('${data['cancelled_reminder_id'] ?? 0}') ?? 0;
      if (remId > 0) {
        await NotificationService().cancelNotification(
          AlarmIds.reminder(remId),
        );
      }
    } else if (action == 'medicine_deleted' &&
        data['deleted_schedule_ids'] is List) {
      for (final rawId in data['deleted_schedule_ids'] as List) {
        final schedId = int.tryParse('$rawId') ?? 0;
        if (schedId > 0) {
          await NotificationService().cancelNotification(
            AlarmIds.medicine(schedId),
          );
        }
      }
    } else if ((action == 'medicine_added' && data['created_medicine'] is Map) ||
        (action == 'medicine_updated' && data['updated_medicine'] is Map)) {
      final med = Map<String, dynamic>.from(
        (data['created_medicine'] ?? data['updated_medicine']) as Map,
      );
      final medName = med['name']?.toString() ?? 'Medicine';
      final dosage = med['dosage']?.toString() ?? '1 dose';
      final scheds = (med['schedules'] is List)
          ? List.from(med['schedules'])
          : [];
      for (final s in scheds) {
        final schedId = int.tryParse('${s['schedule_id'] ?? 0}') ?? 0;
        final parsed = NotificationService.parseTimeOfDay(
          s['time_of_day']?.toString(),
        );
        if (schedId > 0 && parsed != null) {
          await NotificationService().cancelNotification(
            AlarmIds.medicine(schedId),
          );
          await NotificationService().scheduleMedicineReminder(
            id: AlarmIds.medicine(schedId),
            scheduleId: schedId,
            medicineName: medName,
            dosage: dosage,
            hour: parsed.hour,
            minute: parsed.minute,
            isBn: isBn,
          );
        }
      }
    }
  }

  /// Reads a spoken time such as "রাত ১০টায়", "সাড়ে নয়টায়", "বিকেল ৫টা", "8:30 pm".
  /// Returns null when the sentence contains no time.
  static ({int hour, int minute})? parseSpokenTime(String text) {
    const bnDigits = '০১২৩৪৫৬৭৮৯';
    var norm = normalizeBengali(text);
    for (var i = 0; i < 10; i++) {
      norm = norm.replaceAll(bnDigits[i], '$i');
    }
    const wordMap = {
      'এগারো': 11,
      'এগারটা': 11,
      'বারো': 12,
      'বারটা': 12,
      'দশ': 10,
      'নয়': 9,
      'নটা': 9,
      'আট': 8,
      'সাত': 7,
      'ছয়': 6,
      'পাঁচ': 5,
      'চার': 4,
      'তিন': 3,
      'দুই': 2,
      'এক': 1,
    };
    for (final entry in wordMap.entries) {
      norm = norm
          .replaceAll('সাড়ে ${entry.key}টায়', '${entry.value}:30টায়')
          .replaceAll('সাড়ে ${entry.key}টা', '${entry.value}:30টা')
          .replaceAll('সোয়া ${entry.key}টায়', '${entry.value}:15টায়')
          .replaceAll('সোয়া ${entry.key}টা', '${entry.value}:15টা')
          .replaceAll('${entry.key}টায়', '${entry.value}টায়');
    }
    final lower = norm.toLowerCase();
    final m =
        RegExp(
          r'(\d{1,2})(?::(\d{2}))?\s*(am|pm|টায়|টার|টা)',
          caseSensitive: false,
        ).firstMatch(lower) ??
        RegExp(
          r'(\d{1,2}):(\d{2})\s*(am|pm)?',
          caseSensitive: false,
        ).firstMatch(lower);
    if (m == null) {
      if (lower.contains('সকাল') || lower.contains('morning')) {
        return (hour: 8, minute: 0);
      }
      if (lower.contains('দুপুর') || lower.contains('noon')) {
        return (hour: 13, minute: 0);
      }
      if (lower.contains('বিকাল') ||
          lower.contains('বিকেল') ||
          lower.contains('সন্ধ্যা') ||
          lower.contains('evening')) {
        return (hour: 17, minute: 0);
      }
      if (lower.contains('রাত') || lower.contains('night')) {
        return (hour: 21, minute: 0);
      }
      return null;
    }
    var hour = int.tryParse(m.group(1) ?? '') ?? -1;
    final minute = int.tryParse(m.group(2) ?? '0') ?? 0;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    final ampm = (m.group(3) ?? '').toLowerCase();
    final evening = [
      'দুপুর',
      'বিকাল',
      'বিকেল',
      'সন্ধ্যা',
      'রাত',
    ].any(lower.contains);
    if ((ampm == 'pm' || evening) && hour < 12) hour += 12;
    if (lower.contains('রাত') && hour == 24) hour = 0;
    if (ampm == 'am' && hour == 12) hour = 0;
    if (hour > 23) hour = 0;
    return (hour: hour, minute: minute);
  }

  static String _normalizeToken(String word) {
    var w = word.toLowerCase().trim();
    const suffixes = [
      'গুলো',
      'গুলি',
      'টায়',
      'টার',
      'টির',
      'ের',
      'তে',
      'কে',
      'টা',
      'টি',
    ];
    for (final s in suffixes) {
      if (w.length > s.length + 1 && w.endsWith(s)) {
        return w.substring(0, w.length - s.length);
      }
    }
    if (w.length > 2 && (w.endsWith('ে') || w.endsWith('র'))) {
      return w.substring(0, w.length - 1);
    }
    return w;
  }

  static bool _hasQuestionForm(String text) {
    final lower = ' ${text.toLowerCase()} ';
    const markers = [
      '?',
      'কি ',
      ' কি',
      'কী',
      'কোথায়',
      'কোথায়',
      'কবে',
      'কখন',
      'কে ',
      ' কে',
      'কার ',
      'কোন ',
      'কত',
      'কেন',
      'বলো',
      'বলুন',
      'জানাও',
      'where',
      'what',
      'when',
      'who',
      'how',
      'which',
      'tell me',
      'is my',
    ];
    return markers.any((m) => lower.contains(m));
  }

  /// Bengali has two encodings for য়, ড় and ঢ় (one code point, or letter + nukta).
  /// Keyboards and speech recognisers differ, so input is converted to the
  /// decomposed (NFC) form used by every keyword in this file.
  static String normalizeBengali(String input) => input
      .replaceAll('\u09DF', '\u09AF\u09BC')
      .replaceAll('\u09DC', '\u09A1\u09BC')
      .replaceAll('\u09DD', '\u09A2\u09BC');

  Future<Map<String, dynamic>> handleQuery(
    String rawInput, {
    bool isBn = true,
    String? imageBase64,
  }) async {
    final text = normalizeBengali(rawInput.trim());
    if (imageBase64 != null && imageBase64.isNotEmpty) {
      final caption = text.isNotEmpty
          ? text
          : (isBn ? 'ছবিসহ স্মৃতি' : 'Photo memory');
      await _store.enqueue(QueueKey.memory, {
        'raw_text': caption,
        'image_data': imageBase64,
      });
      return {
        'answer': isBn
            ? 'ইন্টারনেট না থাকায় ছবিটি ফোনে স্মৃতি হিসেবে সেভ হয়েছে। নেট এলেই সার্ভারে যুক্ত হবে।'
            : 'Saved the photo memory offline. It will sync once you are back online.',
        'action_taken': 'memory_saved',
        'offline': true,
      };
    }
    final lower = text.toLowerCase();
    final contacts = await _store.read(CacheKey.careContacts);

    // 0. Small talk / Greetings / Time (works even 100% offline!)
    if ([
      'কেমন আছো',
      'কেমন আছেন',
      'কেমন আছ',
      'ভালো আছো',
      'how are you',
    ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি ভালো আছি, ধন্যবাদ! আপনি কেমন আছেন? কোনো ওষুধ, স্মৃতি বা সাহায্যের দরকার হলে আমাকে বলুন।'
            : "I'm doing great, thank you! How are you feeling today?",
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'কি করছো',
      'কী করছো',
      'কি করছ',
      'কী করছ',
      'কি করো',
      'কী করো',
      'কি করছেন',
      'what are you doing',
      'what r u doing',
      "what's up",
    ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি এখন আপনার সাথেই আছি এবং আপনার কথা শুনছি! যেকোনো কিছু জানতে, ওষুধ বা রিমাইন্ডার সেট করতে আমাকে বলতে পারেন। আপনি এখন কী করছেন?'
            : "I'm right here listening and ready to help you! Tell me if you need anything.",
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if (!lower.contains('ওষুধ') &&
        !lower.contains('খেয়েছি') &&
        [
          'খেয়েছো',
          'খেয়েছেন',
          'নাস্তা করেছ',
          'ভাত খেয়েছ',
          'have you eaten',
          'did you eat',
        ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি তো আপনার ডিজিটাল AI সহকারী — আমার খাবারের প্রয়োজন হয় না, তবে আশা করি আপনি সময়মতো খাবার ও পানি খেয়েছেন!'
            : "I'm an AI assistant so I don't eat, but I hope you've had a healthy meal!",
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'তুমি কোথায়',
      'কোথায় থাকো',
      'তোমার বাড়ি',
      'where do you live',
      'where are you',
    ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি আপনার এই CareMind অ্যাপের ভেতরেই থাকি, যাতে যখনই ডাকবেন তখনই সাহায্য করতে পারি!'
            : 'I live inside your CareMind app so I am always here whenever you need me!',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'আমি ভালো আছি',
      'ভালো আছি',
      'আলহামদুলিল্লাহ',
      'i am fine',
      'i am good',
    ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'শুনে খুব ভালো লাগলো! দোয়া করি সবসময় সুস্থ থাকুন। কোনো সাহায্য লাগলে বলবেন।'
            : 'Glad to hear that! Let me know anytime you need help.',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'হ্যালো',
      'হাই',
      'সালাম',
      'আসসালামু আলাইকুম',
      'hello',
      'hi ',
      'hey',
    ].any((p) => lower == p.trim() || lower.startsWith(p))) {
      return {
        'answer': isBn
            ? 'আসসালামু আলাইকুম / হ্যালো! আমি CareMind সহকারী। কীভাবে সাহায্য করতে পারি?'
            : 'Hello! I am CareMind assistant. How can I help you today?',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'ধন্যবাদ',
      'থ্যাংক',
      'thanks',
      'thank you',
    ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আপনাকেও অনেক ধন্যবাদ! সবসময় পাশে আছি।'
            : "You're very welcome!",
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'তুমি কে',
      'আপনি কে',
      'তোমার নাম',
      'who are you',
    ].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি CareMind AI — আপনার ব্যক্তিগত স্মৃতি ও স্বাস্থ্য সহকারী।'
            : 'I am CareMind AI, your personal health and memory assistant.',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if ([
      'কয়টা বাজে',
      'সময় কত',
      'আজ কি বার',
      'আজ কয় তারিখ',
      'what time',
      'what date',
    ].any((p) => lower.contains(p))) {
      final now = DateTime.now();
      const daysBn = [
        'সোমবার',
        'মঙ্গলবার',
        'বুধবার',
        'বৃহস্পতিবার',
        'শুক্রবার',
        'শনিবার',
        'রবিবার',
      ];
      final dayName = daysBn[(now.weekday - 1).clamp(0, 6)];
      final hh = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final mm = now.minute.toString().padLeft(2, '0');
      return {
        'answer': isBn
            ? 'আজ $dayName, ${now.day}/${now.month}/${now.year} এবং এখন $hh:$mm বাজে।'
            : 'Today is ${now.day}/${now.month}/${now.year}, $hh:$mm.',
        'action_taken': 'chat',
        'offline': true,
      };
    }

    // 1. Call / Urgent Help offline
    const callPhrases = [
      'কল কর',
      'কল দাও',
      'ফোন কর',
      'ফোন দাও',
      'call',
      'বাঁচাও',
      'অসুস্থ',
      'emergency',
    ];
    if (callPhrases.any((p) => lower.contains(p))) {
      final answer = contacts.isNotEmpty
          ? (isBn
                ? 'নিচের কল বাটনে চাপ দিয়ে ${contacts.first['name'] ?? 'কেয়ারগিভার'}-কে কল করতে পারবেন।'
                : 'Tap Call below to dial ${contacts.first['name'] ?? 'Caregiver'} directly.')
          : (isBn
                ? 'জরুরি নম্বর এখনো পাওয়া যায়নি। ফোনের ডায়ালার থেকে পরিবারকে কল করুন।'
                : 'No emergency number is cached.');
      return {
        'answer': answer,
        'action_taken': 'offer_call',
        'contacts': contacts,
        'offline': true,
      };
    }

    // 1.3 Offline Screen Navigation
    const navVerbs = [
      'দেখাও',
      'খোলো',
      'খুলুন',
      'যাও',
      'ওপেন',
      'চালু কর',
      'open',
      'show',
      'go to',
    ];
    final isSwitchSpaceIntent =
        (lower.contains(normalizeBengali('কেয়ার স্পেস')) ||
            lower.contains('care space')) &&
        ['বদল', 'পরিবর্তন', 'সুইচ', 'switch', 'change'].any(lower.contains);
    if (navVerbs.any((v) => lower.contains(v)) || isSwitchSpaceIntent) {
      String? target;
      if (lower.contains('ওষুধ') || lower.contains('medicine')) {
        target = 'medicines';
      } else if (lower.contains('রিমাইন্ডার') || lower.contains('reminder')) {
        target = 'reminders';
      } else if (lower.contains('মেডিকেল কার্ড') ||
          lower.contains('medical card')) {
        target = 'medical_card';
      } else if (lower.contains('কাম') ||
          lower.contains('শ্বাস') ||
          lower.contains('calm') ||
          lower.contains('breathing')) {
        target = 'calm';
      } else if (lower.contains('ব্রেইন') || lower.contains('brain')) {
        target = 'brain';
      } else if (lower.contains('টাইমলাইন') ||
          lower.contains('স্মৃতি') ||
          lower.contains('memories')) {
        target = 'timeline';
      } else if (lower.contains('প্রোফাইল') || lower.contains('profile')) {
        target = 'profile';
      } else if (lower.contains('রিপোর্ট') || lower.contains('report')) {
        target = 'report';
      } else if (lower.contains(normalizeBengali('কেয়ার স্পেস')) ||
          lower.contains('care space')) {
        target = 'switch_space';
      }
      if (target != null) {
        return {
          'answer': isBn ? 'পাতাটি খুলে দিচ্ছি।' : 'Opening $target.',
          'action_taken': 'navigate',
          'navigate_to': target,
          'offline': true,
        };
      }
    }

    // 1.4 Offline Medicine Taken / Skip -> queue QueueKey.dose & update local cache
    const medWords = [
      'ওষুধ',
      'ঔষধ',
      'মেডিসিন',
      'ট্যাবলেট',
      'ডোজ',
      'medicine',
      'tablet',
      'dose',
    ];
    const takenPhrases = [
      'ওষুধ খেয়েছি',
      'খাওয়া হয়েছে',
      'খেয়ে নিয়েছি',
      'খেয়ে ফেলেছি',
      'took medicine',
      'medicine taken',
      'i took',
    ];
    const skipPhrases = ['খাবো না', 'খাব না', 'স্কিপ', 'skip medicine', 'skip'];
    if (!_hasQuestionForm(text) &&
        (takenPhrases.any((p) => lower.contains(p)) ||
            (medWords.any((k) => lower.contains(k)) &&
                skipPhrases.any((p) => lower.contains(p))))) {
      final isSkip = skipPhrases.any((p) => lower.contains(p));
      final meds = await _store.read(CacheKey.todayMedicines);
      final pending = meds.where((m) => m['status'] == 'Pending').toList();
      if (pending.isNotEmpty) {
        final matched = pending.firstWhere(
          (m) => lower.contains(
            (m['medicine_name'] ?? m['name'] ?? '').toString().toLowerCase(),
          ),
          orElse: () => pending.first,
        );
        final logId = matched['id'];
        if (logId != null) {
          final nextStatus = isSkip ? 'Skipped' : 'Taken';
          await _store.enqueue(QueueKey.dose, {
            'log_id': logId,
            'status': nextStatus,
          });
          final updatedCache = meds
              .map(
                (m) => m['id'] == logId
                    ? {...m, 'status': nextStatus}
                    : m,
              )
              .toList();
          await _store.write(CacheKey.todayMedicines, updatedCache);
          final name = matched['medicine_name'] ?? matched['name'] ?? '';
          return {
            'answer': isBn
                ? 'অফলাইনে "$name" ${isSkip ? "বাদ (Skipped)" : "খাওয়া সম্পন্ন (Taken)"} হিসেবে সেভ হয়েছে। নেট এলে সার্ভারে আপডেট হবে।'
                : 'Offline: Marked "$name" as $nextStatus. Will sync when online.',
            'action_taken': isSkip ? 'medicine_skipped' : 'medicine_taken',
            'offline': true,
          };
        }
      }
    }

    // 1.5 Offline Medicine Add/Set -> queue locally & schedule local alarm!
    const addVerbs = [
      'সেভ',
      'সেট',
      'অ্যাড',
      'যোগ',
      'add',
      'save',
      'set',
      'schedule',
    ];
    final hasMedOffline =
        medWords.any((k) => lower.contains(k)) ||
        RegExp(
          r'\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|iu)\b',
          caseSensitive: false,
        ).hasMatch(lower);
    if (hasMedOffline && addVerbs.any((v) => lower.contains(v))) {
      final spoken = parseSpokenTime(text) ?? (hour: 9, minute: 0);
      final norm = text
          .replaceAll('০', '0')
          .replaceAll('১', '1')
          .replaceAll('২', '2')
          .replaceAll('৩', '3')
          .replaceAll('৪', '4')
          .replaceAll('৫', '5')
          .replaceAll('৬', '6')
          .replaceAll('৭', '7')
          .replaceAll('৮', '8')
          .replaceAll('৯', '9');
      final hour = spoken.hour;
      final minute = spoken.minute;
      final timeStr =
          '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
      final doseMatch = RegExp(
        r'(\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|টি|টা))',
        caseSensitive: false,
      ).firstMatch(norm);
      final dosage = doseMatch?.group(1)?.trim() ?? '১টি ডোজ';
      var cleanName = norm
          .replaceAll(
            RegExp(
              r'(?:সকাল|দুপুর|বিকাল|বিকেল|সন্ধ্যা|রাত)?\s*(?:সাড়ে|সোয়া)?\s*(?:[০-৯0-9]{1,2}|[ঀ-৿]+)?(?::\d{2})?\s*(?:am|pm|টায়|টার|টা)',
              caseSensitive: false,
            ),
            ' ',
          )
          .replaceAll(
            RegExp(
              r'(?:\d+(?:\.\d+)?\s*(?:mg|ml|mcg|gm|g|টি|টা))',
              caseSensitive: false,
            ),
            ' ',
          )
          .replaceAll(
            RegExp(
              r'(?:আমার|নতুন|একটা|একটি|ওষুধ(?:টা|টি)?|ঔষধ(?:টা|টি)?|মেডিসিন|ট্যাবলেট|সেভ|সেট|অ্যাড|যোগ|করো|করুন|কর|দাও|তুমি|medicine|tablet|add|save|set|schedule)',
              caseSensitive: false,
            ),
            ' ',
          )
          .replaceAll(RegExp(r'[,।.!?:-]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (cleanName.length >= 2) {
        await _store.enqueue(QueueKey.medicine, {
          'name': cleanName,
          'dosage': dosage,
          'instructions': 'Added offline via Voice AI',
          'schedule_times': [timeStr],
          'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
        });
        final cachedMeds = await _store.read(CacheKey.todayMedicines);
        await _store.write(CacheKey.todayMedicines, [
          ...cachedMeds,
          {
            'medicine_name': cleanName,
            'dosage': dosage,
            'time_of_day': timeStr,
            'status': 'Pending',
            'is_pending_sync': true,
          },
        ]);
        await NotificationService().scheduleMedicineReminder(
          id: AlarmIds.medicineOffline(DateTime.now()),
          medicineName: cleanName,
          dosage: dosage,
          hour: hour,
          minute: minute,
          isBn: isBn,
        );
        return {
          'answer': isBn
              ? 'ইন্টারনেট না থাকায় "$cleanName" ($dosage - $timeStr) ওষুধটি ফোনে সেভ ও অ্যালার্ম সেট করা হয়েছে। নেট চালু হলেই সার্ভারে যুক্ত হবে।'
              : 'Offline mode: Saved "$cleanName" ($dosage - $timeStr) & set alarm on device. Will sync when online.',
          'action_taken': 'medicine_added',
          'offline': true,
        };
      }
      return {
        'answer': isBn
            ? 'কোন ওষুধ ও কয়টায় খাবেন তা বলুন — যেমন: "সকাল ৯টায় নাপা সেট কর"। অফলাইনেও অ্যালার্ম সেট করে রাখবো!'
            : 'Please mention the medicine name & time, e.g., "Set Napa at 9 AM".',
        'action_taken': 'ask_medicine_details',
        'offline': true,
      };
    }

    // 1.6 Offline Reminder Create -> queue locally & schedule alarm!
    const remAddPhrases = [
      'রিমাইন্ডার দাও',
      'রিমাইন্ডার সেট',
      'মনে করিয়ে দাও',
      'remind me',
      'set reminder',
    ];
    if (remAddPhrases.any((p) => lower.contains(p))) {
      // Use the time the user said ("রাত ১০টায়"); 09:00 only if no time was spoken.
      final spoken = parseSpokenTime(text) ?? (hour: 9, minute: 0);
      final timeStr =
          '${spoken.hour.toString().padLeft(2, '0')}:${spoken.minute.toString().padLeft(2, '0')}';
      await _store.enqueue(QueueKey.reminder, {
        'title': text,
        'time_of_day': timeStr,
        'repeat_type': 'daily',
        'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
      });
      await NotificationService().scheduleHealthReminder(
        // Its own range: the clean-up keeps it until the reminder is synced.
        notificationId: AlarmIds.reminderOffline(DateTime.now()),
        title: text,
        hour: spoken.hour,
        minute: spoken.minute,
        repeatType: 'daily',
        isBn: isBn,
      );
      return {
        'answer': isBn
            ? 'অফলাইন মোডে রিমাইন্ডারটি ফোনে সেভ ও অ্যালার্ম সেট করা হয়েছে। নেট এলেই সার্ভারে যুক্ত হয়ে যাবে।'
            : 'Saved reminder on device and queued for sync when online.',
        'action_taken': 'reminder_created',
        'offline': true,
      };
    }

    // 2. Save memory offline -> queue for auto-sync
    const savePhrases = [
      'সেভ',
      'সংরক্ষণ',
      'মনে রাখ',
      'লিখে রাখ',
      'save',
      'remember',
      'note',
    ];
    const declarativeMarkers = [
      'এসেছিল',
      'রেখেছি',
      'রাখলাম',
      'রেখেছে',
      'গিয়েছিলাম',
      'visited',
      'put ',
      'kept ',
    ];
    final isQ = _hasQuestionForm(text);
    final isSave =
        savePhrases.any((p) => lower.contains(p)) ||
        (!isQ &&
            text.split(RegExp(r'\s+')).length >= 3 &&
            declarativeMarkers.any((m) => lower.contains(m)));

    if (isSave) {
      await _store.enqueue(QueueKey.memory, {'raw_text': text});
      return {
        'answer': isBn
            ? 'ইন্টারনেট সংযোগ না থাকায় কথাটি ফোনে সেভ রাখা হয়েছে। নেট এলেই সার্ভারে যুক্ত হয়ে যাবে।'
            : 'Saved offline on your phone and will sync once internet returns.',
        'action_taken': 'memory_saved',
        'offline': true,
      };
    }

    // 3. Medicines offline Q&A
    if (medWords.any((k) => lower.contains(k))) {
      final meds = await _store.read(CacheKey.todayMedicines);
      if (meds.isNotEmpty) {
        final pending = meds.where((m) => m['status'] == 'Pending').toList();
        if (pending.isNotEmpty) {
          final summary = pending
              .take(3)
              .map(
                (m) =>
                    '${m['medicine_name'] ?? m['name']} (${m['time_of_day'] ?? ''})',
              )
              .join(', ');
          return {
            'answer': isBn
                ? 'অফলাইন তালিকা অনুযায়ী বাকি ওষুধ: $summary।'
                : 'Pending medicines (offline): $summary.',
            'offline': true,
          };
        }
        return {
          'answer': isBn
              ? 'ক্যাশ করা তথ্য অনুযায়ী আজকের সব ওষুধ নেওয়া হয়েছে।'
              : 'All cached medicines for today are marked taken.',
          'offline': true,
        };
      }
    }

    // 4. Reminders offline Q&A (includes both queued offline and synced server cache)
    const remWords = ['রিমাইন্ডার', 'রুটিন', 'reminder', 'routine'];
    if (remWords.any((k) => lower.contains(k))) {
      final rems = [
        ...(await _store.queued(QueueKey.reminder)),
        ...(await _store.read(CacheKey.reminders)),
      ];
      if (rems.isNotEmpty) {
        final listStr = rems
            .take(5)
            .map((r) => '${r['title']} (${r['time_of_day']})')
            .join(', ');
        return {
          'answer': isBn
              ? 'সংরক্ষিত রিমাইন্ডার: $listStr।'
              : 'Cached reminders: $listStr.',
          'offline': true,
        };
      }
    }

    // 5. Offline basic arithmetic
    final mathAns = _tryOfflineMath(text, isBn: isBn);
    if (mathAns != null) {
      return {
        'answer': mathAns,
        'action_taken': 'knowledge_answer',
        'offline': true,
      };
    }

    // 6. Search cached + pending memories locally (with basic synonyms)
    final memories = [
      ...(await _store.queued(QueueKey.memory)),
      ...(await _store.read(CacheKey.memories)),
    ];
    if (memories.isNotEmpty) {
      const stopWords = {
        'আমার',
        'আমি',
        'কি',
        'কী',
        'কোথায়',
        'কখন',
        'কে',
        'আছে',
        'where',
        'what',
        'when',
        'is',
        'my',
      };
      const synonymGroups = [
        ['চশমা', 'glasses', 'specs'],
        ['চাবি', 'তালা', 'key', 'keys', 'lock'],
        ['টাকা', 'মানিব্যাগ', 'পয়সা', 'wallet', 'money', 'cash'],
        ['ফোন', 'মোবাইল', 'phone', 'mobile'],
        ['ওষুধ', 'ট্যাবলেট', 'medicine', 'tablet'],
      ];
      final qTokens = text
          .replaceAll(RegExp(r'[.,/#!$%^&*;:{}=\-_`~()?।]'), ' ')
          .split(RegExp(r'\s+'))
          .map(_normalizeToken)
          .where((t) => t.length > 1 && !stopWords.contains(t))
          .toList();

      Map<String, dynamic>? best;
      int bestScore = 0;
      for (final m in memories) {
        final raw = (m['raw_text'] ?? '').toString();
        final mLower = raw.toLowerCase();
        int score = 0;
        for (final t in qTokens) {
          if (mLower.contains(t)) {
            score++;
          } else if (synonymGroups.any(
            (g) =>
                g.any((s) => s.contains(t) || t.contains(s)) &&
                g.any((s) => mLower.contains(s)),
          )) {
            score++;
          }
        }
        if (score > bestScore) {
          bestScore = score;
          best = Map<String, dynamic>.from(m as Map);
        }
      }

      if (best != null && bestScore > 0) {
        return {
          'answer': isBn
              ? 'অফলাইন স্মৃতি থেকে পাওয়া গেছে: ${best['raw_text']}'
              : 'From offline memories: ${best['raw_text']}',
          'offline': true,
        };
      }
    }

    return {
      'answer': isBn
          ? 'ইন্টারনেট সংযোগ নেই এবং অফলাইন ক্যাশে এই তথ্য পাওয়া যায়নি। নেট চালু হলে আবার চেষ্টা করুন।'
          : 'No internet connection and no matching offline record found.',
      'contacts': contacts,
      'offline': true,
    };
  }

  static String? _tryOfflineMath(String raw, {required bool isBn}) {
    var expr = raw
        .replaceAll('০', '0')
        .replaceAll('১', '1')
        .replaceAll('২', '2')
        .replaceAll('৩', '3')
        .replaceAll('৪', '4')
        .replaceAll('৫', '5')
        .replaceAll('৬', '6')
        .replaceAll('৭', '7')
        .replaceAll('৮', '8')
        .replaceAll('৯', '9')
        .toLowerCase()
        .replaceAll('যোগ', '+')
        .replaceAll('plus', '+')
        .replaceAll('বিয়োগ', '-')
        .replaceAll('minus', '-')
        .replaceAll('গুণ', '*')
        .replaceAll('times', '*')
        .replaceAll('ভাগ', '/');
    final m = RegExp(r'(\d+(?:\.\d+)?)\s*([+\-*/])\s*(\d+(?:\.\d+)?)').firstMatch(expr);
    if (m == null) return null;
    final a = double.tryParse(m.group(1) ?? '');
    final op = m.group(2);
    final b = double.tryParse(m.group(3) ?? '');
    if (a == null || b == null) return null;
    double res;
    switch (op) {
      case '+':
        res = a + b;
      case '-':
        res = a - b;
      case '*':
        res = a * b;
      case '/':
        if (b == 0) return null;
        res = a / b;
      default:
        return null;
    }
    final out = res == res.roundToDouble()
        ? res.toInt().toString()
        : res.toStringAsFixed(2);
    return isBn ? 'হিসাব অনুযায়ী উত্তর হলো: $out।' : 'The result is $out.';
  }
}
