import '../../../core/navigation/app_paths.dart';
import 'state/memories_providers.dart';

/// Each role's memory locations, so pages and dialogs serve both.
extension MemoryOwnerPaths on MemoryOwner {
  String get list => switch (this) {
    MemoryOwner.caregiver => AppPaths.caregiverMemoriesRoot,
    MemoryOwner.elderly => AppPaths.elderlyTimeline,
  };

  String edit(int id) => switch (this) {
    MemoryOwner.caregiver => AppPaths.caregiverMemoryEdit(id),
    MemoryOwner.elderly => AppPaths.elderlyMemoryEdit(id),
  };

  String delete(int id) => switch (this) {
    MemoryOwner.caregiver => AppPaths.caregiverMemoryDelete(id),
    MemoryOwner.elderly => AppPaths.elderlyMemoryDelete(id),
  };

  String photo(int id) => switch (this) {
    MemoryOwner.caregiver => AppPaths.caregiverMemoryPhoto(id),
    MemoryOwner.elderly => AppPaths.elderlyMemoryPhoto(id),
  };
}
