import 'package:flutter/widgets.dart';

/// Text-scale limits (CLAUDE.md 9A-C). The maximum comes from the Decision Record.
abstract final class AppTextScale {
  static const double min = 0.85;
  static const double max = 1.5;

  /// Tighter limit for fixed-size controls (navigation labels, toggles).
  static const double fixedUiMax = 1.3;
}

/// The single global clamp, used once in `MaterialApp.builder`. A runtime safety
/// net only: layouts must still survive 2.0 without it.
class GlobalTextScaleClamp extends StatelessWidget {
  const GlobalTextScaleClamp({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        textScaler: mq.textScaler.clamp(
          minScaleFactor: AppTextScale.min,
          maxScaleFactor: AppTextScale.max,
        ),
      ),
      child: child,
    );
  }
}

/// The one local clamp for fixed-size UI such as navigation labels and small
/// toggles (CLAUDE.md 9A-C). Text still grows, only up to [AppTextScale.fixedUiMax].
class ClampedTextScale extends StatelessWidget {
  const ClampedTextScale({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        textScaler: mq.textScaler.clamp(
          minScaleFactor: AppTextScale.min,
          maxScaleFactor: AppTextScale.fixedUiMax,
        ),
      ),
      child: child,
    );
  }
}
