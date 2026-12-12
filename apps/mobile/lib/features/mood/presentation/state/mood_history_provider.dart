import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/clock.dart';
import '../../data/mood_repository_impl.dart';
import '../../domain/mood.dart';

/// Which person and how many days.
typedef MoodQuery = ({int? elderlyId, int days});

/// A caregiver's view of one person's mood. One provider per query, so switching
/// between 7 and 30 days never mixes answers.
final moodHistoryProvider = FutureProvider.autoDispose
    .family<MoodHistory, MoodQuery>(
      (ref, query) => ref
          .watch(moodRepositoryProvider)
          .history(
            elderlyId: query.elderlyId,
            days: query.days,
            tzOffsetMinutes: ref.read(tzOffsetProvider)(),
          ),
    );
