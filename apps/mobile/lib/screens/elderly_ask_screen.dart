import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../widgets/voice_spectrum_visualizer.dart';
import '../widgets/memory_image_view.dart';
import '../services/offline_ai_assistant.dart';
import '../locale_state.dart';
import 'elderly_timeline_screen.dart';
import 'elderly_medicines_today_screen.dart';
import 'caregiver_alerts_screen.dart';
import 'caregiver_memory_bank_screen.dart';
import 'caregiver_medicine_manager_screen.dart';
import 'caregiver_adherence_report_screen.dart';
import 'my_profile_screen.dart';

class ElderlyAskScreen extends StatefulWidget {
  final bool speakAnswer;
  final int? elderlyId;
  final bool isCaregiverMode;

  const ElderlyAskScreen({
    super.key,
    this.speakAnswer = true,
    this.elderlyId,
    this.isCaregiverMode = false,
  });

  @override
  State<ElderlyAskScreen> createState() => _ElderlyAskScreenState();
}

class _ElderlyAskScreenState extends State<ElderlyAskScreen> {
  final _textCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isListening = false;
  double _soundLevel = 0.0;
  String _answer = '';
  String? _actionTaken;
  String? _matchedImageBase64;
  List _contacts = [];
  bool _isSpeaking = false;
  bool _isLoading = false;
  bool _submittedForSpeech = false;

