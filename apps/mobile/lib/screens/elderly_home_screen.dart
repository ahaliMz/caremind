import 'package:flutter/material.dart';
import '../features/calm/presentation/widgets/calm_entry_card.dart';
import '../features/mood/presentation/widgets/mood_check_in_card.dart';
import '../features/reminisce/presentation/widgets/reminisce_entry_card.dart';
import 'package:go_router/go_router.dart';
import '../core/navigation/app_paths.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../auth_state.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../widgets/voice_spectrum_visualizer.dart';
import 'dart:convert';
import 'elderly_record_memory_screen.dart';
import 'elderly_medicines_today_screen.dart';
import 'elderly_reminders_screen.dart';
import 'elderly_timeline_screen.dart';
import 'my_profile_screen.dart';
import '../services/notification_service.dart';
import '../services/offline_cache_service.dart';
import '../services/offline_ai_assistant.dart';
import '../services/fcm_service.dart';
import '../widgets/emergency_medical_card_dialog.dart';
import '../widgets/memory_image_view.dart';
import '../locale_state.dart';

class ElderlyHomeScreen extends StatefulWidget {
  const ElderlyHomeScreen({super.key});

  @override
  State<ElderlyHomeScreen> createState() => _ElderlyHomeScreenState();
}

class _ElderlyHomeScreenState extends State<ElderlyHomeScreen> with WidgetsBindingObserver {
  Map<String, dynamic>? _nextMedicine;
  int _missedToday = 0;
  List _healthReminders = [];
  bool _speakAnswers = true;
  bool _loading = true;
  bool _isOffline = false;

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isListening = false;
  double _soundLevel = 0.0;
  bool _isAiAsking = false;
  bool _isAiSpeaking = false;
  bool _isSyncingOffline = false;
  String _lastSpokenQuestion = '';
  String? _currentAiAnswer;
  String? _aiActionTaken;
  String? _aiMatchedImageBase64;
  List _aiContacts = [];
  List _careContacts = [];
  StateSetter? _modalSetState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNextMedicine();
    _syncOfflineAndCache();
    _initTts();
    FcmService().init();
  }

  Future<void> _syncOfflineAndCache() async {
    if (_isSyncingOffline) return;
    _isSyncingOffline = true;
    try {
      // 1. Deliver memories, medicines and reminders saved while offline. Each item is
      //    removed from the queue as soon as it is delivered, so nothing is sent twice.
      final delivered = await OfflineCacheService.flushQueues((queue, item) {
        switch (queue) {
          case 'memory':
            return ApiClient.post('/memories', {'raw_text': (item['raw_text'] ?? '').toString()});
          case 'medicine':
            return ApiClient.post('/medicines', item);
          default:
            return ApiClient.post('/care-spaces/current/reminders', item);
        }
      });
      if (delivered > 0) {
        _loadNextMedicine();
      }

      // 2. Cache recent memories (text-only) + caregiver/doctor contacts for offline fallback
      final memRes = await ApiClient.get('/memories?limit=100&exclude_image=1');
      if (memRes.statusCode == 200) {
        final decoded = jsonDecode(memRes.body);
        if (decoded is List) {
          await OfflineCacheService.cacheMemories(decoded);
        }
      }

      final contacts = <Map<String, String>>[];
      final seen = <String>{};
      void addContact(dynamic name, String role, dynamic phone) {
        final p = (phone ?? '').toString().trim();
        if (p.isEmpty || seen.contains(p)) return;
        seen.add(p);
        contacts.add({'name': (name ?? role).toString(), 'role': role, 'phone': p});
      }

      final membersRes = await ApiClient.get('/care-spaces/current/members');
      if (membersRes.statusCode == 200) {
        final members = jsonDecode(membersRes.body);
        if (members is List) {
          for (final m in members) {
            if (m['role'] == 'Caregiver') {
              addContact('${m['first_name'] ?? ''} ${m['last_name'] ?? ''}'.trim(), 'Caregiver', m['phone']);
            }
          }
        }
      }

      final meRes = await ApiClient.get('/me');
      if (meRes.statusCode == 200) {
        final me = jsonDecode(meRes.body);
        final ep = me['elderly_profile'] as Map?;
        if (ep != null) {
          addContact(ep['emergency_contact_name'] ?? 'Emergency', 'Emergency', ep['emergency_contact_phone']);
          addContact(ep['primary_doctor_name'] ?? 'Doctor', 'Doctor', ep['primary_doctor_phone']);
        }
      }

      if (contacts.isNotEmpty) {
        _careContacts = contacts;
        await OfflineCacheService.cacheCareContacts(contacts);
      } else {
        _careContacts = await OfflineCacheService.getCachedCareContacts();
      }
    } catch (_) {
      _careContacts = await OfflineCacheService.getCachedCareContacts();
    } finally {
      _isSyncingOffline = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _loadNextMedicine();
      _syncOfflineAndCache();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flutterTts.stop();
    _speech.stop();
    super.dispose();
  }

  void _initTts() async {
    try {
      await _flutterTts.setLanguage("bn-BD");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.46);

      _flutterTts.setStartHandler(() {
        if (mounted) setState(() => _isAiSpeaking = true);
        _modalSetState?.call(() {});
      });
      _flutterTts.setCompletionHandler(() {
        if (mounted) setState(() => _isAiSpeaking = false);
        _modalSetState?.call(() {});
      });
    } catch (_) {}
  }

  void _speakAnswer(String text) async {
    if (_speakAnswers && text.isNotEmpty) {
      try {
        final isBn = mounted ? context.isBn : true;
        await _flutterTts.setLanguage(isBn ? "bn-BD" : "en-US");
        await _flutterTts.setPitch(1.0);
        await _flutterTts.setSpeechRate(0.46);
        await _flutterTts.stop();
        await _flutterTts.speak(text);
      } catch (_) {}
    }
  }

  void _stopTts() async {
    try {
      await _flutterTts.stop();
      if (mounted) setState(() => _isAiSpeaking = false);
      _modalSetState?.call(() {});
    } catch (_) {}
  }

  void _scheduleRemindersForMedicines(List logs) {
    for (final med in logs) {
      if (med['status'] == 'Pending' && med['time_of_day'] != null) {
        try {
          final timeParts = med['time_of_day'].toString().split(':');
          if (timeParts.length >= 2) {
            final hour = int.parse(timeParts[0]);
            final minute = int.parse(timeParts[1]);
            final schedRaw = med['schedule_id'];
            final schedId = schedRaw is int ? schedRaw : int.tryParse('${schedRaw ?? ''}');
            final fallbackId = (med['id'] ?? med['log_id'] ?? 1) as int;
            final notifId = schedId != null ? (200000 + schedId) : fallbackId;
            NotificationService().scheduleMedicineReminder(
              id: notifId,
              medicineName: med['name'] ?? med['medicine_name'] ?? (mounted ? context.t('ওষুধ', 'Medicine') : 'Medicine'),
              dosage: med['dosage'] ?? (mounted ? context.t('১টি', '1 dose') : '1 dose'),
              hour: hour,
              minute: minute,
              isBn: mounted ? context.isBn : true,
            );
          }
        } catch (_) {}
      }
    }
  }

  void _scheduleHealthReminders(List reminders) {
    final isBn = mounted ? context.isBn : true;
    for (final rem in reminders) {
      try {
        final id = rem['id'] is int ? rem['id'] as int : int.tryParse('${rem['id']}') ?? 0;
        if (id <= 0) continue;
        final parsed = NotificationService.parseTimeOfDay(rem['time_of_day']?.toString());
        if (parsed == null) continue;
        NotificationService().scheduleHealthReminder(
          reminderId: id,
          title: rem['title']?.toString() ?? (isBn ? 'স্বাস্থ্য রিমাইন্ডার' : 'Health Reminder'),
          hour: parsed.hour,
          minute: parsed.minute,
          repeatType: rem['repeat_type']?.toString() ?? 'daily',
          isBn: isBn,
          weekday: DateTime.tryParse('${rem['created_at'] ?? ''}')?.toLocal().weekday,
        );
      } catch (_) {}
    }
  }

  Future<void> _loadNextMedicine() async {
    try {
      final results = await Future.wait([
        ApiClient.get('/medicines/today?tz_offset_minutes=${DateTime.now().timeZoneOffset.inMinutes}'),
        ApiClient.get('/care-spaces/current/reminders'),
      ]);

      final medResponse = results[0];
      final remResponse = results[1];

      if (medResponse.statusCode != 200 && remResponse.statusCode != 200) {
        // ApiClient never throws; an unreachable server comes back as a 504, so the
        // offline fallback has to be chosen here rather than in a catch block.
        await _loadCachedMedicines();
        return;
      }

      List logs = [];
      List reminders = [];

      if (medResponse.statusCode == 200) {
        logs = jsonDecode(medResponse.body);
        await OfflineCacheService.cacheTodayMedicines(logs);
        _scheduleRemindersForMedicines(logs);
      }

      if (remResponse.statusCode == 200) {
        reminders = jsonDecode(remResponse.body);
        await OfflineCacheService.cacheHealthReminders(reminders);
        _scheduleHealthReminders(reminders);
      }

      final activeSchedIds = medResponse.statusCode == 200
          ? logs
              .map((m) => int.tryParse('${m['schedule_id'] ?? ''}'))
              .whereType<int>()
              .toSet()
          : null;
      final activeRemIds = remResponse.statusCode == 200
          ? reminders
              .map((r) => r['id'] is int ? r['id'] as int : int.tryParse('${r['id']}') ?? 0)
              .where((id) => id > 0)
              .toSet()
          : null;
      NotificationService().syncScheduledAlarms(
        activeMedicineScheduleIds: activeSchedIds,
        activeReminderIds: activeRemIds,
      );

      final pending = logs.where((l) => l['status'] == 'Pending').toList();
      final missed = logs.where((l) => l['status'] == 'Missed').length;
      if (mounted) {
        setState(() {
          if (medResponse.statusCode == 200) {
            _nextMedicine = pending.isNotEmpty ? pending.first : null;
            _missedToday = missed;
          }
          if (remResponse.statusCode == 200) {
            _healthReminders = reminders;
          }
          _isOffline = false;
          _loading = false;
        });
      }
    } catch (_) {
      await _loadCachedMedicines();
    }
  }

  /// Shows the last medicines/reminders saved on the device when the server is unreachable.
  Future<void> _loadCachedMedicines() async {
    final cachedLogs = await OfflineCacheService.getCachedTodayMedicines();
    final cachedReminders = await OfflineCacheService.getCachedHealthReminders();
    if (cachedLogs.isNotEmpty) _scheduleRemindersForMedicines(cachedLogs);
    if (cachedReminders.isNotEmpty) _scheduleHealthReminders(cachedReminders);
    final pending = cachedLogs.where((l) => l['status'] == 'Pending').toList();
    final missed = cachedLogs.where((l) => l['status'] == 'Missed').length;
    if (!mounted) return;
    setState(() {
      _nextMedicine = pending.isNotEmpty ? pending.first : null;
      _missedToday = missed;
      _healthReminders = cachedReminders;
      _isOffline = true;
      _loading = false;
    });
  }

  void _markNextMedicineTaken() async {
    if (_nextMedicine == null) return;
    final logId = _nextMedicine!['log_id'] ?? _nextMedicine!['id'];
    final res = await ApiClient.post('/medicines/logs/$logId/confirm', {'status': 'Taken'});
    if (res.statusCode == 200 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('ওষুধ খাওয়া সম্পন্ন হয়েছে! ভালো থাকুন।', 'Medication marked as taken! Stay well.')),
          backgroundColor: AppTheme.success,
        ),
      );
      _loadNextMedicine();
    }
  }

  void _submitSpokenQuestion() {
    final q = _lastSpokenQuestion.trim();
    if (q.isEmpty || _isAiAsking || !mounted) return;
    _lastSpokenQuestion = '';
    _askAi(q);
  }

  void _toggleListening() async {
    final isBn = context.isBn;
    if (!_isListening) {
      _stopTts();
      bool available = await _speech.initialize(
        onError: (_) {
          if (mounted) setState(() { _isListening = false; _soundLevel = 0.0; });
        },
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() { _isListening = false; _soundLevel = 0.0; });
            _submitSpokenQuestion();
          }
        },
      );
      if (available && mounted) {
        setState(() {
          _isListening = true;
          _soundLevel = 0.0;
          _lastSpokenQuestion = '';
        });
        _speech.listen(
          listenOptions: stt.SpeechListenOptions(localeId: isBn ? 'bn_BD' : 'en_US'),
          onSoundLevelChange: (level) {
            if (mounted) setState(() => _soundLevel = level);
          },
          onResult: (val) {
            if (mounted) {
              setState(() {
                _lastSpokenQuestion = val.recognizedWords;
              });
            }
          },
        );
      }
    } else {
      setState(() {
        _isListening = false;
        _soundLevel = 0.0;
      });
      await _speech.stop();
      _submitSpokenQuestion();
    }
  }

  void _askAi(String question) async {
    if (question.trim().isEmpty || _isAiAsking) return;
    _stopTts();
    final isBn = context.isBn;

    setState(() {
      _lastSpokenQuestion = question;
      _isAiAsking = true;
      _currentAiAnswer = null;
      _aiActionTaken = null;
      _aiMatchedImageBase64 = null;
      _aiContacts = [];
    });

    _showAiAnswerBottomSheet(question);

    try {
      final response = await ApiClient.post('/ask', {
        'question': question,
        'lang': isBn ? 'bn' : 'en',
        'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final answer = data['answer'] ?? (mounted ? context.t('কোনো উত্তর পাওয়া যায়নি', 'No answer found') : 'No answer found');
        final actionTaken = data['action_taken']?.toString();
        final matchedImg = data['matched_image_data']?.toString();
        final contacts = (data['contacts'] is List) ? List.from(data['contacts']) : [];

        await OfflineAiAssistant.applyAiResponseActions(data, isBn: isBn);
        if (actionTaken == 'reminder_created' ||
            actionTaken == 'reminder_cancelled' ||
            actionTaken == 'medicine_added' ||
            actionTaken == 'medicine_taken') {
          _loadNextMedicine();
        } else if (actionTaken == 'memory_saved') {
          _syncOfflineAndCache();
        }

        final navTarget = data['navigate_to']?.toString();
        if (mounted) {
          setState(() {
            _currentAiAnswer = answer;
            _aiActionTaken = actionTaken;
            _aiMatchedImageBase64 = (matchedImg != null && matchedImg.isNotEmpty) ? matchedImg : null;
            _aiContacts = contacts;
            _isAiAsking = false;
          });
          _modalSetState?.call(() {});
          _speakAnswer(answer);
          if (actionTaken == 'navigate' && navTarget != null) {
            Future.delayed(const Duration(milliseconds: 900), () {
              if (!mounted) return;
              if (Navigator.canPop(context)) Navigator.pop(context);
              if (navTarget == 'timeline') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyTimelineScreen()));
              } else if (navTarget == 'medicines') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyMedicinesTodayScreen()));
              } else if (navTarget == 'reminders') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyRemindersScreen()));
              } else if (navTarget == 'profile') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              } else if (navTarget == 'medical_card') {
                _openMedicalId();
              }
            });
          }
        }
        return;
      }
    } catch (_) {}

    // Offline / Server unavailable fallback using local cached AI assistant
    final offlineResult = await OfflineAiAssistant.handleQuery(question, isBn: isBn);
    if (mounted) {
      final answer = offlineResult['answer']?.toString() ?? '';
      setState(() {
        _currentAiAnswer = answer;
        _aiActionTaken = offlineResult['action_taken']?.toString();
        _aiContacts = (offlineResult['contacts'] is List) ? List.from(offlineResult['contacts']) : [];
        _isAiAsking = false;
      });
      _modalSetState?.call(() {});
      _speakAnswer(answer);
    }
  }

  void _showAiAnswerBottomSheet(String initialQuestion) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            _modalSetState = setModalState;
            return Container(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDFA),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF99F6E4)),
                          ),
                          child: const Icon(Iconsax.magicpen, color: Color(0xFF0D9488), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.t('এআই উত্তর', 'CareMind AI Answer'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                          onPressed: () {
                            _stopTts();
                            Navigator.pop(bottomSheetCtx);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.message_question, size: 18, color: Color(0xFF0D9488)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              initialQuestion,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_isAiAsking) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          children: [
                            const CircularProgressIndicator(color: AppTheme.primary),
                            const SizedBox(height: 16),
                            Text(
                              context.t('একটু অপেক্ষা করুন, আপনার তথ্য খুঁজে দেখছি...', 'Searching for your memory...'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  OfflineAiAssistant.actionLabel(_aiActionTaken, isBn: context.isBn),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _currentAiAnswer ?? context.t('কোনো উত্তর পাওয়া যায়নি।', 'No answer found.'),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                                height: 1.5,
                              ),
                            ),
                            if (_aiMatchedImageBase64 != null) ...[
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: MemoryImageView(
                                  base64Data: _aiMatchedImageBase64!,
                                  height: 150,
                                  width: double.infinity,
                                ),
                              ),
                            ],
                            if (_aiContacts.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              ..._aiContacts.take(2).map((c) => Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () => OfflineAiAssistant.dialPhone(c['phone']?.toString()),
                                        icon: const Icon(Iconsax.call, size: 18),
                                        label: Text(
                                          '${context.t('কল করুন:', 'Call')} ${c['name']} (${c['phone']})',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF0F766E),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 11),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                  )),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                if (_isAiSpeaking) {
                                  _stopTts();
                                } else {
                                  _speakAnswer(_currentAiAnswer ?? '');
                                }
                                setModalState(() {});
                              },
                              icon: Icon(
                                _isAiSpeaking ? Icons.stop_rounded : Iconsax.volume_high,
                                color: AppTheme.primaryDark,
                              ),
                              label: Text(
                                _isAiSpeaking
                                    ? context.t('থামান', 'Stop voice')
                                    : context.t('পুনরায় শুনুন', 'Listen again'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: const BorderSide(color: Color(0xFF99F6E4), width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                _stopTts();
                                Navigator.pop(bottomSheetCtx);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                context.t('বুঝেছি, ধন্যবাদ', 'Got it, thanks'),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: () {
                            _stopTts();
                            Navigator.pop(bottomSheetCtx);
                            context.push(AppPaths.chat(ChatOwner.elderly));
                          },
                          icon: const Icon(Iconsax.messages_2, size: 18, color: AppTheme.primaryDark),
                          label: Text(
                            context.t('এআই চ্যাটে কথা চালিয়ে যান', 'Continue in AI Chat'),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryDark),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      _stopTts();
      _modalSetState = null;
    });
  }

  /// Bengali/English greeting for the current time of day.
  String _timeGreeting(BuildContext context) {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return context.t('শুভ সকাল', 'Good Morning');
    if (h >= 12 && h < 17) return context.t('শুভ দুপুর', 'Good Afternoon');
    if (h >= 17 && h < 20) return context.t('শুভ সন্ধ্যা', 'Good Evening');
    return context.t('শুভ রাত্রি', 'Good Night');
  }

  bool _sendingSos = false;

  void _triggerSos() async {
    // A frightened user may tap repeatedly; only one alert may be in flight.
    if (_sendingSos) return;
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.warning_2, size: 38, color: AppTheme.dangerSOS),
            ),
            const SizedBox(height: 16),
            Text(
              context.t('জরুরি সাহায্য চাইবেন?', 'Need Emergency Assistance?'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.textDark),
            ),
            const SizedBox(height: 8),
            Text(
              context.t('হ্যাঁ চাপলে আপনার সেবাকারী ও পরিবারের কাছে তাৎক্ষণিক অ্যালার্ট চলে যাবে।', 'Tapping yes will notify your family and caregivers immediately.'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 28),
            AppButton(
              text: context.t('হ্যাঁ, সাহায্য পাঠান', 'Yes, Send Emergency Alert'),
              icon: const Icon(Iconsax.danger, color: Colors.white, size: 20),
              type: AppButtonType.danger,
              onPressed: () => Navigator.pop(context, true),
            ),
            if (_careContacts.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppButton(
                text: context.t(
                  'সরাসরি কল করুন (${_careContacts.first['phone']})',
                  'Call ${_careContacts.first['name']} Directly',
                ),
                icon: const Icon(Iconsax.call, color: Color(0xFF0F766E), size: 20),
                type: AppButtonType.secondary,
                onPressed: () {
                  Navigator.pop(context, false);
                  OfflineAiAssistant.dialPhone(_careContacts.first['phone']?.toString());
                },
              ),
            ],
            const SizedBox(height: 12),
            AppButton(
              text: context.t('না, বাতিল করুন', 'No, Cancel'),
              type: AppButtonType.secondary,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      setState(() => _sendingSos = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(child: Text(context.t('জরুরি অ্যালার্ট পাঠানো হচ্ছে...', 'Sending emergency alert...'))),
            ],
          ),
          backgroundColor: AppTheme.dangerSOS,
          duration: const Duration(seconds: 30),
        ),
      );
      final response = await ApiClient.post('/alerts/sos', {});
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() => _sendingSos = false);
      } else {
        _sendingSos = false;
      }
      if (!mounted) return;
      if (response.statusCode == 200) {
        NotificationService().showInstantNotification(
          id: 999,
          title: context.t('জরুরি সহায়তা', 'Emergency Help'),
          body: context.t('আপনার পরিবার ও সেবাকারীকে জরুরি অ্যালার্ট পাঠানো হয়েছে!', 'Emergency alert sent to your family & caregivers!'),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t('আপনার পরিবার ও সেবাকারীকে জরুরি অ্যালার্ট পাঠানো হয়েছে!', 'Emergency alert sent to your family & caregivers!')),
            backgroundColor: AppTheme.dangerSOS,
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        final fallbackPhone = _careContacts.isNotEmpty ? _careContacts.first['phone']?.toString() : null;
        if (fallbackPhone != null && fallbackPhone.isNotEmpty) {
          showDialog(
            context: context,
            builder: (dCtx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                ApiClient.isOffline(response)
                    ? dCtx.t('ইন্টারনেট সংযোগ নেই!', 'No Internet Connection!')
                    : dCtx.t('অ্যালার্ট পাঠানো যায়নি!', 'Alert could not be sent!'),
                style: const TextStyle(color: AppTheme.dangerSOS, fontWeight: FontWeight.w800),
              ),
              content: Text(dCtx.t(
                'ইন্টারনেট না থাকায় অনলাইন অ্যালার্ট পাঠানো যায়নি। নিচের বাটনে চাপ দিয়ে সরাসরি ফোন কল করুন।',
                'Could not send online SOS without internet. Tap below to call your caregiver directly via cellular network.',
              )),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dCtx),
                  child: Text(dCtx.t('বন্ধ করুন', 'Close')),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(dCtx);
                    OfflineAiAssistant.dialPhone(fallbackPhone);
                  },
                  icon: const Icon(Iconsax.call),
                  label: Text(dCtx.t('কল করুন ($fallbackPhone)', 'Call ($fallbackPhone)')),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerSOS, foregroundColor: Colors.white),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.t('ইন্টারনেট সংযোগ না থাকায় জরুরি অ্যালার্ট পাঠানো যায়নি! অনুগ্রহ করে সরাসরি ফোন করুন।', 'Could not send SOS alert. Check internet or call emergency contact directly!')),
              backgroundColor: AppTheme.dangerSOS,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  void _openMedicalId() async {
    try {
      final res = await ApiClient.get('/me');
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body);
        final Map<String, dynamic> u = (data['user'] as Map?)?.cast<String, dynamic>() ?? {};
        final Map<String, dynamic> ep = (data['elderly_profile'] as Map?)?.cast<String, dynamic>() ?? {};
        final Map<String, dynamic> merged = {
          ...u,
          ...ep,
          'care_space_name': data['care_space_name'],
          'family_code': data['family_code'],
        };
        EmergencyMedicalCardDialog.show(context, merged);
        return;
      }
    } catch (_) {}
    if (mounted) {
      final auth = context.read<AuthState>();
      EmergencyMedicalCardDialog.show(context, (auth.user as Map?)?.cast<String, dynamic>() ?? {});
    }
  }

  void _confirmLogout(BuildContext context, AuthState auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Iconsax.logout, color: Color(0xFFDC2626), size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              ctx.t('লগআউট নিশ্চিতকরণ', 'Confirm Logout'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          ctx.t(
            'আপনি কি নিশ্চিত যে আপনি CareMind অ্যাপ থেকে লগআউট করতে চান?',
            'Are you sure you want to log out from CareMind?',
          ),
          style: const TextStyle(fontSize: 14, color: Color(0xFF475569)),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              ctx.t('বাতিল', 'Cancel'),
              style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ),
          AppButton(
            text: ctx.t('লগআউট করুন', 'Log Out'),
            type: AppButtonType.danger,
            isFullWidth: false,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            minHeight: 40,
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();
    final firstName = auth.user?['first_name'] ?? context.t('শ্রদ্ধেয় সদস্য', 'Valued Member');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.health_and_safety_rounded, color: AppTheme.primaryDark, size: 19),
            ),
            const SizedBox(width: 7),
            const Flexible(
              child: Text(
                'CareMind',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ],
        ),
        actions: [
          const LanguageToggle(),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            iconSize: 20,
            icon: const Icon(Icons.medical_services_rounded, color: Color(0xFFDC2626)),
            tooltip: context.t('জরুরি মেডিকেল আইডি (ICE)', 'Emergency Medical ID (ICE)'),
            onPressed: _openMedicalId,
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            iconSize: 20,
            icon: const Icon(Iconsax.user, color: AppTheme.primaryDark),
            tooltip: context.t('আমার প্রোফাইল', 'My Profile'),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.health_and_safety_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 12),
                  const Text('CareMind', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(
                    '$firstName (${context.t("বয়োজ্যেষ্ঠ", "Elderly")})',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13.5),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.medical_services_rounded, color: Color(0xFFDC2626)),
              title: Text(context.t('জরুরি মেডিকেল আইডি (ICE)', 'Emergency Medical ID (ICE)')),
              subtitle: Text(
                context.t('রক্তের গ্রুপ, অ্যালার্জি ও জরুরি যোগাযোগ', 'Blood group, allergies & contacts'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              onTap: () {
                Navigator.pop(context);
                _openMedicalId();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.user_edit, color: AppTheme.primary),
              title: Text(context.t('আমার প্রোফাইল', 'My Profile')),
              subtitle: Text(
                context.t('নিজের তথ্য ও পাসওয়ার্ড পরিবর্তন', 'View & edit your profile'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.health, color: Color(0xFF0284C7)),
              title: Text(context.t('আজকের ওষুধসমূহ', 'Today\'s Medicines')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyMedicinesTodayScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.notification_bing, color: Color(0xFFD97706)),
              title: Text(context.t('দৈনিক রিমাইন্ডার', 'Daily Reminders')),
              subtitle: Text(
                context.t('রিমাইন্ডার দেখুন, যোগ ও এডিট করুন', 'View, add & manage reminders'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyRemindersScreen()));
                _loadNextMedicine();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.calendar_1, color: Color(0xFFD97706)),
              title: Text(context.t('স্মৃতি ও গুরুত্বপূর্ণ তথ্য', 'Memory Timeline')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ElderlyTimelineScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.call, color: AppTheme.dangerSOS),
              title: Text(context.t('জরুরি সহায়তা', 'Emergency Help')),
              onTap: () {
                Navigator.pop(context);
                _triggerSos();
              },
            ),
            SwitchListTile(
              secondary: Icon(
                _speakAnswers ? Iconsax.volume_high : Iconsax.volume_cross,
                color: _speakAnswers ? AppTheme.primary : const Color(0xFF94A3B8),
              ),
              title: Text(context.t('ভয়েস উত্তর', 'Voice Responses')),
              subtitle: Text(
                context.t('AI উত্তর উচ্চস্বরে পড়ে শোনাবে', 'Read AI answers aloud'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              value: _speakAnswers,
              activeThumbColor: AppTheme.primary,
              onChanged: (val) => setState(() => _speakAnswers = val),
            ),
            const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Iconsax.logout, color: Color(0xFFDC2626), size: 18),
              ),
              title: Text(
                context.t('লগআউট', 'Log Out'),
                style: const TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                context.t('অ্যাকাউন্ট থেকে প্রস্থান করুন', 'Sign out of your account'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(context, auth);
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 520,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Personalized Greeting Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0D9488).withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Iconsax.user, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_timeGreeting(context)}, $firstName 👋',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.t('আজ আপনাকে কীভাবে সাহায্য করতে পারি?', 'How can I help you today?'),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Direct Voice Assistant & Quick Questions Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _isListening ? const Color(0xFF14B8A6) : const Color(0xFFE2E8F0),
                      width: _isListening ? 2.0 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isListening
                            ? const Color(0xFF0D9488).withValues(alpha: 0.18)
                            : Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDFA),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF99F6E4)),
                            ),
                            child: const Icon(Iconsax.magicpen, color: Color(0xFF0D9488), size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.t('সরাসরি কথা বলুন', 'Direct Voice Assistant'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _isListening
                                      ? context.t('কথা শুনছি... বলুন', 'Listening... speak now')
                                      : context.t('মাইক্রোফোনে চাপ দিয়ে প্রশ্ন করুন', 'Tap microphone & speak'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _isListening ? const Color(0xFF0D9488) : const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!_isListening)
                            TextButton.icon(
                              onPressed: () => context.push(AppPaths.chat(ChatOwner.elderly)),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primaryDark,
                                backgroundColor: const Color(0xFFF0FDFA),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Iconsax.messages_2, size: 16),
                              label: Text(context.t('চ্যাট', 'Chat'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                            ),
                          if (_isListening)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFFECDD3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFEF4444),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    context.t('রেকর্ড হচ্ছে', 'LIVE'),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFDC2626),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Voice Spectrum Visualizer or Big Mic Button
                      if (_isListening) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDFA),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: VoiceSpectrumVisualizer(
                            isListening: _isListening,
                            soundLevel: _soundLevel,
                            onStop: _toggleListening,
                          ),
                        ),
                        if (_lastSpokenQuestion.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            '"$_lastSpokenQuestion"',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0D9488),
                            ),
                          ),
                        ],
                      ] else ...[
                        InkWell(
                          onTap: _toggleListening,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0D9488), Color(0xFF14B8A6)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0D9488).withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Iconsax.microphone, color: Colors.white, size: 24),
                                const SizedBox(width: 10),
                                Text(
                                  context.t('মাইক চেপে কথা বলুন', 'Tap & Speak to AI'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildQuickChip(
                            label: context.t('চশমা কোথায়?', 'Glasses?'),
                            question: context.t('আমার চশমা কোথায়?', 'Where are my glasses?'),
                          ),
                          _buildQuickChip(
                            label: context.t('আজ কি ওষুধ?', 'Medicines?'),
                            question: context.t('আমার কি কি ওষুধ আছে?', 'What are my medicines today?'),
                          ),
                          _buildQuickChip(
                            label: context.t('কেমন আছো?', 'How are you?'),
                            question: context.t('কেমন আছো?', 'How are you?'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Offline Mode Badge
                if (_isOffline)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Iconsax.wifi_square, size: 18, color: Color(0xFFD97706)),
                        const SizedBox(width: 8),
                        Text(
                          context.t('অফলাইন মোড: সংরক্ষিত ওষুধ দেখানো হচ্ছে', 'Offline Mode: Showing cached medicines'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                        ),
                      ],
                    ),
                  ),

                // Daily mood check-in (companion feature)
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: MoodCheckInCard(),
                ),

                // The calm space (breathing, orientation); gentler wording in the evening
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: CalmEntryCard(),
                ),

                // Reminiscence: a talk about the person's own memories and photos
                const Padding(
                  padding: EdgeInsets.only(bottom: 20),
                  child: ReminisceEntryCard(),
                ),

                // Next Medicine Card
                if (_nextMedicine != null) ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB), // Warm amber background
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Iconsax.clock, color: Color(0xFFD97706), size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.t('পরবর্তী ওষুধের সময় হয়েছে:', 'Upcoming Medication:'),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFB45309)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_nextMedicine!['medicine_name']} (${_nextMedicine!['time_of_day']})',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF78350F)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          text: context.t('ওষুধ খেয়েছি', 'Mark as Taken'),
                          icon: const Icon(Iconsax.tick_circle, size: 18, color: Colors.white),
                          type: AppButtonType.warning,
                          onPressed: _markNextMedicineTaken,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ] else if (!_loading && _missedToday > 0) ...[
                  // Doses that were not taken on time must never be reported as "all done".
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFED7AA)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.warning_2, color: Color(0xFFC2410C), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.t(
                              'আজ $_missedToday টি ওষুধ সময়মতো খাওয়া হয়নি। দেরিতে খাওয়ার আগে সেবাকারী বা ডাক্তারের পরামর্শ নিন।',
                              '$_missedToday dose(s) were not taken on time today. Ask your caregiver or doctor before taking a late dose.',
                            ),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF9A3412)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ] else if (!_loading) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.tick_circle, color: Color(0xFF059669), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.t('আজকের কোনো ওষুধ বাকি নেই! আপনি সুস্থ আছেন।', 'No pending medicines for today! Stay healthy.'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF065F46)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                if (_healthReminders.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Iconsax.notification_bing, color: Color(0xFFD97706), size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                context.t('দৈনিক স্বাস্থ্য রিমাইন্ডার', 'Daily Health Reminders'),
                                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ElderlyRemindersScreen()),
                                );
                                _loadNextMedicine();
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                context.t('পরিচালনা', 'Manage'),
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.primaryDark),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ..._healthReminders.take(4).map((rem) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Icon(Iconsax.clock, size: 16, color: AppTheme.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      rem['title'] ?? '',
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      rem['time_of_day'] ?? '',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // Organized 2x2 Core Services Grid
                Text(
                  context.t('প্রয়োজনীয় সেবা', 'Quick Services'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF334155)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildGridServiceCard(
                        title: context.t('আজকের ওষুধ', "Today's Meds"),
                        subtitle: context.t('খাওয়া, এডিট ও ডিলিট', 'Track, edit & delete'),
                        icon: Iconsax.health,
                        color: const Color(0xFF0284C7),
                        bgColor: const Color(0xFFE0F2FE),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ElderlyMedicinesTodayScreen()),
                          );
                          _loadNextMedicine();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildGridServiceCard(
                        title: context.t('স্মৃতি লিখুন', 'Save Memory'),
                        subtitle: context.t('ছবি বা ভয়েস নোট', 'Add note or photo'),
                        icon: Iconsax.book_saved,
                        color: const Color(0xFF4F46E5),
                        bgColor: const Color(0xFFEEF2FF),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ElderlyRecordMemoryScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildGridServiceCard(
                        title: context.t('সংরক্ষিত স্মৃতি', 'Saved Memories'),
                        subtitle: context.t('দেখুন, এডিট ও ডিলিট', 'View, edit & delete'),
                        icon: Iconsax.gallery,
                        color: const Color(0xFF0D9488),
                        bgColor: const Color(0xFFCCFBF1),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ElderlyTimelineScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildGridServiceCard(
                        title: context.t('মেডিকেল আইডি', 'Medical Card'),
                        subtitle: context.t('রক্তের গ্রুপ ও ডাক্তার', 'Blood, allergies & ICE'),
                        icon: Icons.medical_services_rounded,
                        color: const Color(0xFFDC2626),
                        bgColor: const Color(0xFFFEE2E2),
                        onTap: _openMedicalId,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Emergency SOS Banner Button
                InkWell(
                  onTap: _triggerSos,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFECDD3), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE11D48).withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFE11D48),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Iconsax.warning_2, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.t('জরুরি সাহায্য', 'Emergency Help'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF9F1239),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.t('বিপদ হলে এক চাপে পরিবারের কাছে বার্তা পাঠান', 'One-touch emergency alert to family & caregivers'),
                                style: const TextStyle(fontSize: 13, color: Color(0xFFBE123C)),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Iconsax.arrow_right_3, size: 16, color: Color(0xFF9F1239)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridServiceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChip({required String label, required String question}) {
    return InkWell(
      onTap: () => _askAi(question),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
      ),
    );
  }
}
