import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_constants.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/core/network/dio_client.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:locked_in_mobile/features/auth/data/datasources/api_auth_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter api;
  late TokenStorage storage;
  late ApiAuthDatasource datasource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeHttpAdapter();
    storage = TokenStorage(store: InMemoryKeyValueStore());
    datasource = ApiAuthDatasource(
      dioClient: DioClient(
        tokenStorage: storage,
        logRequests: false,
        httpClientAdapter: api,
      ),
      languageCode: () => 'de',
    );
  });

  group('ApiAuthDatasource', () {
    test('login posts the credentials and returns both tokens', () async {
      api.handler = (_) => jsonResponse({'token': 'jwt', 'refreshToken': 'r'});

      final data = await datasource.login('a@b.c', 'password1');

      final request = api.requests.single;
      expect(request.path, ApiConstants.login);
      expect(request.data, {'email': 'a@b.c', 'password': 'password1'});
      expect(data, {'token': 'jwt', 'refreshToken': 'r'});
    });

    test('register sends the API contract, without birth date nor '
        'address, in the app language', () async {
      api.handler = (_) => jsonResponse({'message': 'ok'}, status: 202);

      await datasource.register(
        email: 'a@b.c',
        password: 'long password',
        firstname: 'Ada',
        lastname: 'Lovelace',
        acceptedLegalVersions: {'terms_of_service': '2026-12-11'},
      );

      final request = api.requests.single;
      expect(request.path, ApiConstants.register);
      expect(request.data, {
        'email': 'a@b.c',
        'password': 'long password',
        'firstname': 'Ada',
        'lastname': 'Lovelace',
        'acceptedLegalVersions': {'terms_of_service': '2026-12-11'},
        'locale': 'de',
      });
      expect(request.headers['Accept-Language'], 'de');
      expect(request.headers['Authorization'], isNull);
    });

    test('public calls never carry a stored JWT', () async {
      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'r');
      api.handler = (_) => jsonResponse({'message': 'ok'}, status: 202);

      await datasource.requestPasswordReset('a@b.c');
      await datasource.resendVerificationEmail('a@b.c');

      expect(api.requests.map((r) => r.path), [
        ApiConstants.passwordForgot,
        ApiConstants.registerResendVerification,
      ]);
      for (final request in api.requests) {
        expect(request.data, {'email': 'a@b.c'});
        expect(request.headers['Authorization'], isNull);
      }
    });

    test('verifyEmail exchanges the token for a session', () async {
      api.handler = (_) => jsonResponse({'token': 'jwt', 'refreshToken': 'r'});

      final data = await datasource.verifyEmail('link-token');

      expect(api.requests.single.path, ApiConstants.registerVerify);
      expect(api.requests.single.data, {'token': 'link-token'});
      expect(data['refreshToken'], 'r');
    });

    test('resetPassword sends the token and the new password', () async {
      api.handler = (_) => jsonResponse(null, status: 204);

      await datasource.resetPassword(token: 't', password: 'new password');

      expect(api.requests.single.path, ApiConstants.passwordReset);
      expect(api.requests.single.data, {
        'token': 't',
        'password': 'new password',
      });
    });

    test('an invalid link surfaces as a 400 ApiException', () async {
      api.handler = (_) =>
          jsonResponse({'detail': 'This link is invalid'}, status: 400);

      await expectLater(
        datasource.verifyEmail('bad'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 400)),
      );
    });

    test('getLegalDocuments returns the documents in force', () async {
      api.handler = (_) => jsonResponse([
        {'document': 'terms_of_service', 'version': 'v1', 'url': 'https://x'},
      ]);

      final documents = await datasource.getLegalDocuments();

      expect(api.requests.single.path, ApiConstants.legalDocuments);
      expect(documents.single['version'], 'v1');
    });

    test('logout revokes the refresh token', () async {
      api.handler = (_) => jsonResponse(null, status: 204);

      await datasource.logout('refresh');

      expect(api.requests.single.path, ApiConstants.logout);
      expect(api.requests.single.data, {'refreshToken': 'refresh'});
    });
  });
}
