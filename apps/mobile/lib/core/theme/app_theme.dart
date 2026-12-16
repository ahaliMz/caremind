import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../animations/slide_fade_page_transitions_builder.dart';
import 'app_status_colors.dart';

class AppTheme {
  // Primary Palette - Modern Healthcare Teal & Slate
  static const Color primary = Color(0xFF0D9488); // Modern Vibrant Teal
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFFCCFBF1);
  static const Color accent = Color(0xFF3B82F6); // Soft Royal Blue
  static const Color amber = Color(0xFFF59E0B); // Warm Amber for reminders
  static const Color dangerSOS = Color(0xFFE11D48); // Rose Red
  static const Color success = Color(0xFF10B981); // Emerald Green

  // Backgrounds & Surfaces
  static const Color bg = Color(0xFFF8FAFC); // Clean Slate 50
  static const Color surface = Colors.white;
  static const Color cardBg = Colors.white;
  static const Color border = Color(0xFFE2E8F0); // Slate 200

  // Text Colors
  static const Color textDark = Color(0xFF0F172A); // Slate 900
  static const Color textMuted = Color(0xFF64748B); // Slate 500
  static const Color textSubtle = Color(0xFF94A3B8); // Slate 400

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.hindSiliguriTextTheme();

    return ThemeData(
      useMaterial3: true,
      // One page transition for every pushed screen (CLAUDE.md 9D-B.1).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SlideFadePageTransitionsBuilder(),
          TargetPlatform.iOS: SlideFadePageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: bg,
      extensions: const [AppStatusColors.fallback],
      primaryColor: primary,
      colorScheme: ColorScheme.light(
        primary: primary,
        primaryContainer: primaryLight,
        onPrimaryContainer: primaryDark,
        secondary: primaryDark,
        // Without this Material uses black, hard to read on the dark green.
        onSecondary: Colors.white,
        secondaryContainer: primaryLight,
        onSecondaryContainer: primaryDark,
        tertiary: primary,
        tertiaryContainer: primaryLight,
        onTertiaryContainer: primaryDark,
        error: dangerSOS,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: textDark,
        // Without these, Material 3 borders and secondary text fall back to onSurface
        // (near black).
        onSurfaceVariant: textMuted,
        outline: textSubtle,
        outlineVariant: border,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        dialBackgroundColor: const Color(0xFFF1F5F9),
        dialHandColor: primary,
        dialTextColor: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.white : textDark,
        ),
        hourMinuteColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primary
              : const Color(0xFFF1F5F9),
        ),
        hourMinuteTextColor: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.white : textDark,
        ),
        dayPeriodColor: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? primary : Colors.white,
        ),
        dayPeriodTextColor: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.white : textDark,
        ),
        dayPeriodBorderSide: const BorderSide(color: border, width: 1.2),
        entryModeIconColor: primaryDark,
        helpTextStyle: GoogleFonts.hindSiliguri(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textMuted,
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: primaryDark,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: textMuted,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.hindSiliguri(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: textDark,
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.hindSiliguri(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        headlineMedium: GoogleFonts.hindSiliguri(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        titleLarge: GoogleFonts.hindSiliguri(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        bodyLarge: GoogleFonts.hindSiliguri(
          fontSize: 17,
          color: textDark,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.hindSiliguri(
          fontSize: 15,
          color: textMuted,
          height: 1.4,
        ),
        // Buttons take their text colour from foregroundColor; plain labels
        // (tiles, chips) need dark text, so labelLarge is not white.
        labelLarge: GoogleFonts.hindSiliguri(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 1,
        titleTextStyle: GoogleFonts.hindSiliguri(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        labelStyle: GoogleFonts.hindSiliguri(color: textMuted, fontSize: 15),
        hintStyle: GoogleFonts.hindSiliguri(color: textSubtle, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: dangerSOS, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: primary.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.hindSiliguri(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: dangerSOS,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
