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
import 'elderly_reminders_screen.dart';
import 'caregiver_add_reminder_screen.dart';
import 'caregiver_alerts_screen.dart';
import 'caregiver_memory_bank_screen.dart';
import 'caregiver_medicine_manager_screen.dart';
import 'caregiver_adherence_report_screen.dart';
import 'my_profile_screen.dart';

class _AiChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final String? actionTaken;
  final String? matchedImageBase64;
  final List contacts;
  final Map<String, dynamic>? createdMedicine;
  final Map<String, dynamic>? createdReminder;
  final List<String> suggestedReplies;

  _AiChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    this.actionTaken,
    this.matchedImageBase64,
    this.contacts = const [],
    this.createdMedicine,
    this.createdReminder,
    this.suggestedReplies = const [],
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
    } else {
      _loadChatHistory();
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
        setState(() => _serverReady = res.statusCode == 200);
      }
    } catch (_) {}
  }

  Future<void> _loadChatHistory() async {
    try {
      final res = await ApiClient.get('/ask/history?limit=20');
      if (res.statusCode == 200 && mounted) {
        final decoded = jsonDecode(res.body);
        if (decoded is List && decoded.isNotEmpty) {
          final loaded = <_AiChatMessage>[];
          for (final item in decoded) {
            final q = (item['question_text'] ?? '').toString().trim();
            final a = (item['answer_text'] ?? '').toString().trim();
            final id = item['id'] ?? loaded.length;
            if (q.isNotEmpty) {
              loaded.add(_AiChatMessage(id: 'hu_$id', isUser: true, text: q));
            }
            if (a.isNotEmpty) {
              loaded.add(_AiChatMessage(id: 'ha_$id', isUser: false, text: a));
            }
          }
          if (loaded.isNotEmpty && mounted) {
            setState(() => _messages.addAll(loaded));
            _scrollToBottom();
          }
        }
      }
    } catch (_) {}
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
      await _flutterTts.setSpeechRate(0.46);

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
          duration: const Duration(milliseconds: 260),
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
          listenOptions: stt.SpeechListenOptions(localeId: isBn ? 'bn_BD' : 'en_US'),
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
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.46);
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
    } else if (navTarget == 'reminders') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => widget.isCaregiverMode
              ? CaregiverAddReminderScreen(initialElderlyId: widget.elderlyId)
              : const ElderlyRemindersScreen(),
        ),
      );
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
          actionTaken: actionTaken,
          matchedImageBase64: (matchedImg != null && matchedImg.isNotEmpty) ? matchedImg : null,
          contacts: contacts,
          createdMedicine: createdMed,
          createdReminder: createdRem,
          suggestedReplies: suggested,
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

    final offlineResult = await OfflineAiAssistant.handleQuery(q, isBn: isBn);
    final offlineMsg = _AiChatMessage(
      id: 'a_${DateTime.now().microsecondsSinceEpoch}',
      isUser: false,
      text: offlineResult['answer']?.toString() ?? '',
      actionTaken: offlineResult['action_taken']?.toString(),
      contacts: (offlineResult['contacts'] is List) ? List.from(offlineResult['contacts']) : [],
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleSpacing: 4,
        title: Row(
          children: [
            Text(
              context.t('CareMind এআই', 'CareMind AI'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textDark),
            ),
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _serverReady ? AppTheme.success : AppTheme.amber,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.t('ভয়েস উত্তর', 'Voice Readout'),
            icon: Icon(
              _autoSpeak ? Iconsax.volume_high : Iconsax.volume_slash,
              color: _autoSpeak ? AppTheme.primary : AppTheme.textMuted,
              size: 21,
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
              icon: const Icon(Iconsax.edit, color: AppTheme.textMuted, size: 20),
              onPressed: () async {
                await _flutterTts.stop();
                setState(() {
                  _messages.clear();
                  _speakingMsgId = null;
                });
                ApiClient.delete('/ask/history').then((_) {}, onError: (_) {});
              },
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
                    ? _buildMinimalWelcome(context)
                    : _buildChatThread(context),
              ),
              _buildComposerBar(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMinimalWelcome(BuildContext context) {
    final prompts = widget.isCaregiverMode
        ? [
            context.t('সকাল ৯টায় নাপা ৫০০mg সেট কর', 'Set Napa 500mg at 9 AM'),
            context.t('আজকের ওষুধের অবস্থা কী?', "What's today's medicine status?"),
            context.t('বিকাল ৫টায় হাঁটার রিমাইন্ডার দাও', 'Remind to walk at 5 PM'),
            context.t('কেমন আছো?', 'How are you?'),
          ]
        : [
            context.t('আমার ওষুধটা তুমি সেট করো', 'Set my medicine'),
            context.t('স্মৃতি অ্যাড করতে চাই', 'Save a memory'),
            context.t('আমার চশমা কোথায়?', 'Where are my glasses?'),
            context.t('কেমন আছো?', 'How are you?'),
          ];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Iconsax.magicpen5, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 18),
            Text(
              context.t('কীভাবে সাহায্য করতে পারি?', 'How can I help you?'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 24),
            ...prompts.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _sendPrompt(p),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              p,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textDark,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSubtle),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildChatThread(BuildContext context) {
    final totalCount = _messages.length + (_isLoading ? 1 : 0);
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
      padding: const EdgeInsets.only(bottom: 16, left: 56),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppTheme.primaryDark,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(
            msg.text,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildAiBubble(BuildContext context, _AiChatMessage msg, {bool showReplies = false}) {
    final isSpeakingThis = _speakingMsgId == msg.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 20),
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
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SelectableText(
                        msg.text,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textDark,
                          height: 1.55,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _toggleSpeak(msg),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          isSpeakingThis ? Icons.stop_rounded : Iconsax.volume_high,
                          color: isSpeakingThis ? AppTheme.primaryDark : AppTheme.textMuted,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),

                if (msg.createdMedicine != null) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => _openNavigationTarget('medicines'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Iconsax.health, color: Color(0xFF047857), size: 19),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${msg.createdMedicine!['name'] ?? ''} (${msg.createdMedicine!['dosage'] ?? ''})',
                              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF065F46), fontSize: 14),
                            ),
                          ),
                          Text(
                            context.t('দেখুন', 'View'),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF047857), fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                if (msg.actionTaken == 'memory_saved') ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _openNavigationTarget('timeline'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Iconsax.gallery, size: 16, color: AppTheme.primaryDark),
                    label: Text(
                      context.t('টাইমলাইন দেখুন', 'View Timeline'),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryDark, fontSize: 13),
                    ),
                  ),
                ],

                if (msg.matchedImageBase64 != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showFullImage(msg.matchedImageBase64!),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: MemoryImageView(
                        base64Data: msg.matchedImageBase64!,
                        height: 160,
                        width: double.infinity,
                      ),
                    ),
                  ),
                ],

                if (msg.contacts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...msg.contacts.take(2).map((c) => Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => OfflineAiAssistant.dialPhone(c['phone']?.toString()),
                            icon: const Icon(Iconsax.call, size: 17),
                            label: Text(
                              '${context.t('কল করুন:', 'Call')} ${c['name']} (${c['phone']})',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryDark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      )),
                ],
              ],
            ),
          ),

          if (showReplies && msg.suggestedReplies.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: msg.suggestedReplies.map((reply) {
                return ActionChip(
                  label: Text(reply, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primaryDark)),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF99F6E4)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onPressed: () => _sendPrompt(reply),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingBubble(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 80),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primary),
            ),
            const SizedBox(width: 10),
            Text(
              context.t('ভাবছে...', 'Thinking...'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposerBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: _listen,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _isListening ? AppTheme.dangerSOS : AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isListening ? Icons.stop_rounded : Iconsax.microphone,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: _textCtrl,
                    minLines: 1,
                    maxLines: 3,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _ask(),
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, color: AppTheme.textDark),
                    decoration: InputDecoration(
                      hintText: _isListening
                          ? context.t('শুনছি... কথা বলুন', 'Listening...')
                          : context.t('কিছু জিজ্ঞেস করুন বা বলুন...', 'Ask or speak anything...'),
                      hintStyle: const TextStyle(fontSize: 14.5, color: AppTheme.textSubtle),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    ),
                  ),
                ),
                SizedBox(
                  width: 42,
                  height: 42,
                  child: IconButton(
                    onPressed: _isLoading ? null : _ask,
                    style: IconButton.styleFrom(
                      backgroundColor: _isLoading ? const Color(0xFFCBD5E1) : AppTheme.primaryDark,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Iconsax.send_1, size: 19),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
