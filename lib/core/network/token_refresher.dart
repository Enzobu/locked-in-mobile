import 'package:dio/dio.dart';

import 'api_constants.dart';

/// A new session returned by the API: `{token, refreshToken}`.
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    final refreshToken = json['refreshToken'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Missing token');
    }
    if (refreshToken is! String || refreshToken.isEmpty) {
      throw const FormatException('Missing refreshToken');
    }
    return AuthTokens(accessToken: token, refreshToken: refreshToken);
  }

  final String accessToken;
  final String refreshToken;
}

/// Exchanges a refresh token for a new session (`POST /api/token/refresh`).
///
/// Uses its own [Dio], without the JWT interceptor, so a refused refresh
/// never triggers another refresh.
class TokenRefresher {
  TokenRefresher({required Dio dio}) : _dio = dio;

  final Dio _dio;

  /// Throws a [DioException]: a 401 means the refresh token is no longer
  /// valid (expired, already used, revoked) and the user must log in again.
  Future<AuthTokens> refresh(String refreshToken) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.tokenRefresh,
      data: {'refreshToken': refreshToken},
    );
    return AuthTokens.fromJson(response.data ?? const {});
  }
}
