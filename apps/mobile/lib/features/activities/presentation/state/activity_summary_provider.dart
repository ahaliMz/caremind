import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/clock.dart';
import '../../data/activities_repository_impl.dart';
import '../../domain/activity_summary.dart';

/// Which person and how many days.
typedef ActivityQuery = ({int? elderlyId, int days});

final activitySummaryProvider = FutureProvider.autoDispose
    .family<ActivitySummary, ActivityQuery>(
      (ref, query) => ref
          .watch(activitiesRepositoryProvider)
          .summary(
            elderlyId: query.elderlyId,
            days: query.days,
            tzOffsetMinutes: ref.read(tzOffsetProvider)(),
          ),
    );
