import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/activity_summary.dart';

part 'activity_dtos.freezed.dart';
part 'activity_dtos.g.dart';

/// One activity of `GET /activities`.
@freezed
abstract class ActivityCountDto with _$ActivityCountDto {
  const factory ActivityCountDto({
    @Default(0) int days,
    @Default(0) int correct,
    @Default(0) int total,
  }) = _ActivityCountDto;

  factory ActivityCountDto.fromJson(Map<String, dynamic> json) =>
      _$ActivityCountDtoFromJson(json);
}

/// `GET /activities`
@freezed
abstract class ActivitySummaryDto with _$ActivitySummaryDto {
  const factory ActivitySummaryDto({
    @Default(ActivityCountDto()) ActivityCountDto calm,
    @Default(ActivityCountDto()) ActivityCountDto stories,
    @Default(ActivityCountDto()) ActivityCountDto brain,
  }) = _ActivitySummaryDto;

  factory ActivitySummaryDto.fromJson(Map<String, dynamic> json) =>
      _$ActivitySummaryDtoFromJson(json);

  const ActivitySummaryDto._();

  ActivitySummary toDomain() => ActivitySummary(
    calmDays: calm.days,
    storyDays: stories.days,
    brainDays: brain.days,
    brainCorrect: brain.correct,
    brainTotal: brain.total,
  );
}
