import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity_summary.freezed.dart';

/// On how many of the last days an elderly person used each activity.
@freezed
abstract class ActivitySummary with _$ActivitySummary {
  const factory ActivitySummary({
    @Default(0) int calmDays,
    @Default(0) int storyDays,
    @Default(0) int brainDays,

    /// Brain exercise answers right at the first try, out of [brainTotal].
    @Default(0) int brainCorrect,
    @Default(0) int brainTotal,
  }) = _ActivitySummary;
}

/// Throws a `Failure` on error.
abstract interface class ActivitiesRepository {
  /// [elderlyId] null: the first elderly member of the caregiver's care space.
  Future<ActivitySummary> summary({
    int? elderlyId,
    required int days,
    required int tzOffsetMinutes,
  });
}
