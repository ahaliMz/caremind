import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:iconsax/iconsax.dart';
import '../locale_state.dart';
import 'notification_service.dart';

class EmergencyAlarmService {
  static final EmergencyAlarmService _instance = EmergencyAlarmService._internal();
  factory EmergencyAlarmService() => _instance;
  EmergencyAlarmService._internal();

  static const MethodChannel _lockScreenChannel = MethodChannel('app.caremind.caremind/lockscreen');

  Future<void> _setLockScreenMode(bool enabled) async {
    try {
      await _lockScreenChannel.invokeMethod('setShowWhenLocked', {'enabled': enabled});
    } catch (_) {}
  }

  final FlutterTts _tts = FlutterTts();
  Timer? _alarmLoopTimer;
  Timer? _vibrationTimer;
  bool _isAlarmPlaying = false;
  int? _activeAlertId;
  bool _isShowingDialog = false;

  bool get isAlarmPlaying => _isAlarmPlaying;
  int? get activeAlertId => _activeAlertId;

  Future<void> init() async {
    try {
      await _tts.setPitch(1.2);
      await _tts.setSpeechRate(0.85);
      await _tts.setVolume(1.0);
    } catch (_) {}
  }

  /// Trigger full emergency siren, voice alarm, vibration, and alert modal
  Future<void> triggerAlarm({
    required BuildContext context,
    required Map<String, dynamic> alert,
    required Future<void> Function(int alertId) onAcknowledge,
  }) async {
    final alertId = alert['id'] is int ? alert['id'] as int : int.tryParse(alert['id'].toString()) ?? 0;
    if (_isAlarmPlaying && _activeAlertId == alertId) return;

    _isAlarmPlaying = true;
    _activeAlertId = alertId;
    _setLockScreenMode(true);

    final isBn = context.isBn;
    final patientName = '${alert['first_name'] ?? ''} ${alert['last_name'] ?? ''}'.trim();
    final displayName = patientName.isNotEmpty ? patientName : (isBn ? 'প্রবীণ সদস্য' : 'Patient');

    final speechText = isBn
        ? 'জরুরি সতর্কবার্তা! $displayName সাহায্য চেয়েছেন! দ্রুত ব্যবস্থা নিন!'
        : 'Emergency warning! $displayName needs immediate assistance!';

    // 1. Show Insistent Full-Screen Alarm Notification (plays sos_alarm.wav on Alarm stream even if TTS/Media is muted)
    try {
      NotificationService().showEmergencyAlarmNotification(
        id: 9991,
        title: isBn ? '🚨 জরুরি SOS সতর্কতা!' : '🚨 Emergency SOS Alert!',
        body: speechText,
        data: {'type': 'EMERGENCY_SOS_ALARM', 'alert_id': alertId, 'patient_name': displayName},
      );
    } catch (_) {}

    // 2. Continuous Voice Alarm Loop
    _alarmLoopTimer?.cancel();
    _playVoiceAlarm(speechText, isBn);
    _alarmLoopTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_isAlarmPlaying) {
        _playVoiceAlarm(speechText, isBn);
      }
    });

    // 3. Continuous Haptic Vibration Loop
    _vibrationTimer?.cancel();
    _vibrationTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (_isAlarmPlaying) {
        HapticFeedback.heavyImpact();
      }
    });

    // 4. Show Full-Screen Emergency Modal if not already visible
    if (!_isShowingDialog) {
      _isShowingDialog = true;
      _showEmergencyModal(context, alert, displayName, isBn, onAcknowledge);
    }
  }

  void _playVoiceAlarm(String text, bool isBn) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(isBn ? "bn-BD" : "en-US");
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.2);
      await _tts.speak(text);
    } catch (_) {}
  }

  void stopAlarm() {
    _isAlarmPlaying = false;
    _activeAlertId = null;
    _setLockScreenMode(false);
    _alarmLoopTimer?.cancel();
    _alarmLoopTimer = null;
    _vibrationTimer?.cancel();
    _vibrationTimer = null;
    try {
      _tts.stop();
    } catch (_) {}
    try {
      NotificationService().cancelNotification(9991);
    } catch (_) {}
  }

  void _showEmergencyModal(
    BuildContext context,
    Map<String, dynamic> alert,
    String displayName,
    bool isBn,
    Future<void> Function(int alertId) onAcknowledge,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black87,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (ctx, anim1, anim2) {
        return _EmergencyAlarmModal(
          alert: alert,
          displayName: displayName,
          isBn: isBn,
          onAcknowledge: () async {
            stopAlarm();
            _isShowingDialog = false;
            Navigator.of(ctx, rootNavigator: true).pop();
            final alertId = alert['id'] is int ? alert['id'] as int : int.tryParse(alert['id'].toString()) ?? 0;
            await onAcknowledge(alertId);
          },
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
          child: child,
        );
      },
    ).then((_) {
      _isShowingDialog = false;
      stopAlarm();
    });
  }
}

class _EmergencyAlarmModal extends StatefulWidget {
  final Map<String, dynamic> alert;
  final String displayName;
  final bool isBn;
  final Future<void> Function() onAcknowledge;

  const _EmergencyAlarmModal({
    required this.alert,
    required this.displayName,
    required this.isBn,
    required this.onAcknowledge,
  });

  @override
  State<_EmergencyAlarmModal> createState() => _EmergencyAlarmModalState();
}

class _EmergencyAlarmModalState extends State<_EmergencyAlarmModal> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.isBn;

    return PopScope(
      canPop: false, // Prevent dismissing by back button without acknowledging
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.5),
                    blurRadius: 35,
                    spreadRadius: 8,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(color: const Color(0xFFEF4444), width: 3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Pulsing Siren Icon
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEE2E2),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFFEF4444),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Iconsax.warning_2,
                        size: 44,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Flashing Emergency Title
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emergency, color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          isBn ? 'জরুরি SOS অ্যালার্ম' : 'EMERGENCY SOS ALARM',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    widget.displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    isBn
                        ? 'সাহায্য চেয়ে জরুরি বোতাম চেপেছেন! অবিলম্বে রোগীর সাথে যোগাযোগ করুন অথবা সাহায্য নিশ্চিত করুন।'
                        : 'Has triggered an emergency SOS! Please attend immediately or call the patient.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF475569),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Big Acknowledge & Stop Alarm Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: const Color(0xFFDC2626).withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _submitting
                          ? null
                          : () async {
                              setState(() => _submitting = true);
                              await widget.onAcknowledge();
                            },
                      icon: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline_rounded, size: 24),
                      label: Text(
                        _submitting
                            ? (isBn ? 'অ্যালার্ম বন্ধ হচ্ছে...' : 'Stopping alarm...')
                            : (isBn ? 'অ্যালার্ম বন্ধ করুন ও সাহায্য নিশ্চিত করুন' : 'Stop Alarm & Acknowledge'),
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
