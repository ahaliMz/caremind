import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/offline_store.dart';
import '../domain/calm.dart';
import '../domain/calm_repository.dart';
import 'calm_dtos.dart';

/// Reads and writes the phone's saved care contacts (shared with the home screen
/// and the offline assistant). Replaced in tests.
abstract interface class ContactCache {
  Future<List<dynamic>> read();

  Future<void> write(List<dynamic> contacts);
}

class SecureStorageContactCache implements ContactCache {
  const SecureStorageContactCache(this._store);

  final OfflineStore _store;

  @override
  Future<List<dynamic>> read() => _store.read(CacheKey.careContacts);

  @override
  Future<void> write(List<dynamic> contacts) => _store.write(
    CacheKey.careContacts,
    [
      for (final c in contacts)
        if (c is Map) Map<String, dynamic>.from(c),
    ],
  );
}

final contactCacheProvider = Provider<ContactCache>(
  (ref) => SecureStorageContactCache(ref.watch(offlineStoreProvider)),
);

final calmRepositoryProvider = Provider<CalmRepository>(
  (ref) => CalmRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(contactCacheProvider),
  ),
);

class CalmRepositoryImpl implements CalmRepository {
  CalmRepositoryImpl(this._dio, this._cache);

  final Dio _dio;
  final ContactCache _cache;

  @override
  Future<CalmOrientation> orientation() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/calm/orientation');
      final orientation = OrientationDto.fromJson(
        res.data ?? const {},
      ).toDomain();
      if (orientation.contacts.any((c) => c.phone != null)) {
        await _cache.write(contactsToCache(orientation.contacts));
      }
      return orientation;
    } on DioException catch (error) {
      final failure = Failure.from(error);
      // Orientation matters most when the person is confused, so it never fails
      // for lack of network: day and time are on the phone, contacts are saved.
      if (failure.isConnectivity || failure is ServerFailure) {
        return CalmOrientation(
          contacts: contactsFromCache(await _cache.read()),
          fromCache: true,
        );
      }
      throw failure;
    } catch (error, stack) {
      AppLogger.error('Reading orientation failed', error, stack);
      return CalmOrientation(
        contacts: contactsFromCache(await _cache.read()),
        fromCache: true,
      );
    }
  }

  @override
  Future<void> logBreathing({
    required int cycles,
    required int seconds,
    required bool completed,
  }) async {
    try {
      await _dio.post<Object?>(
        '/calm/sessions',
        data: {
          'kind': 'breathing',
          'cycles': cycles,
          'seconds': seconds,
          'completed': completed,
        },
      );
    } on DioException catch (error) {
      throw Failure.from(error);
    }
  }
}
