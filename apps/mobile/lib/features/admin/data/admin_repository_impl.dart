import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/domain/app_user.dart';
import '../domain/admin.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepositoryImpl(ref.watch(dioProvider)),
);

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._dio);

  final Dio _dio;

  Future<T> _guard<T>(String what, Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw Failure.from(error);
    } on Failure {
      rethrow;
    } catch (error, stack) {
      AppLogger.error('$what failed', error, stack);
      throw const BadResponseFailure();
    }
  }

  static int? _int(Object? v) => switch (v) {
    final int i => i,
    final num n => n.toInt(),
    final String s => int.tryParse(s),
    _ => null,
  };

  static String _text(Object? v) => v == null ? '' : '$v'.trim();

  /// Rows of a list, or of `data[key]` when the server wraps it.
  static List<Map<String, dynamic>> rows(Object? data, String key) {
    final list = data is List ? data : (data is Map ? data[key] : null);
    return [
      if (list is List)
        for (final row in list)
          if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  /// Parses `GET /admin/users` (also used by tests).
  static List<AdminUser> parseUsers(Object? data) => [
    for (final r in rows(data, 'users'))
      if (_int(r['id']) case final id?)
        AdminUser(
          id: id,
          email: _text(r['email']),
          role: UserRole.fromWire(r['role']),
          firstName: _text(r['first_name']),
          lastName: _text(r['last_name']),
          isActive: r['is_active'] == true || _int(r['is_active']) == 1,
        ),
  ];

  /// Parses `GET /admin/logs` (also used by tests).
  static List<AuditEntry> parseAudit(Object? data) => [
    for (final r in rows(data, 'audit_logs'))
      if (_int(r['id']) case final id?)
        AuditEntry(
          id: id,
          action: _text(r['action']),
          adminEmail: _text(r['admin_email']),
          targetType: _text(r['target_type']),
          targetId: r['target_id'] == null ? null : _text(r['target_id']),
          details: switch (r['details']) {
            null => '',
            final String s => s,
            final other => jsonEncode(other),
          },
          at: DateTime.tryParse(_text(r['created_at']))?.toLocal(),
        ),
  ];

  /// Parses `GET /admin/prompt-templates` (also used by tests).
  static List<PromptTemplate> parseTemplates(Object? data) => [
    for (final r in rows(data, 'templates'))
      if (_int(r['id']) case final id?)
        PromptTemplate(
          id: id,
          key: _text(r['template_key']),
          description: _text(r['description']),
          text: _text(r['template_text']),
        ),
  ];

  @override
  Future<List<AdminUser>> users() => _guard('Reading users', () async {
    final res = await _dio.get<Object?>('/admin/users');
    return parseUsers(res.data);
  });

  @override
  Future<List<AuditEntry>> auditLog() =>
      _guard('Reading the audit log', () async {
        final res = await _dio.get<Object?>('/admin/logs');
        return parseAudit(res.data);
      });

  @override
  Future<List<PromptTemplate>> templates() =>
      _guard('Reading prompt templates', () async {
        final res = await _dio.get<Object?>('/admin/prompt-templates');
        return parseTemplates(res.data);
      });

  @override
  Future<void> setActive(int userId, {required bool active}) => _guard(
    'Changing an account status',
    () => _dio.patch<Object?>(
      '/admin/users/$userId/status',
      data: {'is_active': active},
    ),
  );

  @override
  Future<void> updateTemplate(int templateId, String text) => _guard(
    'Updating a prompt template',
    () => _dio.patch<Object?>(
      '/admin/prompt-templates/$templateId',
      data: {'template_text': text.trim()},
    ),
  );
}
