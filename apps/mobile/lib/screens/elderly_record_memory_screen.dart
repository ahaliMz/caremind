import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import 'elderly_timeline_screen.dart';
import '../locale_state.dart';

class ElderlyRecordMemoryScreen extends StatefulWidget {
  const ElderlyRecordMemoryScreen({super.key});

  @override
  State<ElderlyRecordMemoryScreen> createState() => _ElderlyRecordMemoryScreenState();
}

class _ElderlyRecordMemoryScreenState extends State<ElderlyRecordMemoryScreen> {
  final _textCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isSaving = false;

  List<String> _getSuggestions(BuildContext context) => [
    context.t('আমার চশমা টেবিলের ড্রয়ারে রেখেছি', 'I kept my glasses in the table drawer'),
    context.t('দরজার চাবি আলমারির উপরে আছে', 'Door key is on top of the wardrobe'),
    context.t('প্রেসারের ওষুধ খাওয়ার পর পানি খেয়েছি', 'Drank water after taking blood pressure medicine'),
  ];

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      await _speech.initialize();
    } catch (_) {}
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (val) {
          setState(() {
            _textCtrl.text = val.recognizedWords;
          });
        });
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _save() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSaving = true);
    final response = await ApiClient.post('/memories', {'raw_text': text});
    if (response.statusCode == 200 && mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ElderlyTimelineScreen()));
    } else {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(context.t('স্মৃতি সংরক্ষণ করুন', 'Record Memory'), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: const [LanguageToggle()],
      ),
      body: SafeArea(
        child: AppShell(
          maxWidth: 520,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF2FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Iconsax.microphone, color: Color(0xFF4F46E5), size: 22),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            context.t('কী মনে রাখতে চান?', 'What do you want to remember?'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _textCtrl,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 17, color: AppTheme.textDark, height: 1.4),
                        decoration: InputDecoration(
                          hintText: context.t('মুখে বলুন বা লিখে রাখুন... যেমন: আমার চশমা টেবিলের ওপর রেখেছি।', 'Speak or type... e.g., I put my glasses on the table.'),
                          hintStyle: const TextStyle(fontSize: 14.5, color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isListening ? Iconsax.microphone : Iconsax.microphone_slash,
                              size: 30,
                              color: _isListening ? AppTheme.dangerSOS : const Color(0xFF4F46E5),
                            ),
                            onPressed: _listen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Iconsax.book_saved, size: 20, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text(
                                      context.t('সংরক্ষণ করুন (Save)', 'Save Memory'),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.t('নমুনা উদাহরণ (ট্যাপ করে লিখুন):', 'Examples (Tap to insert):'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 10),
                ..._getSuggestions(context).map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: InkWell(
                        onTap: () => setState(() => _textCtrl.text = s),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Iconsax.lamp_on, size: 18, color: Color(0xFFD97706)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s,
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
