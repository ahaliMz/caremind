import 'package:flutter/widgets.dart';

/// Text-scale limits (CLAUDE.md 9A-C). The maximum comes from the Decision Record.
abstract final class AppTextScale {
  static const double min = 0.85;
  static const double max = 1.5;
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
