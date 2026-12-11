import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/dio_client.dart';
import 'package:locked_in_mobile/core/network/redacting_log_interceptor.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  group('RedactingLogInterceptor.redact', () {
    test('masks passwords and tokens at any depth', () {
      final redacted = RedactingLogInterceptor.redact({
        'email': 'a@b.c',
        'password': 'secret',
        'nested': {'refreshToken': 'r', 'newPassword': 'n'},
        'list': [
          {'token': 't'},
        ],
      });

      expect(redacted, {
        'email': 'a@b.c',
        'password': '***',
        'nested': {'refreshToken': '***', 'newPassword': '***'},
        'list': [
          {'token': '***'},
        ],
      });
    });

    test('masks the Authorization header', () {
      expect(
        RedactingLogInterceptor.redactHeaders({
          'Authorization': 'Bearer jwt',
          'Accept': 'application/json',
        }),
        {'Authorization': '***', 'Accept': 'application/json'},
      );
    });

    test('masks a token in the query string', () {
      final uri = Uri.parse('https://x.test/a?token=abc&page=2');
      final redacted = RedactingLogInterceptor.redactUri(uri);
      expect(redacted, contains('page=2'));
      expect(redacted, isNot(contains('abc')));
    });
  });

  group('RedactingLogInterceptor logs', () {
    test('never print the credentials of a login', () async {
      final lines = <String>[];
      final adapter = FakeHttpAdapter(
        (_) =>
            jsonResponse({'token': 'jwt-secret', 'refreshToken': 'r-secret'}),
      );
      final dio = Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(RedactingLogInterceptor(logPrint: lines.add));

      await dio.post<dynamic>(
        '/api/login',
        data: {'email': 'a@b.c', 'password': 'p4ssw0rd!'},
        options: Options(headers: {'Authorization': 'Bearer old-jwt'}),
      );

      final log = lines.join('\n');
      expect(log, contains('/api/login'));
      for (final secret in ['p4ssw0rd!', 'jwt-secret', 'r-secret', 'old-jwt']) {
        expect(log, isNot(contains(secret)));
      }
    });
  });

  group('DioClient logging', () {
    test('adds no log interceptor when logging is off (release)', () {
      SharedPreferences.setMockInitialValues({});
      final client = DioClient(
        tokenStorage: TokenStorage(store: InMemoryKeyValueStore()),
        logRequests: false,
      );

      expect(
        client.dio.interceptors.whereType<RedactingLogInterceptor>(),
        isEmpty,
      );
      expect(client.dio.interceptors.whereType<LogInterceptor>(), isEmpty);
    });

    test('logs through the redacting interceptor in debug', () {
      final client = DioClient(
        tokenStorage: TokenStorage(store: InMemoryKeyValueStore()),
        logRequests: true,
      );

      expect(
        client.dio.interceptors.whereType<RedactingLogInterceptor>(),
        hasLength(1),
      );
      expect(client.dio.interceptors.whereType<LogInterceptor>(), isEmpty);
    });
  });
}
