import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/brain_exercise.dart';

extension BrainPictureText on BrainPicture {
  String label(AppLocalizations l10n) => switch (this) {
    BrainPicture.apple => l10n.brainApple,
    BrainPicture.banana => l10n.brainBanana,
    BrainPicture.mango => l10n.brainMango,
    BrainPicture.grapes => l10n.brainGrapes,
    BrainPicture.cow => l10n.brainCow,
    BrainPicture.cat => l10n.brainCat,
    BrainPicture.hen => l10n.brainHen,
    BrainPicture.fish => l10n.brainFish,
    BrainPicture.bus => l10n.brainBus,
    BrainPicture.bicycle => l10n.brainBicycle,
    BrainPicture.train => l10n.brainTrain,
    BrainPicture.boat => l10n.brainBoat,
  };
}

/// A weekday's name (1 = Monday, as in [DateTime.weekday]).
String weekdayName(AppLocalizations l10n, int weekday) =>
    // 5 January 2026 is a Monday.
    DateFormat.EEEE(l10n.localeName).format(DateTime(2026, 1, 4 + weekday));

extension BrainQuestionText on BrainQuestion {
  String ask(AppLocalizations l10n) => switch (this) {
    OddOneOutQuestion() => l10n.brainAskOdd,
    RememberQuestion() => l10n.brainAskRemember,
    SumQuestion(:final a, :final b) => l10n.brainAskSum(a, b),
    NextDayQuestion(:final day) => l10n.brainAskNextDay(weekdayName(l10n, day)),
  };

  String choiceLabel(AppLocalizations l10n, Object choice) =>
      switch ((this, choice)) {
        (_, final BrainPicture picture) => picture.label(l10n),
        (NextDayQuestion(), final int day) => weekdayName(l10n, day),
        (_, final int number) => NumberFormat.decimalPattern(
          l10n.localeName,
        ).format(number),
        _ => '',
      };
}
