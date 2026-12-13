import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../data/care_space_repository_impl.dart';
import '../../domain/care_space_repository.dart';
import 'care_space_providers.dart';

/// Saving an elderly person's medical details: the failure, or null.
final medicalEditorProvider =
    NotifierProvider.autoDispose<
      MedicalEditor,
      ({bool saving, Failure? failure})
    >(MedicalEditor.new);

class MedicalEditor
    extends AutoDisposeNotifier<({bool saving, Failure? failure})> {
  bool _disposed = false;

  @override
  ({bool saving, Failure? failure}) build() {
    ref.onDispose(() => _disposed = true);
    return (saving: false, failure: null);
  }

  void _set(({bool saving, Failure? failure}) next) {
    if (!_disposed) state = next;
  }

  /// True when saved; the elderly list (and so every medical card) reloads.
  Future<bool> save(int elderlyId, MedicalDetails details) async {
    if (state.saving) return false;
    _set((saving: true, failure: null));
    try {
      await ref
          .read(careSpaceRepositoryProvider)
          .updateMedical(elderlyId, details);
      ref.invalidate(elderlyListProvider);
      _set((saving: false, failure: null));
      return true;
    } on Failure catch (failure) {
      _set((saving: false, failure: failure));
      return false;
    }
  }
}
