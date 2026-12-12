import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../api_client.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/app_button.dart';
import '../widgets/voice_spectrum_visualizer.dart';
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
  double _soundLevel = 0.0;
  bool _isSaving = false;
  File? _imageFile;
  String? _imageBase64;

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

  @override
  void dispose() {
    _speech.stop();
    _textCtrl.dispose();
    super.dispose();
  }

  void _initSpeech() async {
    try {
      await _speech.initialize();
    } catch (_) {}
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 75,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageFile = File(picked.path);
          _imageBase64 = base64Encode(bytes);
        });
      }
    } catch (_) {}
  }

  void _listen() async {
    final isBn = context.isBn;
    if (!_isListening) {
      bool available = await _speech.initialize(
        onError: (_) {
          if (mounted) setState(() { _isListening = false; _soundLevel = 0.0; });
        },
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() { _isListening = false; _soundLevel = 0.0; });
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
            });
          },
        );
      }
    } else {
      setState(() {
        _isListening = false;
        _soundLevel = 0.0;
      });
      _speech.stop();
    }
  }

  void _save() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty && _imageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t('অনুগ্রহ করে কিছু লিখুন বা ছবি যুক্ত করুন', 'Please write something or attach a photo')),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = {
        'raw_text': text.isNotEmpty ? text : (context.isBn ? 'সংরক্ষিত ছবি মেমোরি' : 'Saved photo memory'),
        if (_imageBase64 != null) 'image_data': _imageBase64,
      };
      final response = await ApiClient.post('/memories', payload);
      if ((response.statusCode == 200 || response.statusCode == 201) && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t('স্মৃতি সফলভাবে সংরক্ষিত হয়েছে!', 'Memory saved successfully!')),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ElderlyTimelineScreen()));
      } else {
        if (mounted) {
          setState(() => _isSaving = false);
          String errMsg = context.t('সংরক্ষণ ব্যর্থ হয়েছে। অনুগ্রহ করে আবার চেষ্টা করুন।', 'Failed to save memory. Please try again.');
          try {
            final errBody = jsonDecode(response.body);
            if (errBody['error'] != null) errMsg = errBody['error'];
          } catch (_) {}
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errMsg),
              backgroundColor: AppTheme.dangerSOS,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t('নেটওয়ার্ক সমস্যা। ইন্টারনেট কানেকশন চেক করুন।', 'Network error. Please check connection.')),
            backgroundColor: AppTheme.dangerSOS,
          ),
        );
      }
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
                        color: Colors.black.withValues(alpha: 0.03),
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
                      if (_isListening)
                        VoiceSpectrumVisualizer(
                          isListening: _isListening,
                          soundLevel: _soundLevel,
                          onStop: _listen,
                        ),
                      const SizedBox(height: 12),

                      // Attached Photo Preview
                      if (_imageFile != null) ...[
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(
                                _imageFile!,
                                height: 160,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _imageFile = null;
                                  _imageBase64 = null;
                                }),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Camera & Gallery action buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickPhoto(ImageSource.camera),
                              icon: const Icon(Iconsax.camera, size: 18, color: Color(0xFF4F46E5)),
                              label: Text(
                                context.t('ছবি তুলুন', 'Take Photo'),
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4F46E5)),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFC7D2FE)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickPhoto(ImageSource.gallery),
                              icon: const Icon(Iconsax.gallery, size: 18, color: Color(0xFF4F46E5)),
                              label: Text(
                                context.t('গ্যালারি থেকে', 'From Gallery'),
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4F46E5)),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFFC7D2FE)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        text: context.t('সংরক্ষণ করুন', 'Save Memory'),
                        icon: const Icon(Iconsax.book_saved, size: 20, color: Colors.white),
                        isLoading: _isSaving,
                        backgroundColor: const Color(0xFF4F46E5),
                        onPressed: _isSaving ? null : _save,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.t('নমুনা উদাহরণ:', 'Suggested Examples:'),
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
