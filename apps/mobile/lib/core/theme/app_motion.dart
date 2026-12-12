import 'package:flutter/animation.dart';
import 'package:flutter/material.dart' show Easing;

/// Motion tokens (CLAUDE.md 9D). Widgets read durations, curves, offsets and
/// scales from here; screens never use literal durations or curves.
abstract final class AppMotion {
  static const Curve curve = Easing.emphasizedDecelerate;

  static const Duration pageTransition = Duration(milliseconds: 380);

  /// Back is shorter and eased the other way (starts fast, settles), so it
  /// never feels like it hesitates first.
  static const Duration pageTransitionReverse = Duration(milliseconds: 250);

  static const Duration fadeThroughOutgoingFade = Duration(milliseconds: 90);
  static const Duration fadeThroughIncomingDelay = Duration(milliseconds: 70);
  static const Duration fadeThroughIncomingFade = Duration(milliseconds: 260);
  static const Duration fadeThroughIncomingScale = Duration(milliseconds: 320);
  static const double fadeThroughStartScale = 0.96;

  static const Duration drawer = Duration(milliseconds: 246);

  static const Duration reveal = Duration(milliseconds: 520);
  static const Duration revealStagger = Duration(milliseconds: 55);
  static const int revealMaxSteps = 8;
  static const double revealOffsetY = 32;
  static const double revealStartScale = 0.97;

  static const double pressedScale = 0.96;
  static const Duration pressedMinHold = Duration(milliseconds: 110);
  static const Duration pressedRelease = Duration(milliseconds: 160);

  static const Duration countUp = Duration(milliseconds: 900);

  /// One cycle of the "assistant is typing" dots.
  static const Duration typingCycle = Duration(milliseconds: 1200);

  /// The breathing circle: smooth in and out, paced by the exercise itself
  /// (seconds per breath come from the exercise, not from these tokens).
  static const Curve breathingCurve = Curves.easeInOut;

  /// Scrolling the chat to its newest message.
  static const Duration scrollToEnd = Duration(milliseconds: 260);
}
