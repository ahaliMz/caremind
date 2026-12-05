import 'package:url_launcher/url_launcher.dart';
import 'offline_cache_service.dart';

/// On-device offline fallback assistant so Elderly users still get answers,
/// emergency contacts, medicine schedules, and offline memory capture when
/// internet connectivity is unavailable.
class OfflineAiAssistant {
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

    // 1. Call / Urgent Help offline
    const callPhrases = ['কল কর', 'কল দাও', 'ফোন কর', 'ফোন দাও', 'call', 'বাঁচাও', 'help', 'emergency'];
    if (callPhrases.any((p) => lower.contains(p))) {
      final answer = contacts.isNotEmpty
          ? (isBn
              ? 'ইন্টারনেট সংযোগ নেই, তবে নিচের কল বাটনে চাপ দিয়ে ${contacts.first['name'] ?? 'কেয়ারগিভার'}-কে কল করতে পারবেন।'
              : 'No internet connection, but tap Call below to dial ${contacts.first['name'] ?? 'Caregiver'} directly.')
          : (isBn
              ? 'ইন্টারনেট নেই এবং জরুরি নম্বর পাওয়া যায়নি। ফোনের ডায়ালার থেকে পরিবারকে কল করুন।'
              : 'You are offline and no emergency number is cached.');
      return {'answer': answer, 'action_taken': 'offer_call', 'contacts': contacts, 'offline': true};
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
            ? 'ইন্টারনেট নেই, তবে আপনার কথাটি ফোনে সেভ করা হয়েছে। নেট চালু হলেই সার্ভারে যুক্ত হয়ে যাবে।'
            : 'You are offline, so I saved this on your phone and will sync it once internet returns.',
        'action_taken': 'memory_saved',
        'offline': true,
      };
    }

    // 3. Medicines offline Q&A
    const medWords = ['ওষুধ', 'মেডিসিন', 'ট্যাবলেট', 'ডোজ', 'medicine', 'tablet', 'dose'];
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
