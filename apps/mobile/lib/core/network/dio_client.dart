import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../logger/app_logger.dart';
import '../storage/token_store.dart';

/// Called when the server refused to refresh the session, so the app signs
/// out. Set in `bootstrap`.
final sessionExpiredCallbackProvider = Provider<void Function()>(
  (ref) => () {},
);

BaseOptions _options() => BaseOptions(
  baseUrl: AppConfig.apiBase,
  connectTimeout: const Duration(seconds: 20),
  // The free server tier can take ~30 s to wake up.
  receiveTimeout: const Duration(seconds: 45),
  sendTimeout: const Duration(seconds: 20),
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
);

/// The one configured HTTP client (CLAUDE.md 6).
final dioProvider = Provider<Dio>((ref) {
  final tokens = ref.watch(tokenStoreProvider);
  final dio = Dio(_options());
  // The refresh call has its own client, so it never passes through the
  // interceptor that is waiting for it.
  final refresher = TokenRefresher(
    Dio(_options()),
    tokens,
    onExpired: () => ref.read(sessionExpiredCallbackProvider)(),
  );
  dio.interceptors.add(AuthInterceptor(dio, tokens, refresher));
  ref.onDispose(dio.close);
  return dio;
});

/// Gets a new access token with the refresh token, once for every request
/// waiting on it.
class TokenRefresher {
  TokenRefresher(this._dio, this._tokens, {required void Function() onExpired})
    : _onExpired = onExpired;

  final Dio _dio;
  final TokenStore _tokens;
  final void Function() _onExpired;
  Future<bool>? _inFlight;

  Future<bool> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<bool> _refresh() async {
    final refreshToken = await _tokens.refreshToken();
    if (refreshToken == null) return false;
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final access = res.data?['accessToken'];
      if (access is! String || access.isEmpty) return false;
      await _tokens.saveAccessToken(access);
      return true;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // Only a definite refusal ends the session. A waking or failing server
      // (5xx, no network) must not sign the person out and drop the offline
      // queue of medicines and memories they entered.
      if (status == 400 || status == 401 || status == 403) {
        AppLogger.info('Session refresh refused ($status)');
        await _tokens.clear();
        _onExpired();
      }
      return false;
    }
  }
}

/// Adds the access token and, on a 401, refreshes it once and retries.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._dio, this._tokens, this._refresher);

  final Dio _dio;
  final TokenStore _tokens;
  final TokenRefresher _refresher;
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
    final token = await _tokens.accessToken();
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
    if (!await _refresher.refresh()) {
      handler.next(err);
      return;
    }
    try {
      request.extra[_retriedKey] = true;
      final token = await _tokens.accessToken();
      request.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await _dio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
