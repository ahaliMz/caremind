import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A Dio whose requests are answered by [handler] (no network). Return a
/// (status, body) pair, or null to fail as if the phone were offline.
Dio stubDio(
  (int, Object?)? Function(RequestOptions request) handler, {
  List<RequestOptions>? log,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://test.invalid/api'));
  dio.httpClientAdapter = _StubAdapter(handler, log);
  return dio;
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._handler, this._log);

  final (int, Object?)? Function(RequestOptions) _handler;
  final List<RequestOptions>? _log;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    _log?.add(options);
    final answer = _handler(options);
    if (answer == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline (stub)',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(answer.$2),
      answer.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
