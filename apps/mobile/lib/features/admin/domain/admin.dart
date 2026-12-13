import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/domain/app_user.dart';

part 'admin.freezed.dart';

/// An account as the admin sees it.
@freezed
abstract class AdminUser with _$AdminUser {
  const factory AdminUser({
    required int id,
    required String email,
    required UserRole role,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default(true) bool isActive,
  }) = _AdminUser;

  const AdminUser._();

  String get fullName => '$firstName $lastName'.trim();
}

/// One admin action, newest first.
@freezed
abstract class AuditEntry with _$AuditEntry {
  const factory AuditEntry({
    required int id,
    required String action,
    @Default('') String adminEmail,
    @Default('') String targetType,
    String? targetId,
    @Default('') String details,
    DateTime? at,
  }) = _AuditEntry;
}

/// A text the AI engine fills in (for example a reminder confirmation).
@freezed
abstract class PromptTemplate with _$PromptTemplate {
  const factory PromptTemplate({
    required int id,
    required String key,
    @Default('') String description,
    @Default('') String text,
  }) = _PromptTemplate;
}

/// The admin panel's data. Every method throws a `Failure` on error.
abstract interface class AdminRepository {
  Future<List<AdminUser>> users();

  Future<List<AuditEntry>> auditLog();

  Future<List<PromptTemplate>> templates();

  Future<void> setActive(int userId, {required bool active});

  Future<void> updateTemplate(int templateId, String text);
}
