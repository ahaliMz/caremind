import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../locale_state.dart';

class ElderlyAskScreen extends StatefulWidget {
  final bool speakAnswer;

  const ElderlyAskScreen({super.key, this.speakAnswer = true});

  @override
  State<ElderlyAskScreen> createState() => _ElderlyAskScreenState();
}

class _ElderlyAskScreenState extends State<ElderlyAskScreen> {
  final _textCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isListening = false;
  String _answer = '';
  bool _isSpeaking = false;
  bool _isLoading = false;

  List<String> _getSuggestedQuestions(BuildContext context) => [
    context.t('আমার চশমা কোথায়?', 'Where are my glasses?'),
    context.t('আমার চাবি কোথায় রেখেছি?', 'Where did I keep my keys?'),
    context.t('সকালের ওষুধ কখন খেতে হবে?', 'When do I take morning medicine?'),
    context.t('আমার রক্তের প্রেশার মেপেছি কখন?', 'When did I check my blood pressure?'),
  ];

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
  }

  @override
  void dispose() {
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
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: context.isBn ? 'bn_BD' : 'en_US',
          onResult: (val) {
            setState(() {
              _textCtrl.text = val.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
      _ask();
    }
  }

  void _speakCurrentAnswer() async {
    if (_answer.isNotEmpty) {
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

    setState(() {
      _isLoading = true;
      _answer = '';
    });

    if (widget.speakAnswer) {
      _flutterTts.speak(context.isBn
          ? 'একটু অপেক্ষা করুন, আমি আপনার জন্য খুঁজে দেখছি...'
          : 'Please wait, searching for you...');
    }

    try {
      final response = await ApiClient.post('/ask', {'question': q});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final receivedAnswer = data['answer'] ?? 'কোনো উত্তর পাওয়া যায়নি';
        if (mounted) {
          setState(() {
            _answer = receivedAnswer;
            _isLoading = false;
          });

          if (widget.speakAnswer && _answer.isNotEmpty) {
            _speakCurrentAnswer();
          }
        }
      } else {
        if (mounted) {
          setState(() {
            _answer = 'সার্ভারের সাথে যোগাযোগ করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _answer = context.t('সার্ভার পাওয়া যায়নি। নেটওয়ার্ক চেক করুন।', 'Server unavailable. Check connection.');
          _isLoading = false;
        });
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
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _ask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Iconsax.magicpen, size: 18, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text(
                                      context.t('খুঁজুন (Search)', 'Search AI'),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                        ),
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
                                    context.t('CareMind AI উত্তর', 'CareMind AI Answer'),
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
