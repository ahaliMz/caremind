import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/state/session_controller.dart';
import '../../data/care_space_repository_impl.dart';
import '../../domain/care_space.dart';
import '../../../../core/utils/cached.dart';

/// The care space's elderly people, shared by every caregiver tab. Offline it
/// holds the saved copy.
final elderlyListProvider = FutureProvider<Cached<List<ElderlyMember>>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(careSpaceRepositoryProvider).elderly();
});

/// The person the caregiver is looking at, chosen on the dashboard or by a
/// link's `?elderly=`. Null until someone is chosen: the first person is used.
final selectedElderlyIdProvider =
    NotifierProvider<SelectedElderlyController, int?>(
      SelectedElderlyController.new,
    );

class SelectedElderlyController extends Notifier<int?> {
  @override
  int? build() {
    ref.watch(currentUserIdProvider);
    return null;
  }

  void select(int? elderlyId) {
    if (elderlyId != null && elderlyId > 0) state = elderlyId;
  }
}

/// The chosen elderly person (or the first one), null when there is none.
final selectedElderlyProvider = Provider<AsyncValue<ElderlyMember?>>((ref) {
  final id = ref.watch(selectedElderlyIdProvider);
  return ref.watch(elderlyListProvider).whenData((list) {
    final people = list.value;
    if (people.isEmpty) return null;
    return people.firstWhere((e) => e.id == id, orElse: () => people.first);
  });
});

final careSpaceProvider = FutureProvider<CareSpace>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(careSpaceRepositoryProvider).current();
});

final careMembersProvider = FutureProvider<List<CareMember>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(careSpaceRepositoryProvider).members();
});
