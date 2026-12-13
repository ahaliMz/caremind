import 'care_space.dart';
import '../../../core/utils/cached.dart';

/// The caregiver's care space. Every method throws a `Failure` on error.
abstract interface class CareSpaceRepository {
  /// The elderly people of the care space. Offline, the saved copy (if any).
  Future<Cached<List<ElderlyMember>>> elderly();

  Future<CareSpace> current();

  Future<List<CareMember>> members();
}
