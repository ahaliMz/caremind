import '../../../../core/l10n/l10n.dart';
import '../../domain/alert.dart';

/// The alert's heading, by kind.
String alertTitle(AppLocalizations l10n, CareAlert alert) {
  final name = alert.patientName.isEmpty
      ? l10n.alertsUnknownPerson
      : alert.patientName;
  return switch (alert.kind) {
    AlertKind.sos => l10n.alertsSosTitle(name),
    AlertKind.confusion => l10n.alertsConfusionTitle(
      alert.topic.isEmpty ? l10n.alertsUnknownTopic : alert.topic,
    ),
    AlertKind.missedDose => l10n.alertsMissedTitle(
      alert.topic.isEmpty ? l10n.alertsUnknownMedicine : alert.topic,
    ),
  };
}

/// What the alert means, or null for an SOS (its title says it all).
String? alertDetail(AppLocalizations l10n, CareAlert alert) {
  final name = alert.patientName.isEmpty
      ? l10n.alertsUnknownPerson
      : alert.patientName;
  return switch (alert.kind) {
    AlertKind.sos => null,
    AlertKind.confusion => l10n.alertsConfusionDetail(
      alert.questionCount ?? _defaultQuestionCount,
    ),
    AlertKind.missedDose => l10n.alertsMissedDetail(
      name,
      alert.topic.isEmpty ? l10n.alertsUnknownMedicine : alert.topic,
      alert.dosage.isEmpty ? l10n.alertsOneDose : alert.dosage,
    ),
  };
}

/// The server raises a confusion alert from three repeats on.
const _defaultQuestionCount = 3;
