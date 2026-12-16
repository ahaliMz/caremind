import 'package:caremind/core/error/failure.dart';
import 'package:caremind/features/activities/domain/activity_summary.dart';

class FakeActivitiesRepository implements ActivitiesRepository {
  FakeActivitiesRepository([
    this.value = const ActivitySummary(
      calmDays: 2,
      brainDays: 3,
      brainCorrect: 12,
      brainTotal: 15,
    ),
  ]);

  ActivitySummary value;
  Failure? failure;
  final calls = <({int? elderlyId, int days})>[];

  @override
  Future<ActivitySummary> summary({
    int? elderlyId,
    required int days,
    required int tzOffsetMinutes,
  }) async {
    calls.add((elderlyId: elderlyId, days: days));
    if (failure != null) throw failure!;
    return value;
  }
}
