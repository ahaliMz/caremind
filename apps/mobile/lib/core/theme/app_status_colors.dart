import 'package:flutter/material.dart';

/// Colours for good / middling / bad states (mood, adherence). Checked with the
/// dataviz validator against the white surface: lightness band, chroma, colour-
/// blind separation and 3:1 contrast all pass. They are never the only cue: every
/// use pairs them with an icon and a text label.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.good,
    required this.middling,
    required this.bad,
  });

  final Color good;
  final Color middling;
  final Color bad;

  static const fallback = AppStatusColors(
    good: Color(0xFF0D9488),
    middling: Color(0xFFD97706),
    bad: Color(0xFFE11D48),
  );

  static AppStatusColors of(BuildContext context) =>
      Theme.of(context).extension<AppStatusColors>() ?? fallback;

  @override
  AppStatusColors copyWith({Color? good, Color? middling, Color? bad}) =>
      AppStatusColors(
        good: good ?? this.good,
        middling: middling ?? this.middling,
        bad: bad ?? this.bad,
      );

  @override
  AppStatusColors lerp(AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      good: Color.lerp(good, other.good, t) ?? good,
      middling: Color.lerp(middling, other.middling, t) ?? middling,
      bad: Color.lerp(bad, other.bad, t) ?? bad,
    );
  }
}
