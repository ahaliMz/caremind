import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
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

class _AiChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final DateTime time;
  final String? actionTaken;
  final String? matchedImageBase64;
  final List contacts;
  final Map<String, dynamic>? createdMedicine;
  final Map<String, dynamic>? createdReminder;
  final List<String> suggestedReplies;
  final String? navigateTo;
  final bool isOffline;

  _AiChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.time,
    this.actionTaken,
    this.matchedImageBase64,
    this.contacts = const [],
    this.createdMedicine,
    this.createdReminder,
    this.suggestedReplies = const [],
    this.navigateTo,
    this.isOffline = false,
  });
}

class ElderlyAskScreen extends StatefulWidget {
  final bool speakAnswer;
  final int? elderlyId;
  final bool isCaregiverMode;
  final String? initialPrompt;

  const ElderlyAskScreen({
    super.key,
    this.speakAnswer = true,
    this.elderlyId,
    this.isCaregiverMode = false,
    this.initialPrompt,
  });

  @override
  State<ElderlyAskScreen> createState() => _ElderlyAskScreenState();
}

class _ElderlyAskScreenState extends State<ElderlyAskScreen> {
  final _textCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  final List<_AiChatMessage> _messages = [];
  bool _isListening = false;
  double _soundLevel = 0.0;
  bool _autoSpeak = true;
  String? _speakingMsgId;
  bool _isLoading = false;
  bool _submittedForSpeech = false;
  bool _serverReady = false;
  bool _warmingUp = true;