  List<String> _getSuggestedQuestions(BuildContext context) => widget.isCaregiverMode
      ? [
          context.t('রাত ৯টায় নাপা ৫০০mg ওষুধ সেভ কর', 'Add Napa 500mg medicine at 9 PM'),
          context.t('বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও', 'Remind to walk at 5 PM'),
          context.t('আলমারির দ্বিতীয় ড্রয়ারে চশমা আছে, সেভ কর', 'Save glasses are in second drawer'),
          context.t('আজকের ওষুধের অবস্থা কী?', "What is today's medicine status?"),
        ]
      : [
          context.t('কেমন আছো?', 'How are you?'),
          context.t('সকাল ৯টায় নাপা ৫০০mg সেট কর', 'Save Napa 500mg at 9 AM'),
          context.t('আমার ছেলে গতকাল এসেছিল, এটা সেভ কর', 'Remember my son visited yesterday'),
          context.t('আমার চশমা কোথায়?', 'Where are my glasses?'),
          context.t('বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও', 'Remind me to walk at 5 PM'),
        ];

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
    // Pre-warm backend silently so Render responds fast when user speaks
    ApiClient.get('/health').then((_) {}, onError: (_) {});
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    _textCtrl.dispose();
    super.dispose();
  }

  void _initSpeech() async {
    try {
      await _speech.initialize();
    } catch (_) {}
  }

  void _initTts() async {
    try {
      await _flutterTts.setLanguage("bn-BD");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.85);

      _flutterTts.setStartHandler(() {
        if (mounted) setState(() => _isSpeaking = true);
      });
      _flutterTts.setCompletionHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
      });
    } catch (_) {}
  }

  void _listen() async {
    final isBn = context.isBn;
    if (!_isListening) {
      _submittedForSpeech = false;
      bool available = await _speech.initialize(
        onError: (_) {
          if (mounted) setState(() { _isListening = false; _soundLevel = 0.0; });
        },
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() { _isListening = false; _soundLevel = 0.0; });
            if (!_submittedForSpeech && _textCtrl.text.trim().isNotEmpty) {
              _submittedForSpeech = true;
              _ask();
            }
          }
        },
      );
      if (available) {
        setState(() {
          _isListening = true;
          _soundLevel = 0.0;
        });
        _speech.listen(
          localeId: isBn ? 'bn_BD' : 'en_US',
          onSoundLevelChange: (level) {
            if (mounted) setState(() => _soundLevel = level);
          },
          onResult: (val) {
            setState(() {
              _textCtrl.text = val.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() {
        _isListening = false;
        _soundLevel = 0.0;
      });
      await _speech.stop();
      if (!_submittedForSpeech && _textCtrl.text.trim().isNotEmpty) {
        _submittedForSpeech = true;
        _ask();
      }
    }
  }

  void _speakCurrentAnswer() async {
    if (_answer.isNotEmpty) {
      final isBn = mounted ? context.isBn : true;
      await _flutterTts.setLanguage(isBn ? "bn-BD" : "en-US");
      await _flutterTts.stop();
      await _flutterTts.speak(_answer);
    }
  }

  void _askWithPrompt(String prompt) {
    _textCtrl.text = prompt;
    _ask();
  }

  void _ask() async {
    final q = _textCtrl.text.trim();
    if (q.isEmpty) return;
    final isBn = context.isBn;

    setState(() {
      _isLoading = true;
      _answer = '';
      _actionTaken = null;
      _matchedImageBase64 = null;
      _contacts = [];
    });

    try {
      final response = await ApiClient.post('/ask', {
        'question': q,
        'lang': isBn ? 'bn' : 'en',
        'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
        if (widget.elderlyId != null) 'elderly_id': widget.elderlyId,
      });
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final receivedAnswer = data['answer'] ?? (mounted ? context.t('কোনো উত্তর পাওয়া যায়নি', 'No answer found') : 'No answer found');
        final actionTaken = data['action_taken']?.toString();
        final matchedImg = data['matched_image_data']?.toString();
        final contacts = (data['contacts'] is List) ? List.from(data['contacts']) : [];
        final navTarget = data['navigate_to']?.toString();

        await OfflineAiAssistant.applyAiResponseActions(
          data,
          isBn: isBn,
          scheduleOnDevice: !widget.isCaregiverMode,
        );

        if (mounted) {
          if (actionTaken == 'ask_medicine_details' ||
              actionTaken == 'ask_memory_details' ||
              actionTaken == 'ask_reminder_details' ||
              actionTaken == 'medicine_added' ||
              actionTaken == 'memory_saved' ||
              actionTaken == 'reminder_created') {
            _textCtrl.clear();
          }
          setState(() {
            _answer = receivedAnswer;
            _actionTaken = actionTaken;
            _matchedImageBase64 = (matchedImg != null && matchedImg.isNotEmpty) ? matchedImg : null;
            _contacts = contacts;
            _isLoading = false;
          });

          if (widget.speakAnswer && _answer.isNotEmpty) {
            _speakCurrentAnswer();
          }
          if (actionTaken == 'navigate' && navTarget != null) {
            Future.delayed(const Duration(milliseconds: 900), () {
              if (!mounted) return;
              if (navTarget == 'timeline') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => widget.isCaregiverMode
                        ? CaregiverMemoryBankScreen(initialElderlyId: widget.elderlyId)
                        : const ElderlyTimelineScreen(),
                  ),
                );
              } else if (navTarget == 'medicines') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => widget.isCaregiverMode
                        ? CaregiverMedicineManagerScreen(initialElderlyId: widget.elderlyId)
                        : const ElderlyMedicinesTodayScreen(),
                  ),
                );
              } else if (navTarget == 'alerts') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CaregiverAlertsScreen()));
              } else if (navTarget == 'report') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaregiverAdherenceReportScreen(elderlyId: widget.elderlyId),
                  ),
                );
              } else if (navTarget == 'profile' || navTarget == 'medical_card') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyProfileScreen()));
              }
            });
          }
        }
        return;
      }
    } catch (_) {}

    // Offline fallback
    final offlineResult = await OfflineAiAssistant.handleQuery(q, isBn: isBn);
    if (mounted) {
      setState(() {
        _answer = offlineResult['answer']?.toString() ?? '';
        _actionTaken = offlineResult['action_taken']?.toString();
        _contacts = (offlineResult['contacts'] is List) ? List.from(offlineResult['contacts']) : [];
        _isLoading = false;
      });
      if (widget.speakAnswer && _answer.isNotEmpty) {
        _speakCurrentAnswer();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(context.t('স্মৃতি জিজ্ঞাসা করুন', 'Ask CareMind AI'), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          const LanguageToggle(),
          if (_answer.isNotEmpty)
            IconButton(
              icon: Icon(
                _isSpeaking ? Iconsax.volume_high : Iconsax.volume_cross,
                color: _isSpeaking ? AppTheme.primary : const Color(0xFF64748B),
              ),
              tooltip: context.t('উত্তর শুনুন', 'Listen to answer'),
              onPressed: _speakCurrentAnswer,
            ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 520,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Input Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _textCtrl,
                        style: const TextStyle(fontSize: 18, color: AppTheme.textDark, fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          hintText: context.t('কী জানতে চান লিখুন বা বলুন...', 'Type or speak what you need...'),
                          hintStyle: const TextStyle(fontSize: 16, color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          prefixIcon: const Icon(Iconsax.search_normal, color: AppTheme.primary),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isListening ? Iconsax.microphone : Iconsax.microphone_slash,
                              size: 28,
                              color: _isListening ? AppTheme.dangerSOS : AppTheme.primary,
                            ),
                            tooltip: context.t('মাইক্রোফোন', 'Microphone'),
                            onPressed: _listen,
                          ),
                        ),
                        onSubmitted: (_) => _ask(),
                      ),
                      if (_isListening)
                        VoiceSpectrumVisualizer(
                          isListening: _isListening,
                          soundLevel: _soundLevel,
                          onStop: _listen,
                        ),
                      const SizedBox(height: 14),
                      AppButton(
                        text: context.t('খুঁজুন', 'Search AI'),
                        icon: const Icon(Iconsax.magicpen, size: 18, color: Colors.white),
                        isLoading: _isLoading,
                        type: AppButtonType.primary,
                        onPressed: _isLoading ? null : _ask,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Quick Prompt Chips
                Text(
                  context.t('দ্রুত প্রশ্ন নির্বাচন করুন:', 'Quick Suggested Questions:'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _getSuggestedQuestions(context).map((q) {
                    return InkWell(
                      onTap: () => _askWithPrompt(q),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Iconsax.message_question, size: 15, color: AppTheme.primary),
                            const SizedBox(width: 6),
                            Text(
                              q,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF334155), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // AI Response Card
                if (_answer.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFCCFBF1), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0D9488).withOpacity(0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Iconsax.lamp_on, size: 16, color: AppTheme.primaryDark),
                                  const SizedBox(width: 6),
                                  Text(
                                    OfflineAiAssistant.actionLabel(_actionTaken, isBn: context.isBn),
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryDark),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: Icon(
                                _isSpeaking ? Iconsax.volume_high : Iconsax.volume_low,
                                color: AppTheme.primary,
                                size: 26,
                              ),
                              tooltip: context.t('উচ্চস্বরে শুনুন', 'Listen aloud'),
                              onPressed: _speakCurrentAnswer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _answer,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                            height: 1.5,
                          ),
                        ),
                        if (_matchedImageBase64 != null) ...[
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: MemoryImageView(
                              base64Data: _matchedImageBase64!,
                              height: 170,
                              width: double.infinity,
                            ),
                          ),
                        ],
                        if (_contacts.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          ..._contacts.take(2).map((c) => Padding(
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
                                      backgroundColor: AppTheme.primaryDark,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
