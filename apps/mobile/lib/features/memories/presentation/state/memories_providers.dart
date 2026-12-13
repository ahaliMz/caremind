import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/memories_repository_impl.dart';
import '../../domain/memory.dart';

/// The loaded memories with paging state (CLAUDE.md 6: hasMore,
/// isLoadingMore and loadMoreFailure are explicit).
class MemoryListState {
  const MemoryListState({
    required this.items,
    required this.hasMore,
    this.fromCache = false,
    this.isLoadingMore = false,
    this.loadMoreFailure,
  });

  final List<Memory> items;
  final bool hasMore;
  final bool fromCache;
  final bool isLoadingMore;
  final Failure? loadMoreFailure;

  MemoryListState copyWith({
    List<Memory>? items,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? loadMoreFailure,
    bool clearFailure = false,
  }) => MemoryListState(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    fromCache: fromCache,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: clearFailure
        ? null
        : loadMoreFailure ?? this.loadMoreFailure,
  );
}

/// The signed-in person's memories (the server returns the caregiver's care
/// space or the elderly person's own).
final memoriesProvider =
    AsyncNotifierProvider<MemoriesController, MemoryListState>(
      MemoriesController.new,
    );

/// One loaded memory by id, null when it is not (or no longer) there.
final memoryProvider = Provider.family<AsyncValue<Memory?>, int>(
  (ref, id) => ref
      .watch(memoriesProvider)
      .whenData((s) => s.items.where((m) => m.id == id).firstOrNull),
);

class MemoriesController extends AsyncNotifier<MemoryListState> {
  @override
  Future<MemoryListState> build() async {
    ref.watch(currentUserIdProvider);
    return _first();
  }

  Future<MemoryListState> _first() async {
    final page = await ref.read(memoriesRepositoryProvider).page();
    return MemoryListState(
      items: page.items,
      hasMore: page.hasMore,
      fromCache: page.fromCache,
    );
  }

  /// Pull-to-refresh: the list stays on screen; a failure keeps it.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(_first);
    if (next.hasValue || !state.hasValue) state = next;
  }

  /// The next page; one request at a time, and a failure shows a retry at the
  /// bottom instead of replacing the list.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    final lastId = current.items
        .lastWhere((m) => m.id != null, orElse: () => current.items.last)
        .id;
    if (lastId == null) return;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearFailure: true),
    );
    try {
      final page = await ref
          .read(memoriesRepositoryProvider)
          .page(beforeId: lastId);
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(
          items: [...latest.items, ...page.items],
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      );
    } on Failure catch (failure) {
      final latest = state.valueOrNull ?? current;
      state = AsyncData(
        latest.copyWith(isLoadingMore: false, loadMoreFailure: failure),
      );
    }
  }
}

/// Why a memory cannot be saved yet.
enum MemoryProblem { empty, missingPerson, offlinePhoto }

class MemoryFormState {
  const MemoryFormState({this.submitting = false, this.problem, this.failure});

  final bool submitting;
  final MemoryProblem? problem;
  final Failure? failure;

  static const idle = MemoryFormState();
  static const busy = MemoryFormState(submitting: true);
}

/// Who uses the form: only the elderly phone queues words offline.
enum MemoryOwner { caregiver, elderly }

final memoryEditorProvider = NotifierProvider.autoDispose
    .family<MemoryEditor, MemoryFormState, MemoryOwner>(MemoryEditor.new);

class MemoryEditor
    extends AutoDisposeFamilyNotifier<MemoryFormState, MemoryOwner> {
  bool _disposed = false;

  @override
  MemoryFormState build(MemoryOwner owner) {
    ref.onDispose(() => _disposed = true);
    return MemoryFormState.idle;
  }

  void _set(MemoryFormState next) {
    if (!_disposed) state = next;
  }

  /// [personChosen]: false while a caregiver of several people has not said
  /// who the memory is for (nothing is preselected).
  Future<AddMemoryResult?> add(
    MemoryDraft draft, {
    bool personChosen = true,
  }) async {
    if (state.submitting) return null;
    if (draft.isEmpty) {
      _set(const MemoryFormState(problem: MemoryProblem.empty));
      return null;
    }
    if (!personChosen) {
      _set(const MemoryFormState(problem: MemoryProblem.missingPerson));
      return null;
    }
    _set(MemoryFormState.busy);
    try {
      final result = await ref
          .read(memoriesRepositoryProvider)
          .add(draft, queueOffline: arg == MemoryOwner.elderly);
      await ref.read(memoriesProvider.notifier).refresh();
      _set(MemoryFormState.idle);
      return result;
    } on Failure catch (failure) {
      final offlinePhoto =
          arg == MemoryOwner.elderly &&
          failure.isConnectivity &&
          draft.photo != null;
      _set(
        MemoryFormState(
          problem: offlinePhoto ? MemoryProblem.offlinePhoto : null,
          failure: offlinePhoto ? null : failure,
        ),
      );
      return null;
    }
  }

  Future<bool> update(
    int id, {
    required String text,
    MemoryCategory? category,
  }) async {
    if (state.submitting) return false;
    if (text.trim().isEmpty) {
      _set(const MemoryFormState(problem: MemoryProblem.empty));
      return false;
    }
    _set(MemoryFormState.busy);
    try {
      await ref
          .read(memoriesRepositoryProvider)
          .update(id, text: text, category: category);
      await ref.read(memoriesProvider.notifier).refresh();
      _set(MemoryFormState.idle);
      return true;
    } on Failure catch (failure) {
      _set(MemoryFormState(failure: failure));
      return false;
    }
  }

  Future<bool> delete(int id) async {
    if (state.submitting) return false;
    _set(MemoryFormState.busy);
    try {
      await ref.read(memoriesRepositoryProvider).delete(id);
      await ref.read(memoriesProvider.notifier).refresh();
      _set(MemoryFormState.idle);
      return true;
    } on Failure catch (failure) {
      _set(MemoryFormState(failure: failure));
      return false;
    }
  }
}
