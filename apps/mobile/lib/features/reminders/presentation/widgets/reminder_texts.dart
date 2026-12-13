import '../../../../core/l10n/l10n.dart';
import '../../domain/reminder.dart';

String repeatLabel(AppLocalizations l10n, RepeatType repeat) =>
    switch (repeat) {
      RepeatType.daily => l10n.repeatDaily,
      RepeatType.weekly => l10n.repeatWeekly,
      RepeatType.once => l10n.repeatOnce,
    };

/// Ready-made titles a caregiver can tap.
List<String> reminderSuggestions(AppLocalizations l10n) => [
  l10n.reminderSuggestBloodPressure,
  l10n.reminderSuggestSugar,
  l10n.reminderSuggestWalk,
  l10n.reminderSuggestWater,
  l10n.reminderSuggestCheckup,
];
