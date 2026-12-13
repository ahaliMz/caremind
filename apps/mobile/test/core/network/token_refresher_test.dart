import 'package:caremind/core/network/dio_client.dart';
import 'package:caremind/core/storage/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stub_dio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStore tokens;
  var expired = 0;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tokens = TokenStore();
    await tokens.saveTokens(accessToken: 'old', refreshToken: 'r1');
    expired = 0;
  });

  TokenRefresher refresher(
    (int, Object?)? answer, {
    List<RequestOptions>? log,
  }) => TokenRefresher(
    stubDio((_) => answer, log: log),
    tokens,
    onExpired: () => expired++,
  );

  test('a new access token is saved; callers share one request', () async {
    final log = <RequestOptions>[];
    final r = refresher((200, {'accessToken': 'new'}), log: log);
    final results = await Future.wait([r.refresh(), r.refresh()]);
    expect(results, [true, true]);
    expect(log, hasLength(1));
    expect(await tokens.accessToken(), 'new');
    expect(expired, 0);
  });

  test('a refused refresh ends the session', () async {
    final r = refresher((401, {'error': 'expired'}));
    expect(await r.refresh(), isFalse);
    expect(await tokens.accessToken(), isNull);
    expect(expired, 1);
  });

  test('a waking server or no network keeps the session', () async {
    expect(await refresher((503, null)).refresh(), isFalse);
    expect(await refresher(null).refresh(), isFalse);
    expect(await tokens.refreshToken(), 'r1');
    expect(expired, 0);
  });
}
