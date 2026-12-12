import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../domain/mood.dart';

/// Icon, emoji, colour and words for a mood. Colour is never the only cue: the
/// face icon and the word always come with it.
extension MoodLook on Mood {
  IconData get icon => switch (this) {
    Mood.good => Icons.sentiment_satisfied_alt_rounded,
    Mood.okay => Icons.sentiment_neutral_rounded,
    Mood.low => Icons.sentiment_dissatisfied_rounded,
  };

  String get emoji => switch (this) {
    Mood.good => '😊',
    Mood.okay => '😐',
    Mood.low => '😔',
  };

  String label(AppLocalizations l10n) => switch (this) {
    Mood.good => l10n.moodGood,
    Mood.okay => l10n.moodOkay,
    Mood.low => l10n.moodLow,
  };

  Color color(BuildContext context) {
    final colors = AppStatusColors.of(context);
    return switch (this) {
      Mood.good => colors.good,
      Mood.okay => colors.middling,
      Mood.low => colors.bad,
    };
  }
}

/// A round face for one day's mood; an outlined dash for a day without a check-in.
class MoodFace extends StatelessWidget {
  const MoodFace({super.key, required this.mood, required this.size});

  final Mood? mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final known = mood;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: known?.color(context),
          border: known == null
              ? Border.all(color: scheme.outlineVariant, width: 2)
              : null,
        ),
        child: Icon(
          known?.icon ?? Icons.remove_rounded,
          size: size * 0.7,
          color: known == null ? scheme.outline : scheme.onPrimary,
        ),
      ),
    );
  }
}
