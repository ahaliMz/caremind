import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/clock.dart';
import '../../data/mood_repository_impl.dart';
import '../../domain/mood.dart';
import '../../domain/mood_repository.dart';

part 'mood_card_controller.freezed.dart';

enum MoodCardPhase { loading, loadFailed, asking, answered }

/// The daily "how are you feeling?" card on the elderly person's home screen.
@freezed
abstract class MoodCardState with _$MoodCardState {
  const factory MoodCardState({
    TodayMood? today,
    @Default(false) bool loadFailed,

    /// The person tapped "Change" after answering.
    @Default(false) bool changing,

    /// The answer being saved (its button shows a loader; the others wait).
    Mood? submitting,
    MoodCheckInResult? result,
    Failure? submitError,
  }) = _MoodCardState;

  const MoodCardState._();

  MoodCardPhase get phase {
    if (loadFailed) return MoodCardPhase.loadFailed;
    final known = today;
    if (known == null) return MoodCardPhase.loading;
    if (changing || !known.checkedIn) return MoodCardPhase.asking;
    return MoodCardPhase.answered;
  }
}

final moodCardControllerProvider =
    NotifierProvider.autoDispose<MoodCardController, MoodCardState>(
      MoodCardController.new,
    );

class MoodCardController extends AutoDisposeNotifier<MoodCardState> {
  late MoodRepository _repository;
  bool _disposed = false;

  @override
  MoodCardState build() {
    _repository = ref.watch(moodRepositoryProvider);
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(load);
    return const MoodCardState();
  }

  void _emit(MoodCardState next) {
    if (!_disposed) state = next;
  }

  Future<void> load() async {
    _emit(state.copyWith(loadFailed: false));
    try {
      final today = await _repository.today(
        tzOffsetMinutes: ref.read(tzOffsetProvider)(),
      );
      _emit(state.copyWith(today: today));
    } on Failure {
      _emit(state.copyWith(loadFailed: true));
    }
  }

  /// Saves the answer. A second tap while one is being saved does nothing.
  Future<void> checkIn(Mood mood, {required String languageCode}) async {
    if (state.submitting != null) return;
    _emit(state.copyWith(submitting: mood, submitError: null));
    try {
      final result = await _repository.checkIn(
        mood,
        languageCode: languageCode,
        tzOffsetMinutes: ref.read(tzOffsetProvider)(),
      );
      _emit(
        state.copyWith(
          submitting: null,
          result: result,
          changing: false,
          today: TodayMood(checkedIn: true, mood: mood),
        ),
      );
    } on Failure catch (failure) {
      _emit(state.copyWith(submitting: null, submitError: failure));
    }
  }

  /// Ask again ("Change"): the earlier answer stays saved until a new one is chosen.
  void change() =>
      _emit(state.copyWith(changing: true, result: null, submitError: null));
}