  @override
  void initState() {
    super.initState();
    _autoSpeak = widget.speakAnswer;
    _initSpeech();
    _initTts();
    _warmUpBackend();
    if (widget.initialPrompt != null && widget.initialPrompt!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendPrompt(widget.initialPrompt!.trim());
      });
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _warmUpBackend() async {
    try {
      final res = await ApiClient.get('/health');
      if (mounted) {
        setState(() {
          _serverReady = res.statusCode == 200;
          _warmingUp = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _serverReady = false;
          _warmingUp = false;
        });
      }
    }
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
      await _flutterTts.setSpeechRate(0.86);

      _flutterTts.setCompletionHandler(() {
        if (mounted) setState(() => _speakingMsgId = null);
      });
      _flutterTts.setCancelHandler(() {
        if (mounted) setState(() => _speakingMsgId = null);
      });
    } catch (_) {}
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _listen() async {
    final isBn = context.isBn;
    if (!_isListening) {
      await _flutterTts.stop();
      if (mounted) setState(() => _speakingMsgId = null);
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
              _textCtrl.selection = TextSelection.fromPosition(
                TextPosition(offset: _textCtrl.text.length),
              );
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

  Future<void> _toggleSpeak(_AiChatMessage msg) async {
    final isBn = context.isBn;
    if (_speakingMsgId == msg.id) {
      await _flutterTts.stop();
      if (mounted) setState(() => _speakingMsgId = null);
      return;
    }
    await _flutterTts.setLanguage(isBn ? "bn-BD" : "en-US");
    await _flutterTts.stop();
    if (mounted) setState(() => _speakingMsgId = msg.id);
    await _flutterTts.speak(msg.text);
  }

  void _sendPrompt(String prompt) {
    _textCtrl.text = prompt;
    _ask();
  }

  void _openNavigationTarget(String? navTarget) {
    if (!mounted || navTarget == null) return;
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
  }

  void _ask() async {
    final q = _textCtrl.text.trim();
    if (q.isEmpty || _isLoading) return;
    final isBn = context.isBn;

    _textCtrl.clear();
    await _flutterTts.stop();

    final userMsg = _AiChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      isUser: true,
      text: q,
      time: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isLoading = true;
      _speakingMsgId = null;
    });
    _scrollToBottom();

    try {
      final response = await ApiClient.post('/ask', {
        'question': q,
        'lang': isBn ? 'bn' : 'en',
        'tz_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
        if (widget.elderlyId != null) 'elderly_id': widget.elderlyId,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final receivedAnswer = data['answer']?.toString() ??
            (mounted ? context.t('কোনো উত্তর পাওয়া যায়নি', 'No answer found') : 'No answer found');
        final actionTaken = data['action_taken']?.toString();
        final matchedImg = data['matched_image_data']?.toString();
        final contacts = (data['contacts'] is List) ? List.from(data['contacts']) : [];
        final navTarget = data['navigate_to']?.toString();
        final createdMed = (data['created_medicine'] is Map)
            ? Map<String, dynamic>.from(data['created_medicine'])
            : null;
        final createdRem = (data['created_reminder'] is Map)
            ? Map<String, dynamic>.from(data['created_reminder'])
            : null;
        final suggested = (data['suggested_replies'] is List)
            ? List<String>.from(data['suggested_replies'].map((e) => e.toString()))
            : <String>[];

        await OfflineAiAssistant.applyAiResponseActions(
          data,
          isBn: isBn,
          scheduleOnDevice: !widget.isCaregiverMode,
        );

        final aiMsg = _AiChatMessage(
          id: 'a_${DateTime.now().microsecondsSinceEpoch}',
          isUser: false,
          text: receivedAnswer,
          time: DateTime.now(),
          actionTaken: actionTaken,
          matchedImageBase64: (matchedImg != null && matchedImg.isNotEmpty) ? matchedImg : null,
          contacts: contacts,
          createdMedicine: createdMed,
          createdReminder: createdRem,
          suggestedReplies: suggested,
          navigateTo: navTarget,
        );

        if (mounted) {
          setState(() {
            _serverReady = true;
            _messages.add(aiMsg);
            _isLoading = false;
          });
          _scrollToBottom();

          if (_autoSpeak && aiMsg.text.isNotEmpty) {
            _toggleSpeak(aiMsg);
          }
          if (actionTaken == 'navigate' && navTarget != null) {
            Future.delayed(const Duration(milliseconds: 900), () => _openNavigationTarget(navTarget));
          }
        }
        return;
      }
    } catch (_) {}

    // Offline / Server unavailable fallback
    final offlineResult = await OfflineAiAssistant.handleQuery(q, isBn: isBn);
    final offlineMsg = _AiChatMessage(
      id: 'a_${DateTime.now().microsecondsSinceEpoch}',
      isUser: false,
      text: offlineResult['answer']?.toString() ?? '',
      time: DateTime.now(),
      actionTaken: offlineResult['action_taken']?.toString(),
      contacts: (offlineResult['contacts'] is List) ? List.from(offlineResult['contacts']) : [],
      isOffline: true,
    );

    if (mounted) {
      setState(() {
        _messages.add(offlineMsg);
        _isLoading = false;
      });
      _scrollToBottom();
      if (_autoSpeak && offlineMsg.text.isNotEmpty) {
        _toggleSpeak(offlineMsg);
      }
    }
  }

  List<String> _quickPrompts(BuildContext context) => widget.isCaregiverMode
      ? [
          context.t('কেমন আছো?', 'How are you?'),
          context.t('রাত ৯টায় নাপা ৫০০mg সেট কর', 'Set Napa 500mg at 9 PM'),
          context.t('বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও', 'Remind to walk at 5 PM'),
          context.t('আমার কি কি ওষুধ আছে?', 'What medicines are saved?'),
        ]
      : [
          context.t('কেমন আছো?', 'How are you?'),
          context.t('আমার ওষুধটা তুমি সেট করো', 'Set my medicine'),
          context.t('আমার ছেলে গতকাল এসেছিল, এটা সেভ কর', 'Save my son visited yesterday'),
          context.t('আমার চশমা কোথায়?', 'Where are my glasses?'),
          context.t('আজকে কি বার?', 'What day is today?'),
          context.t('জ্বর হলে কি করবো?', 'What to do for fever?'),
        ];

  Color _badgeBg(String? action) {
    switch (action) {
      case 'medicine_added':
      case 'medicine_taken':
      case 'ask_medicine_details':
        return const Color(0xFFECFDF5);
      case 'memory_saved':
      case 'ask_memory_details':
        return const Color(0xFFEFF6FF);
      case 'reminder_created':
      case 'ask_reminder_details':
        return const Color(0xFFFFFBEB);
      case 'sos_triggered':
      case 'offer_call':
        return const Color(0xFFFFF1F2);
      default:
        return AppTheme.primaryLight;
    }
  }

  Color _badgeFg(String? action) {
    switch (action) {
      case 'medicine_added':
      case 'medicine_taken':
      case 'ask_medicine_details':
        return const Color(0xFF047857);
      case 'memory_saved':
      case 'ask_memory_details':
        return const Color(0xFF1D4ED8);
      case 'reminder_created':
      case 'ask_reminder_details':
        return const Color(0xFFB45309);
      case 'sos_triggered':
      case 'offer_call':
        return AppTheme.dangerSOS;
      default:
        return AppTheme.primaryDark;
    }
  }

  String _formatTime(DateTime t) {
    final hh = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final mm = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $suffix';
  }

  void _showFullImage(String base64Data) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: MemoryImageView(base64Data: base64Data, width: double.infinity, height: 420),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBn = context.isBn;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleSpacing: 8,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Iconsax.magicpen5, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t('CareMind এআই', 'CareMind AI'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _warmingUp
                              ? AppTheme.amber
                              : (_serverReady ? AppTheme.success : const Color(0xFF94A3B8)),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _warmingUp
                            ? context.t('সংযোগ হচ্ছে...', 'Connecting...')
                            : (_serverReady
                                ? context.t('সক্রিয় সহকারী', 'Live Assistant')
                                : context.t('লোকাল ব্যাকআপ', 'Offline Ready')),
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.t('স্বয়ংক্রিয় ভয়েস উত্তর', 'Auto Voice Readout'),
            icon: Icon(
              _autoSpeak ? Iconsax.volume_high : Iconsax.volume_slash,
              color: _autoSpeak ? AppTheme.primary : AppTheme.textMuted,
              size: 22,
            ),
            onPressed: () async {
              setState(() => _autoSpeak = !_autoSpeak);
              if (!_autoSpeak) {
                await _flutterTts.stop();
                if (mounted) setState(() => _speakingMsgId = null);
              }
            },
          ),
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: context.t('নতুন চ্যাট', 'New Chat'),
              icon: const Icon(Iconsax.refresh, color: AppTheme.textMuted, size: 21),
              onPressed: () async {
                await _flutterTts.stop();
                setState(() {
                  _messages.clear();
                  _speakingMsgId = null;
                });
              },
            ),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: LanguageToggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 620,
          child: Column(
            children: [
              Expanded(
                child: _messages.isEmpty
                    ? _buildWelcomeDashboard(context, isBn)
                    : _buildChatThread(context, isBn),
              ),
              _buildComposerBar(context, isBn),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeDashboard(BuildContext context, bool isBn) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      children: [
        // Hero Gradient Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF0D9488), Color(0xFF14B8A6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.24),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Iconsax.lamp_charge, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.t('আপনার ব্যক্তিগত AI সহকারী', 'Your Personal Care AI'),
                      style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                context.t(
                  'ওষুধ সেট করা, স্মৃতি সংরক্ষণ, রিমাইন্ডার দেওয়া বা জরুরি সাহায্য — মুখে বলুন বা নিচে টাইপ করুন।',
                  'Speak or type naturally to schedule medicines, save memories, set reminders, or get help.',
                ),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.94), fontSize: 14.5, height: 1.45),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        Text(
          context.t('এক ট্যাপে শুরু করুন', 'Quick Actions'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF475569)),
        ),
        const SizedBox(height: 10),

