import 'dart:math';
import 'package:flutter/material.dart';
import '../locale_state.dart';

/// VoiceSpectrumVisualizer creates an organic, pulsating audio waveform
/// inspired by ChatGPT and Gemini Voice, reacting to speech sound levels
/// with smooth harmonic bar oscillations.
class VoiceSpectrumVisualizer extends StatefulWidget {
  final bool isListening;
  final double soundLevel;
  final VoidCallback? onStop;

  const VoiceSpectrumVisualizer({
    super.key,
    required this.isListening,
    this.soundLevel = 0.0,
    this.onStop,
  });

  @override
  State<VoiceSpectrumVisualizer> createState() => _VoiceSpectrumVisualizerState();
}

class _VoiceSpectrumVisualizerState extends State<VoiceSpectrumVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isListening) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, _) {
        // Normalize sound level from speech_to_text (which can be -2 to 10 or 0 to 100)
        double normSound = (widget.soundLevel + 2.0) / 12.0;
        normSound = normSound.clamp(0.0, 1.0);

        final t = _animCtrl.value * 2 * pi;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF0F172A),
                Color(0xFF1E1B4B),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6366F1).withValues(alpha: 0.35 + 0.15 * sin(t)),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: const Color(0xFF818CF8).withValues(alpha: 0.4),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withValues(alpha: 0.8),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.t('ভয়েস শুনছি... কথা বলুন', 'Listening... Speak now'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  if (widget.onStop != null) ...[
                    const Spacer(),
                    InkWell(
                      onTap: widget.onStop,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          context.t('সম্পন্ন', 'Done'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // Animated Soundwave Spectrum (Gemini/ChatGPT Style)
              SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(9, (i) {
                    // Harmonic wave calculations with phase shift for each bar
                    final phase = (i * pi / 4.0);
                    final sinVal = (sin(t * 1.8 + phase).abs());
                    final cosVal = (cos(t * 1.2 + phase * 0.5).abs());
                    
                    // Height calculation combining harmonic waves and dynamic microphone sound level
                    final baseHeight = 8.0;
                    final waveFactor = (sinVal * 0.6 + cosVal * 0.4);
                    final dynamicHeight = baseHeight + (waveFactor * 26.0) + (normSound * 20.0);

                    // Gradient color progression across bars
                    final colors = [
                      const Color(0xFF2DD4BF), // Teal
                      const Color(0xFF38BDF8), // Cyan
                      const Color(0xFF60A5FA), // Light Blue
                      const Color(0xFF818CF8), // Indigo
                      const Color(0xFFA78BFA), // Purple
                      const Color(0xFF818CF8), // Indigo
                      const Color(0xFF60A5FA), // Light Blue
                      const Color(0xFF38BDF8), // Cyan
                      const Color(0xFF2DD4BF), // Teal
                    ];

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 60),
                      width: 5,
                      height: dynamicHeight.clamp(6.0, 48.0),
                      margin: const EdgeInsets.symmetric(horizontal: 3.5),
                      decoration: BoxDecoration(
                        color: colors[i],
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: colors[i].withValues(alpha: 0.7),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 4),
            ],
          ),
        );
      },
    );
  }
}
