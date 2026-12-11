import 'dart:async';

import '../../../../core/dtos/customer_dto.dart';
import '../../../../core/models/customer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/token_refresher.dart';
import '../../../../core/network/token_storage.dart';
import '../../domain/models/auth_failure.dart';
import '../../domain/models/legal_document.dart';
import '../../domain/models/registration_request.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';
import '../dtos/legal_document_dto.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.datasource,
    required this.tokenStorage,
  });

  final AuthDatasource datasource;
  final TokenStorage tokenStorage;

  @override
  Future<bool> hasSession() => tokenStorage.hasTokens();

  @override
  Future<void> login(String email, String password) async {
    final data = await _guard(
      () => datasource.login(email, password),
      onUnauthorized: AuthFailureKind.invalidCredentials,
    );
    await _openSession(data);
  }

  @override
  Future<void> register(RegistrationRequest request) {
    return _guard(
      () => datasource.register(
        email: request.email,
        password: request.password,
        firstname: request.firstname,
        lastname: request.lastname,
        acceptedLegalVersions: {
          for (final document in request.acceptedDocuments)
            document.key: document.version,
        },
      ),
    );
  }

  @override
  Future<void> verifyEmail(String token) async {
    final data = await _guard(
      () => datasource.verifyEmail(token),
      onBadRequest: AuthFailureKind.invalidLink,
    );
    await _openSession(data);
  }

  @override
  Future<void> resendVerificationEmail(String email) =>
      _guard(() => datasource.resendVerificationEmail(email));

  @override
  Future<void> requestPasswordReset(String email) =>
      _guard(() => datasource.requestPasswordReset(email));

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) {
    return _guard(
      () => datasource.resetPassword(token: token, password: password),
      onBadRequest: AuthFailureKind.invalidLink,
    );
  }

  @override
  Future<Customer> getCurrentCustomer() async {
    final data = await _guard(
      datasource.getCurrentCustomer,
      onUnauthorized: AuthFailureKind.sessionExpired,
    );
    return CustomerDto.fromJson(data).toDomain();
  }

  @override
  Future<List<LegalDocument>> getLegalDocuments() async {
    final data = await _guard(datasource.getLegalDocuments);
    return data.map((e) => LegalDocumentDto.fromJson(e).toDomain()).toList();
  }

  @override
  Future<void> logout() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    await tokenStorage.clearTokens();
    if (refreshToken == null) return;
    // Best effort: the device forgets the session even offline, the server
    // drops the refresh token when it can (the JWT dies within 15 minutes).
    unawaited(datasource.logout(refreshToken).catchError((Object _) {}));
  }

  Future<void> _openSession(Map<String, dynamic> data) async {
    final AuthTokens tokens;
    try {
      tokens = AuthTokens.fromJson(data);
    } on FormatException {
      throw const AuthFailure(AuthFailureKind.server);
    }
    await tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }

  Future<T> _guard<T>(
    Future<T> Function() call, {
    AuthFailureKind onUnauthorized = AuthFailureKind.unknown,
    AuthFailureKind onBadRequest = AuthFailureKind.unknown,
  }) async {
    try {
      return await call();
    } on ApiException catch (e) {
      throw mapApiException(
        e,
        onUnauthorized: onUnauthorized,
        onBadRequest: onBadRequest,
      );
    }
  }

  static AuthFailure mapApiException(
    ApiException e, {
    AuthFailureKind onUnauthorized = AuthFailureKind.unknown,
    AuthFailureKind onBadRequest = AuthFailureKind.unknown,
  }) {
    if (e.isNetworkError) return const AuthFailure(AuthFailureKind.network);
    if (e.isTooManyRequests) {
      return AuthFailure(
        AuthFailureKind.tooManyAttempts,
        retryAfter: e.retryAfter,
      );
    }
    if (e.isUnprocessable) {
      final fieldErrors = <String, String>{};
      for (final violation in e.violations) {
        // Several rules may fail on one field: the first is enough to fix it.
        fieldErrors.putIfAbsent(
          violation.propertyPath,
          () => violation.message,
        );
      }
      return AuthFailure(
        AuthFailureKind.validation,
        fieldErrors: fieldErrors,
        message: e.message,
      );
    }
    if (e.isUnauthorized) {
      return AuthFailure(onUnauthorized, message: e.message);
    }
    if (e.isBadRequest) return AuthFailure(onBadRequest, message: e.message);
    if (e.isServerError) return const AuthFailure(AuthFailureKind.server);
    return AuthFailure(AuthFailureKind.unknown, message: e.message);
  }
}
