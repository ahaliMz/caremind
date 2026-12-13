import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/state/session_controller.dart';
import '../../data/reports_repository_impl.dart';
import '../../domain/adherence_report.dart';

/// The 7-day report for one elderly person (null: the care space default).
final adherenceReportProvider = FutureProvider.autoDispose
    .family<AdherenceReport, int?>((ref, elderlyId) {
      ref.watch(currentUserIdProvider);
      return ref
          .watch(reportsRepositoryProvider)
          .adherence(elderlyId: elderlyId);
    });
