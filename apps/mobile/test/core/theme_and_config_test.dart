import 'package:caremind/core/config/app_config.dart';
import 'package:caremind/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the theme keeps the healthcare primary and alert colours', () {
    expect(AppTheme.primary, const Color(0xFF0D9488));
    expect(AppTheme.dangerSOS, const Color(0xFFE11D48));
    expect(AppTheme.success, const Color(0xFF10B981));
    expect(AppTheme.bg, const Color(0xFFF8FAFC));
    expect(AppTheme.cardBg, Colors.white);
    expect(AppTheme.textDark, const Color(0xFF0F172A));
    expect(AppTheme.amber, const Color(0xFFF59E0B));
  });

  test('the API base URL is an http(s) URL ending in /api', () {
    final apiBase = AppConfig.apiBase;
    expect(
      apiBase.startsWith('http://') || apiBase.startsWith('https://'),
      isTrue,
    );
    expect(apiBase.endsWith('/api'), isTrue);
  });
}
