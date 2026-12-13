import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/sos_repository_impl.dart';
import '../../domain/sos.dart';

/// People to call when the alert cannot be sent.
final sosContactsProvider = FutureProvider.autoDispose<List<SosContact>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(sosRepositoryProvider).contacts();
});

/// Sending the alert: in progress, or the reason it failed.
typedef SosState = ({bool sending, Failure? failure});

final sosControllerProvider =
    NotifierProvider.autoDispose<SosController, SosState>(SosController.new);

class SosController extends AutoDisposeNotifier<SosState> {
  bool _disposed = false;

  @override
  SosState build() {
    ref.onDispose(() => _disposed = true);
    return (sending: false, failure: null);
  }

  void _set(SosState next) {
    if (!_disposed) state = next;
  }

  /// True when the family was alerted. A frightened person may tap again and
  /// again: only one alert is ever in flight.
  Future<bool> send({
    required String confirmTitle,
    required String confirmBody,
  }) async {
    if (state.sending) return false;
    _set((sending: true, failure: null));
    try {
      await ref.read(sosRepositoryProvider).send();
      await ref
          .read(sosConfirmationProvider)
          .show(title: confirmTitle, body: confirmBody);
      _set((sending: false, failure: null));
      return true;
    } on Failure catch (failure) {
      _set((sending: false, failure: failure));
      return false;
    }
  }
}
