import 'package:url_launcher/url_launcher.dart';
import 'offline_cache_service.dart';
import 'notification_service.dart';

/// On-device offline fallback assistant + shared AI side-effect helpers
/// so Elderly & Caregiver users get local answers, voice scheduling,
/// and direct SOS calls seamlessly.
class OfflineAiAssistant {
  static String actionLabel(String? action, {bool isBn = true}) {
    switch (action) {
      case 'memory_saved':
        return isBn ? 'স্মৃতি সেভ হয়েছে' : 'Memory Saved';
      case 'medicine_added':
        return isBn ? 'নতুন ওষুধ সেভ হয়েছে' : 'Medicine Saved';
      case 'medicine_updated':
        return isBn ? 'ওষুধ আপডেট হয়েছে' : 'Medicine Updated';
      case 'medicine_deleted':
        return isBn ? 'ওষুধ মুছে ফেলা হয়েছে' : 'Medicine Deleted';
      case 'medicine_skipped':
        return isBn ? 'ওষুধ স্কিপ হয়েছে' : 'Medicine Skipped';
      case 'memory_updated':
        return isBn ? 'স্মৃতি আপডেট হয়েছে' : 'Memory Updated';
      case 'memory_deleted':
        return isBn ? 'স্মৃতি মুছে ফেলা হয়েছে' : 'Memory Deleted';
      case 'knowledge_answer':
        return isBn ? 'জ্ঞানভাণ্ডার উত্তর' : 'Knowledge Answer';
      case 'medicine_taken':
      case 'no_pending_medicine':
        return isBn ? 'ওষুধ আপডেট' : 'Medicine Updated';
      case 'reminder_created':
        return isBn ? 'রিমাইন্ডার সেট হয়েছে' : 'Reminder Scheduled';
      case 'reminder_cancelled':
        return isBn ? 'রিমাইন্ডার বন্ধ হয়েছে' : 'Reminder Cancelled';
      case 'sos_triggered':
        return isBn ? 'জরুরি অ্যালার্ট পাঠানো হয়েছে' : 'SOS Alert Sent';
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
    if (action == 'reminder_created' && data['created_reminder'] is Map) {
      final rem = Map<String, dynamic>.from(data['created_reminder']);
      final parsed = NotificationService.parseTimeOfDay(rem['time_of_day']?.toString());
      final remId = rem['id'] is int ? rem['id'] as int : int.tryParse('${rem['id']}') ?? 0;
      if (parsed != null && remId > 0) {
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
        await NotificationService().cancelNotification(100000 + remId);
      }
    } else if (action == 'medicine_added' && data['created_medicine'] is Map) {
      final med = Map<String, dynamic>.from(data['created_medicine']);
      final medName = med['name']?.toString() ?? 'Medicine';
      final dosage = med['dosage']?.toString() ?? '1 dose';
      final scheds = (med['schedules'] is List) ? List.from(med['schedules']) : [];
      for (final s in scheds) {
        final schedId = int.tryParse('${s['schedule_id'] ?? 0}') ?? 0;
        final parsed = NotificationService.parseTimeOfDay(s['time_of_day']?.toString());
        if (schedId > 0 && parsed != null) {
          await NotificationService().scheduleMedicineReminder(
            id: 200000 + schedId,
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

  static Future<void> dialPhone(String? rawPhone) async {
    if (rawPhone == null || rawPhone.trim().isEmpty) return;
    final clean = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (clean.isEmpty) return;
    final uri = Uri.parse('tel:$clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
  static String _normalizeToken(String word) {
    var w = word.toLowerCase().trim();
    const suffixes = ['গুলো', 'গুলি', 'টায়', 'টার', 'টির', 'ের', 'তে', 'কে', 'টা', 'টি'];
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
      '?', 'কি ', ' কি', 'কী', 'কোথায়', 'কোথায়', 'কবে', 'কখন', 'কে ', ' কে',
      'কার ', 'কোন ', 'কত', 'কেন', 'বলো', 'বলুন', 'জানাও', 'where', 'what',
      'when', 'who', 'how', 'which', 'tell me', 'is my'
    ];
    return markers.any((m) => lower.contains(m));
  }

  static Future<Map<String, dynamic>> handleQuery(String rawInput, {bool isBn = true}) async {
    final text = rawInput.trim();
    final lower = text.toLowerCase();
    final contacts = await OfflineCacheService.getCachedCareContacts();

    // 0. Small talk / Greetings / Time (works even 100% offline!)
    if (['কেমন আছো', 'কেমন আছেন', 'কেমন আছ', 'ভালো আছো', 'how are you'].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি ভালো আছি, ধন্যবাদ! আপনি কেমন আছেন? কোনো ওষুধ, স্মৃতি বা সাহায্যের দরকার হলে আমাকে বলুন।'
            : "I'm doing great, thank you! How are you feeling today?",
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if (['আমি ভালো আছি', 'ভালো আছি', 'আলহামদুলিল্লাহ', 'i am fine', 'i am good'].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'শুনে খুব ভালো লাগলো! দোয়া করি সবসময় সুস্থ থাকুন। কোনো সাহায্য লাগলে বলবেন।'
            : 'Glad to hear that! Let me know anytime you need help.',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if (['হ্যালো', 'হাই', 'সালাম', 'আসসালামু আলাইকুম', 'hello', 'hi ', 'hey'].any((p) => lower == p.trim() || lower.startsWith(p))) {
      return {
        'answer': isBn
            ? 'আসসালামু আলাইকুম / হ্যালো! আমি CareMind সহকারী। কীভাবে সাহায্য করতে পারি?'
            : 'Hello! I am CareMind assistant. How can I help you today?',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if (['ধন্যবাদ', 'থ্যাংক', 'thanks', 'thank you'].any((p) => lower.contains(p))) {
      return {
        'answer': isBn ? 'আপনাকেও অনেক ধন্যবাদ! সবসময় পাশে আছি।' : "You're very welcome!",
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if (['তুমি কে', 'আপনি কে', 'তোমার নাম', 'who are you'].any((p) => lower.contains(p))) {
      return {
        'answer': isBn
            ? 'আমি CareMind AI — আপনার ব্যক্তিগত স্মৃতি ও স্বাস্থ্য সহকারী।'
            : 'I am CareMind AI, your personal health and memory assistant.',
        'action_taken': 'chat',
        'offline': true,
      };
    }
    if (['কয়টা বাজে', 'সময় কত', 'আজ কি বার', 'আজ কয় তারিখ', 'what time', 'what date'].any((p) => lower.contains(p))) {
      final now = DateTime.now();
      const daysBn = ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'];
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
    const callPhrases = ['কল কর', 'কল দাও', 'ফোন কর', 'ফোন দাও', 'call', 'বাঁচাও', 'অসুস্থ', 'emergency'];
    if (callPhrases.any((p) => lower.contains(p))) {
      final answer = contacts.isNotEmpty
          ? (isBn
              ? 'নিচের কল বাটনে চাপ দিয়ে ${contacts.first['name'] ?? 'কেয়ারগিভার'}-কে কল করতে পারবেন।'
              : 'Tap Call below to dial ${contacts.first['name'] ?? 'Caregiver'} directly.')
          : (isBn
              ? 'জরুরি নম্বর এখনো পাওয়া যায়নি। ফোনের ডায়ালার থেকে পরিবারকে কল করুন।'
              : 'No emergency number is cached.');
      return {'answer': answer, 'action_taken': 'offer_call', 'contacts': contacts, 'offline': true};
    }

    // 1.5 Offline Medicine Add/Set Prompt
    const medWords = ['ওষুধ', 'মেডিসিন', 'ট্যাবলেট', 'ডোজ', 'medicine', 'tablet', 'dose'];
    const addVerbs = ['সেভ', 'সেট', 'অ্যাড', 'যোগ', 'add', 'save', 'set', 'schedule'];
    if (medWords.any((k) => lower.contains(k)) && addVerbs.any((v) => lower.contains(v))) {
      return {
        'answer': isBn
            ? 'এই মুহূর্তে ইন্টারনেট বা সার্ভারে সংযোগ নেই বলে নতুন ওষুধ সেভ করা যাচ্ছে না। নেট সংযোগ পেলে বলুন: "সকাল ৯টায় নাপা ৫০০mg সেট কর" — আমি সাথে সাথে সেভ করে দেব।'
            : 'Cannot save a new medicine while offline. Once connected, say: "Save Napa 500mg at 9 AM".',
        'action_taken': 'ask_medicine_details',
        'offline': true,
      };
    }

    // 2. Save memory offline -> queue for auto-sync
    const savePhrases = ['সেভ', 'সংরক্ষণ', 'মনে রাখ', 'লিখে রাখ', 'save', 'remember', 'note'];
    const declarativeMarkers = ['এসেছিল', 'রেখেছি', 'রাখলাম', 'রেখেছে', 'গিয়েছিলাম', 'visited', 'put ', 'kept '];
    final isQ = _hasQuestionForm(text);
    final isSave = savePhrases.any((p) => lower.contains(p)) ||
        (!isQ && text.split(RegExp(r'\s+')).length >= 3 && declarativeMarkers.any((m) => lower.contains(m)));

    if (isSave) {
      await OfflineCacheService.queuePendingMemory(text);
      return {
        'answer': isBn
            ? 'ইন্টারনেট সংযোগ না থাকায় কথাটি ফোনে সেভ রাখা হয়েছে। নেট এলেই সার্ভারে যুক্ত হয়ে যাবে।'
            : 'Saved offline on your phone and will sync once internet returns.',
        'action_taken': 'memory_saved',
        'offline': true,
      };
    }

    // 3. Medicines offline Q&A
    if (medWords.any((k) => lower.contains(k))) {
      final meds = await OfflineCacheService.getCachedTodayMedicines();
      if (meds.isNotEmpty) {
        final pending = meds.where((m) => m['status'] == 'Pending').toList();
        if (pending.isNotEmpty) {
          final summary = pending
              .take(3)
              .map((m) => '${m['medicine_name'] ?? m['name']} (${m['time_of_day'] ?? ''})')
              .join(', ');
          return {
            'answer': isBn ? 'অফলাইন তালিকা অনুযায়ী বাকি ওষুধ: $summary।' : 'Pending medicines (offline): $summary.',
            'offline': true,
          };
        }
        return {
          'answer': isBn ? 'ক্যাশ করা তথ্য অনুযায়ী আজকের সব ওষুধ নেওয়া হয়েছে।' : 'All cached medicines for today are marked taken.',
          'offline': true,
        };
      }
    }

    // 4. Reminders offline Q&A
    const remWords = ['রিমাইন্ডার', 'রুটিন', 'reminder', 'routine'];
    if (remWords.any((k) => lower.contains(k))) {
      final rems = await OfflineCacheService.getCachedHealthReminders();
      if (rems.isNotEmpty) {
        final listStr = rems.take(4).map((r) => '${r['title']} (${r['time_of_day']})').join(', ');
        return {
          'answer': isBn ? 'সংরক্ষিত রিমাইন্ডার: $listStr।' : 'Cached reminders: $listStr.',
          'offline': true,
        };
      }
    }

    // 5. Search cached + pending memories locally
    final memories = [
      ...(await OfflineCacheService.getPendingMemories()),
      ...(await OfflineCacheService.getCachedMemories()),
    ];
    if (memories.isNotEmpty) {
      const stopWords = {'আমার', 'আমি', 'কি', 'কী', 'কোথায়', 'কোথায়', 'কখন', 'কে', 'আছে', 'where', 'what', 'when', 'is', 'my'};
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
          if (mLower.contains(t)) score++;
        }
        if (score > bestScore) {
          bestScore = score;
          best = Map<String, dynamic>.from(m as Map);
        }
      }

      if (best != null && bestScore > 0) {
        return {
          'answer': isBn
              ? 'অফলাইন স্মৃতি থেকে পাওয়া গেছে: ${best['raw_text']}'
              : 'From offline memories: ${best['raw_text']}',
          'offline': true,
        };
      }
    }

    return {
      'answer': isBn
          ? 'ইন্টারনেট সংযোগ নেই এবং অফলাইন ক্যাশে এই তথ্য পাওয়া যায়নি। নেট চালু হলে আবার চেষ্টা করুন।'
          : 'No internet connection and no matching offline record found.',
      'contacts': contacts,
      'offline': true,
    };
  }
}
