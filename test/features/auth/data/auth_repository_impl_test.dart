import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/core/network/token_storage.dart';
import 'package:locked_in_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:locked_in_mobile/features/auth/domain/models/auth_failure.dart';
import 'package:locked_in_mobile/features/auth/domain/models/legal_document.dart';
import 'package:locked_in_mobile/features/auth/domain/models/registration_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../fake_auth_datasource.dart';

void main() {
  late FakeAuthDatasource datasource;
  late TokenStorage storage;
  late AuthRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    datasource = FakeAuthDatasource();
    storage = TokenStorage(store: InMemoryKeyValueStore());
    repository = AuthRepositoryImpl(
      datasource: datasource,
      tokenStorage: storage,
    );
  });

  Future<AuthFailure> failureOf(Future<void> call) async {
    try {
      await call;
    } on AuthFailure catch (failure) {
      return failure;
    }
    fail('expected an AuthFailure');
  }

  group('AuthRepositoryImpl - session', () {
    test('login stores the JWT and the refresh token', () async {
      await repository.login('a@b.c', 'password1');

      expect(await storage.getAccessToken(), 'jwt-a@b.c');
      expect(await storage.getRefreshToken(), 'refresh-a@b.c');
      expect(await repository.hasSession(), isTrue);
    });

    test('a 401 at login is invalid credentials', () async {
      datasource.loginError = const ApiException(
        statusCode: 401,
        message: 'Invalid credentials.',
      );

      final failure = await failureOf(repository.login('a@b.c', 'x'));

      expect(failure.kind, AuthFailureKind.invalidCredentials);
      expect(await storage.hasTokens(), isFalse);
    });

    test('a login answer without refresh token is a server error', () async {
      datasource.loginResponse = {'token': 'jwt'};

      final failure = await failureOf(repository.login('a@b.c', 'x'));

      expect(failure.kind, AuthFailureKind.server);
      expect(await storage.hasTokens(), isFalse);
    });

    test('verifyEmail opens the session of the link', () async {
      await repository.verifyEmail('valid');

      expect(datasource.verifiedTokens, ['valid']);
      expect(await storage.getAccessToken(), 'jwt-verified');
    });

    test('a 400 on verifyEmail is an invalid link', () async {
      datasource.verifyError = const ApiException(
        statusCode: 400,
        message: 'This link is invalid',
      );

      final failure = await failureOf(repository.verifyEmail('old'));

      expect(failure.kind, AuthFailureKind.invalidLink);
    });

    test('a 401 on the profile means the session expired', () async {
      datasource.customerError = const ApiException(
        statusCode: 401,
        message: 'Expired',
      );

      final failure = await failureOf(repository.getCurrentCustomer());

      expect(failure.kind, AuthFailureKind.sessionExpired);
    });

    test('logout erases the session and revokes it on the server', () async {
      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'r');

      await repository.logout();
      await pumpEventQueue();

      expect(await storage.hasTokens(), isFalse);
      expect(datasource.revokedRefreshTokens, ['r']);
    });

    test('logout offline still erases the session', () async {
      await storage.saveTokens(accessToken: 'jwt', refreshToken: 'r');
      datasource.logoutError = const ApiException(
        message: 'offline',
        isNetworkError: true,
      );

      await repository.logout();
      await pumpEventQueue();

      expect(await storage.hasTokens(), isFalse);
    });
  });

  group('AuthRepositoryImpl - account', () {
    const documents = [
      LegalDocument(key: 'terms_of_service', version: 'v1', url: 'u1'),
      LegalDocument(key: 'privacy_policy', version: 'v2', url: 'u2'),
    ];

    test('register sends the accepted versions by document', () async {
      await repository.register(
        const RegistrationRequest(
          email: 'a@b.c',
          password: 'long password',
          firstname: 'Ada',
          lastname: 'Lovelace',
          acceptedDocuments: documents,
        ),
      );

      expect(datasource.registeredVersions, {
        'terms_of_service': 'v1',
        'privacy_policy': 'v2',
      });
      expect(await storage.hasTokens(), isFalse);
    });

    test('a 422 keeps the first message of each field', () async {
      datasource.registerError = const ApiException(
        statusCode: 422,
        message: 'detail',
        data: {
          'violations': [
            {'propertyPath': 'password', 'message': 'too short'},
            {'propertyPath': 'password', 'message': 'leaked'},
            {'propertyPath': 'email', 'message': 'invalid'},
          ],
        },
      );

      final failure = await failureOf(
        repository.register(
          const RegistrationRequest(
            email: 'x',
            password: 'x',
            firstname: 'A',
            lastname: 'B',
            acceptedDocuments: [],
          ),
        ),
      );

      expect(failure.kind, AuthFailureKind.validation);
      expect(failure.fieldErrors, {
        'password': 'too short',
        'email': 'invalid',
      });
    });

    test('maps the HTTP errors to failures', () {
      AuthFailureKind kindOf(ApiException e) =>
          AuthRepositoryImpl.mapApiException(e).kind;

      expect(
        kindOf(const ApiException(message: 'x', isNetworkError: true)),
        AuthFailureKind.network,
      );
      expect(
        kindOf(const ApiException(message: 'x', statusCode: 429)),
        AuthFailureKind.tooManyAttempts,
      );
      expect(
        kindOf(const ApiException(message: 'x', statusCode: 503)),
        AuthFailureKind.server,
      );
      expect(
        kindOf(const ApiException(message: 'x', statusCode: 418)),
        AuthFailureKind.unknown,
      );
    });

    test('getLegalDocuments maps the API documents', () async {
      final result = await repository.getLegalDocuments();

      expect(result.map((d) => d.type), [
        LegalDocumentType.termsOfService,
        LegalDocumentType.termsOfSale,
        LegalDocumentType.privacyPolicy,
      ]);
    });

    test('password reset maps an expired link', () async {
      datasource.resetError = const ApiException(statusCode: 400, message: 'x');

      final failure = await failureOf(
        repository.resetPassword(token: 't', password: 'new password'),
      );

      expect(failure.kind, AuthFailureKind.invalidLink);
    });
  });
}
