import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api_client.dart';
import '../../config.dart';

/// The one configured HTTP client for migrated features (CLAUDE.md 6).
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBase,
      connectTimeout: const Duration(seconds: 20),
      // The free server tier can take ~30 s to wake up.
      receiveTimeout: const Duration(seconds: 45),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  dio.interceptors.add(AuthInterceptor(dio));
  ref.onDispose(dio.close);
  return dio;
});

/// Adds the access token and, on a 401, refreshes it once and retries.
///
/// The refresh itself is shared with the pre-migration ApiClient, so both clients
/// use one single-flight refresh and one token store.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._dio);

  final Dio _dio;
  static const _retriedKey = 'caremind_retried';
  static const _publicPaths = [
    '/auth/login',
    '/auth/refresh',
    '/auth/register',
    '/auth/forgot-password',
    '/auth/reset-password',
  ];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await ApiClient.getAccessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final isAuthPath = _publicPaths.any(request.path.startsWith);
    if (err.response?.statusCode != 401 ||
        isAuthPath ||
        request.extra[_retriedKey] == true) {
      handler.next(err);
      return;
    }
    final refreshed = await ApiClient.refreshAccessToken();
    if (!refreshed) {
      handler.next(err);
      return;
    }
    try {
      request.extra[_retriedKey] = true;
      final token = await ApiClient.getAccessToken();
      request.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await _dio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
