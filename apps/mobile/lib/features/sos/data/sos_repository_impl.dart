import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/offline_store.dart';
import '../../../core/notifications/notification_service.dart';
import '../domain/sos.dart';

final sosRepositoryProvider = Provider<SosRepository>(
  (ref) => SosRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(offlineStoreProvider),
  ),
);

final sosConfirmationProvider = Provider<SosConfirmation>(
  (ref) => const DeviceSosConfirmation(),
);

class SosRepositoryImpl implements SosRepository {
  SosRepositoryImpl(this._dio, this._store);

  final Dio _dio;
  final OfflineStore _store;

  @override
  Future<void> send() async {
    try {
      await _dio.post<Object?>('/alerts/sos', data: const <String, Object>{});
    } on DioException catch (error) {
      throw Failure.from(error);
    }
  }

  @override
  Future<List<SosContact>> contacts() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/calm/orientation');
      final family = res.data?['family'];
      final saved = [
        if (family is List)
          for (final c in family)
            if (c is Map) _cacheRow(c),
      ];
      // The same list and format the calm space and offline assistant read.
      if (saved.any((c) => (c['phone'] ?? '').isNotEmpty)) {
        await _store.write(CacheKey.careContacts, saved);
      }
      return parseCached(saved);
    } on DioException catch (error) {
      AppLogger.info('SOS contacts from this phone: ${error.type}');
    } on Object catch (error, stack) {
      AppLogger.error('Reading SOS contacts failed', error, stack);
    }
    return parseCached(await _store.read(CacheKey.careContacts));
  }

  static Map<String, String> _cacheRow(Map<dynamic, dynamic> c) => {
    'name': '${c['name'] ?? ''}'.trim(),
    'role': switch (c['kind']) {
      'emergency' => 'Emergency',
      'doctor' => 'Doctor',
      _ => 'Caregiver',
    },
    'phone': '${c['phone'] ?? ''}'.trim(),
  };

  /// Saved contacts `{name, role, phone}` with a phone, family first
  /// (also used by tests).
  static List<SosContact> parseCached(List<Map<String, dynamic>> rows) {
    int rank(Object? role) => switch (role) {
      'Caregiver' => 0,
      'Emergency' => 1,
      _ => 2,
    };
    final usable = [
      for (final r in rows)
        if ('${r['phone'] ?? ''}'.trim().isNotEmpty && r['phone'] != 'null') r,
    ]..sort((a, b) => rank(a['role']).compareTo(rank(b['role'])));
    return [
      for (final r in usable)
        SosContact(
          name: '${r['name'] ?? ''}'.trim().isEmpty
              ? '${r['phone']}'.trim()
              : '${r['name']}'.trim(),
          phone: '${r['phone']}'.trim(),
        ),
    ];
  }
}

/// A notification on this phone; the id is the one the app has always used.
class DeviceSosConfirmation implements SosConfirmation {
  const DeviceSosConfirmation();

  static const _id = 999;

  @override
  Future<void> show({required String title, required String body}) =>
      NotificationService().showInstantNotification(
        id: _id,
        title: title,
        body: body,
      );
}
