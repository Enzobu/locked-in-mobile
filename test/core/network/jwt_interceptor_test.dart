import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_constants.dart';
import 'package:locked_in_mobile/core/network/jwt_interceptor.dart';
import 'package:locked_in_mobile/core/network/token_refresher.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_http_adapter.dart';

const _protected = '/api/reservations';

Future<Object?> _errorOf(Future<Object?> call) async {
  try {
    await call;
    return null;
  } on Object catch (e) {
    return e;
  }
}

void main() {
  late TokenStorage storage;
  late FakeHttpAdapter api;
  late FakeHttpAdapter refreshApi;
  late Dio dio;
  late int expiredCalls;

  /// Accepts only `Bearer <validToken>` on the protected route.
  String validToken = 'jwt-2';

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = TokenStorage(store: InMemoryKeyValueStore());
    await storage.saveTokens(accessToken: 'jwt-1', refreshToken: 'refresh-1');
    expiredCalls = 0;
    validToken = 'jwt-2';

    api = FakeHttpAdapter((options) {
      final auth = options.headers['Authorization'];
      if (options.path == ApiConstants.login) {
        return jsonResponse({'code': 401}, status: 401);
      }
      if (auth != 'Bearer $validToken') {
        return jsonResponse({'code': 401}, status: 401);
      }
      return jsonResponse({'ok': true});
    });
    refreshApi = FakeHttpAdapter(
      (options) =>
          jsonResponse({'token': 'jwt-2', 'refreshToken': 'refresh-2'}),
    );

    final refreshDio = Dio()..httpClientAdapter = refreshApi;
    dio = Dio()..httpClientAdapter = api;
    dio.interceptors.add(
      JwtInterceptor(
        tokenStorage: storage,
        retryDio: dio,
        refresher: TokenRefresher(dio: refreshDio),
        onSessionExpired: () => expiredCalls++,
      ),
    );
  });

  group('JwtInterceptor - request', () {
    test('adds the JWT to authenticated requests', () async {
      validToken = 'jwt-1';

      await dio.get<dynamic>(_protected);

      expect(api.requests.single.headers['Authorization'], 'Bearer jwt-1');
    });

    test('never sends the JWT to public auth endpoints', () async {
      await expectLater(
        dio.post<dynamic>(ApiConstants.login, data: {}),
        throwsA(isA<DioException>()),
      );

      expect(api.requests.single.headers['Authorization'], isNull);
    });

    test('sends no header without a session', () async {
      await storage.clearTokens();

      await expectLater(
        dio.get<dynamic>(_protected),
        throwsA(isA<DioException>()),
      );

      expect(api.requests.single.headers['Authorization'], isNull);
      expect(refreshApi.requests, isEmpty);
    });
  });

  group('JwtInterceptor - refresh on 401', () {
    test('refreshes, stores the rotated tokens and replays', () async {
      final response = await dio.get<dynamic>(_protected);

      expect(response.statusCode, 200);
      expect(refreshApi.requests.single.data, {'refreshToken': 'refresh-1'});
      expect(api.requests.last.headers['Authorization'], 'Bearer jwt-2');
      expect(await storage.getAccessToken(), 'jwt-2');
      expect(await storage.getRefreshToken(), 'refresh-2');
      expect(expiredCalls, 0);
    });

    test('concurrent 401s share a single refresh', () async {
      final responses = await Future.wait([
        dio.get<dynamic>(_protected),
        dio.get<dynamic>(_protected),
        dio.get<dynamic>(_protected),
      ]);

      expect(responses.map((r) => r.statusCode), [200, 200, 200]);
      expect(refreshApi.requests, hasLength(1));
    });

    test('a refused refresh token ends the session once', () async {
      refreshApi.handler = (_) => jsonResponse({'detail': 'no'}, status: 401);

      final results = await Future.wait([
        _errorOf(dio.get<dynamic>(_protected)),
        _errorOf(dio.get<dynamic>(_protected)),
      ]);

      for (final error in results) {
        expect((error as DioException).response?.statusCode, 401);
      }
      expect(await storage.hasTokens(), isFalse);
      expect(await storage.getRefreshToken(), isNull);
      expect(expiredCalls, 1);
    });

    test('a refused fresh JWT ends the session', () async {
      validToken = 'never';

      await expectLater(
        dio.get<dynamic>(_protected),
        throwsA(isA<DioException>()),
      );

      expect(refreshApi.requests, hasLength(1));
      expect(await storage.hasTokens(), isFalse);
      expect(expiredCalls, 1);
    });

    test('offline while refreshing keeps the session', () async {
      refreshApi.handler = throwOffline;

      final error = await _errorOf(dio.get<dynamic>(_protected));

      expect((error! as DioException).type, DioExceptionType.connectionError);
      expect(await storage.getAccessToken(), 'jwt-1');
      expect(await storage.getRefreshToken(), 'refresh-1');
      expect(expiredCalls, 0);
    });

    test('no refresh token ends the session', () async {
      await storage.clearTokens();
      await storage.saveTokens(accessToken: 'jwt-1');

      await expectLater(
        dio.get<dynamic>(_protected),
        throwsA(isA<DioException>()),
      );

      expect(refreshApi.requests, isEmpty);
      expect(expiredCalls, 1);
    });

    test('a 401 of a public endpoint is left untouched', () async {
      await expectLater(
        dio.post<dynamic>(ApiConstants.login, data: {}),
        throwsA(isA<DioException>()),
      );

      expect(refreshApi.requests, isEmpty);
      expect(await storage.hasTokens(), isTrue);
    });

    test('other errors are left untouched', () async {
      api.handler = (_) => jsonResponse({'detail': 'boom'}, status: 500);

      await expectLater(
        dio.get<dynamic>(_protected),
        throwsA(isA<DioException>()),
      );

      expect(refreshApi.requests, isEmpty);
      expect(await storage.hasTokens(), isTrue);
    });
  });

  group('JwtInterceptor.isPublicPath', () {
    test('matches the auth endpoints, with or without a query', () {
      expect(JwtInterceptor.isPublicPath(ApiConstants.tokenRefresh), isTrue);
      expect(JwtInterceptor.isPublicPath('/api/login?x=1'), isTrue);
      expect(JwtInterceptor.isPublicPath(_protected), isFalse);
      expect(JwtInterceptor.isPublicPath('/api/customers/me'), isFalse);
    });
  });
}
