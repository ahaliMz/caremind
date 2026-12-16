import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_snapshot.freezed.dart';

/// A health reminder line on the dashboard.
typedef ReminderLine = ({String title, String time});

/// Today at a glance for one elderly person.
@freezed
abstract class DashboardSnapshot with _$DashboardSnapshot {
  const factory DashboardSnapshot({
    @Default(0) int dosesTaken,
    @Default(0) int dosesPending,
    @Default(0) int totalMemories,
    @Default(<String>[]) List<String> latestMemories,
    String? dailySummary,

    /// The same summary in English (null from an older server).
    String? dailySummaryEn,
    @Default(<ReminderLine>[]) List<ReminderLine> reminders,

    /// The AI engine is down and the server answers in fallback mode.
    @Default(false) bool aiOffline,
  }) = _DashboardSnapshot;
}

/// Reads the dashboard. Throws a `Failure` on error.
abstract interface class DashboardRepository {
  Future<DashboardSnapshot> snapshot({int? elderlyId});
}