        // 2x2 Quick Action Cards
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Iconsax.health,
                color: const Color(0xFF059669),
                bgColor: const Color(0xFFECFDF5),
                title: context.t('ওষুধ সেট করুন', 'Add Medicine'),
                subtitle: context.t('নতুন ওষুধ ও অ্যালার্ম', 'Schedule daily dose'),
                onTap: () => _sendPrompt(context.t('আমার ওষুধটা তুমি সেট করো', 'Add a medicine')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Iconsax.archive_book,
                color: const Color(0xFF2563EB),
                bgColor: const Color(0xFFEFF6FF),
                title: context.t('স্মৃতি সেভ করুন', 'Save Memory'),
                subtitle: context.t('গুরুত্বপূর্ণ তথ্য রাখুন', 'Store personal note'),
                onTap: () => _sendPrompt(context.t('স্মৃতি অ্যাড করতে চাই', 'Save a memory')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Iconsax.alarm,
                color: const Color(0xFFD97706),
                bgColor: const Color(0xFFFFFBEB),
                title: context.t('রিমাইন্ডার দিন', 'Set Reminder'),
                subtitle: context.t('হাঁটা বা কাজের সময়', 'Daily task alert'),
                onTap: () => _sendPrompt(context.t('রিমাইন্ডার সেট করো', 'Set a reminder')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Iconsax.call_calling,
                color: AppTheme.dangerSOS,
                bgColor: const Color(0xFFFFF1F2),
                title: context.t('পরিবারকে কল', 'Call Family'),
                subtitle: context.t('দ্রুত সাহায্য ও নম্বর', 'Caregiver / Doctor'),
                onTap: () => _sendPrompt(context.t('কেয়ারগিভারকে কল দাও', 'Call my caregiver')),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),
        Text(
          context.t('কথা বলে দেখুন:', 'Try asking:'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF475569)),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickPrompts(context).map((prompt) {
            return InkWell(
              onTap: () => _sendPrompt(prompt),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Iconsax.message_text, size: 15, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      prompt,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppTheme.textDark),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildChatThread(BuildContext context, bool isBn) {
    final totalCount = _messages.length + (_isLoading ? 1 : 0);
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
      itemCount: totalCount,
      itemBuilder: (ctx, idx) {
        if (_isLoading && idx == _messages.length) {
          return _buildTypingBubble(context);
        }
        final msg = _messages[idx];
        final isLastAi = !msg.isUser && idx == _messages.length - 1;
        return msg.isUser
            ? _buildUserBubble(msg)
            : _buildAiBubble(context, msg, showReplies: isLastAi);
      },
    );
  }

  Widget _buildUserBubble(_AiChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, left: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(6),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.16),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              msg.text,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(msg.time),
            style: const TextStyle(fontSize: 11, color: AppTheme.textSubtle),
          ),
        ],
      ),
    );
  }

  Widget _buildAiBubble(BuildContext context, _AiChatMessage msg, {bool showReplies = false}) {
    final isSpeakingThis = _speakingMsgId == msg.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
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
                        color: _badgeBg(msg.actionTaken),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Iconsax.magicpen, size: 14, color: _badgeFg(msg.actionTaken)),
                          const SizedBox(width: 5),
                          Text(
                            OfflineAiAssistant.actionLabel(msg.actionTaken, isBn: context.isBn),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _badgeFg(msg.actionTaken)),
                          ),
                        ],
                      ),
                    ),
                    if (msg.isOffline) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          context.t('অফলাইন', 'Offline'),
                          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.textMuted),
                        ),
                      ),
                    ],
                    const Spacer(),
                    InkWell(
                      onTap: () => _toggleSpeak(msg),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isSpeakingThis ? AppTheme.primaryLight : const Color(0xFFF8FAFC),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isSpeakingThis ? Icons.stop_rounded : Iconsax.volume_high,
                          color: isSpeakingThis ? AppTheme.primaryDark : AppTheme.primary,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SelectableText(
                  msg.text,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                    height: 1.5,
                  ),
                ),

                // Structured Medicine Card
                if (msg.createdMedicine != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.health, color: Color(0xFF047857), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${msg.createdMedicine!['name'] ?? ''} • ${msg.createdMedicine!['dosage'] ?? ''}',
                                style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF065F46), fontSize: 14.5),
                              ),
                              if (msg.createdMedicine!['schedules'] is List)
                                Text(
                                  '${context.t('সময়:', 'Time:')} ${(msg.createdMedicine!['schedules'] as List).map((s) => s['time_of_day']).join(', ')}',
                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF047857), fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _openNavigationTarget('medicines'),
                          child: Text(context.t('দেখুন', 'View'), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                ],

                // Structured Reminder Card
                if (msg.createdReminder != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.alarm, color: Color(0xFFB45309), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${msg.createdReminder!['title'] ?? ''} (${msg.createdReminder!['time_of_day'] ?? ''})',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF92400E), fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Memory Saved Quick Button
                if (msg.actionTaken == 'memory_saved' && !msg.isOffline) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _openNavigationTarget('timeline'),
                    icon: const Icon(Iconsax.gallery, size: 16),
                    label: Text(context.t('স্মৃতির টাইমলাইন দেখুন', 'View Memory Timeline')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1D4ED8),
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],

                // Matched Memory Image Preview
                if (msg.matchedImageBase64 != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showFullImage(msg.matchedImageBase64!),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: MemoryImageView(
                        base64Data: msg.matchedImageBase64!,
                        height: 170,
                        width: double.infinity,
                      ),
                    ),
                  ),
                ],

                // Emergency / Caregiver Quick Call Buttons
                if (msg.contacts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...msg.contacts.take(2).map((c) => Padding(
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

          // Smart Follow-up Reply Pills
          if (showReplies && msg.suggestedReplies.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: msg.suggestedReplies.map((reply) {
                return ActionChip(
                  label: Text(reply, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryDark)),
                  backgroundColor: const Color(0xFFF0FDFA),
                  side: const BorderSide(color: Color(0xFF99F6E4)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onPressed: () => _sendPrompt(reply),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 4),
          Text(
            _formatTime(msg.time),
            style: const TextStyle(fontSize: 11, color: AppTheme.textSubtle),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, right: 60),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: AppTheme.primary),
            ),
            const SizedBox(width: 12),
            Text(
              context.t('CareMind এআই উত্তর তৈরি করছে...', 'CareMind AI is thinking...'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposerBar(BuildContext context, bool isBn) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isListening)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VoiceSpectrumVisualizer(
                isListening: _isListening,
                soundLevel: _soundLevel,
                onStop: _listen,
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Animated Mic Button
              GestureDetector(
                onTap: _listen,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isListening
                          ? [AppTheme.dangerSOS, const Color(0xFFBE123C)]
                          : [const Color(0xFF0D9488), const Color(0xFF0F766E)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_isListening ? AppTheme.dangerSOS : AppTheme.primary).withValues(alpha: 0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Iconsax.microphone,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Input Box
              Expanded(
                child: TextField(
                  controller: _textCtrl,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _ask(),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppTheme.textDark),
                  decoration: InputDecoration(
                    hintText: _isListening
                        ? context.t('শুনছি... কথা বলুন', 'Listening... speak now')
                        : context.t('লিখুন বা মাইকে বলুন...', 'Type or tap mic to speak...'),
                    hintStyle: const TextStyle(fontSize: 14.5, color: AppTheme.textSubtle),
                    filled: true,
                    fillColor: const Color(0xFFF1F5F9),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Send Button
              SizedBox(
                width: 48,
                height: 48,
                child: Material(
                  color: _isLoading ? const Color(0xFFCBD5E1) : AppTheme.primaryDark,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _isLoading ? null : _ask,
                    child: const Icon(Iconsax.send_1, color: Colors.white, size: 21),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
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
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppTheme.textDark),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
