import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../auth/presentation/state/session_controller.dart';
import '../../data/admin_repository_impl.dart';
import '../../domain/admin.dart';

/// Every account, with the status change in progress (online only).
final adminUsersProvider =
    AsyncNotifierProvider<AdminUsersController, List<AdminUser>>(
      AdminUsersController.new,
    );

class AdminUsersController extends AsyncNotifier<List<AdminUser>> {
  final _changing = <int>{};

  @override
  Future<List<AdminUser>> build() {
    ref.watch(sessionScopeProvider);
    return ref.read(adminRepositoryProvider).users();
  }

  bool isChanging(int userId) => _changing.contains(userId);

  /// Reloads; a failure keeps the list on screen.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(
      () => ref.read(adminRepositoryProvider).users(),
    );
    if (next.hasValue || !state.hasValue) state = next;
  }

  /// Enables or disables an account. The switch moves at once and moves back
  /// when the server refuses; the failure is returned so the admin is told.
  Future<Failure?> setActive(AdminUser user, {required bool active}) async {
    if (!_changing.add(user.id)) return null;
    final before = state.valueOrNull;
    if (before != null) {
      state = AsyncData([
        for (final u in before)
          u.id == user.id ? u.copyWith(isActive: active) : u,
      ]);
    }
    try {
      await ref
          .read(adminRepositoryProvider)
          .setActive(user.id, active: active);
      ref.invalidate(adminAuditProvider);
      return null;
    } on Failure catch (failure) {
      if (before != null) state = AsyncData(before);
      return failure;
    } finally {
      _changing.remove(user.id);
      if (state.hasValue) state = AsyncData(state.requireValue);
    }
  }
}

/// The latest admin actions (online only).
final adminAuditProvider = FutureProvider<List<AuditEntry>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(adminRepositoryProvider).auditLog();
});

/// The AI's prompt templates (online only).
final promptTemplatesProvider = FutureProvider<List<PromptTemplate>>((ref) {
  ref.watch(sessionScopeProvider);
  return ref.watch(adminRepositoryProvider).templates();
});

/// One template by id, null when it does not exist.
final promptTemplateProvider =
    Provider.family<AsyncValue<PromptTemplate?>, int>(
      (ref, id) => ref
          .watch(promptTemplatesProvider)
          .whenData((list) => list.where((t) => t.id == id).firstOrNull),
    );

/// Saving a template: in progress, the failure, or empty text.
typedef TemplateSaveState = ({bool saving, Failure? failure, bool empty});

final templateEditorProvider =
    NotifierProvider.autoDispose<TemplateEditor, TemplateSaveState>(
      TemplateEditor.new,
    );

class TemplateEditor extends AutoDisposeNotifier<TemplateSaveState> {
  bool _disposed = false;

  @override
  TemplateSaveState build() {
    ref.onDispose(() => _disposed = true);
    return (saving: false, failure: null, empty: false);
  }

  void _set(TemplateSaveState next) {
    if (!_disposed) state = next;
  }

  /// True when saved; the template list and the audit log reload.
  Future<bool> save(int templateId, String text) async {
    if (state.saving) return false;
    if (text.trim().isEmpty) {
      _set((saving: false, failure: null, empty: true));
      return false;
    }
    _set((saving: true, failure: null, empty: false));
    try {
      await ref.read(adminRepositoryProvider).updateTemplate(templateId, text);
      ref
        ..invalidate(promptTemplatesProvider)
        ..invalidate(adminAuditProvider);
      _set((saving: false, failure: null, empty: false));
      return true;
    } on Failure catch (failure) {
      _set((saving: false, failure: failure, empty: false));
      return false;
    }
  }
}
