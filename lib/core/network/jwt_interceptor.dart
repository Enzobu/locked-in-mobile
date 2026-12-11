import 'package:dio/dio.dart';

import 'api_constants.dart';
import 'token_refresher.dart';
import 'token_storage.dart';

/// Adds the JWT to authenticated requests and keeps the session alive.
///
/// On a 401 of an authenticated request, exchanges the refresh token for a
/// new session once (concurrent 401s share the same refresh), then replays
/// the request with the new JWT. When the refresh token is refused, erases the
/// tokens and calls [onSessionExpired]. A network error during the refresh
/// keeps the session: nothing says it is invalid.
///
/// Public endpoints ([ApiConstants.publicPaths]) never carry the JWT, and
/// their 401 (wrong password) is left untouched.
class JwtInterceptor extends Interceptor {
  JwtInterceptor({
    required this.tokenStorage,
    this.retryDio,
    this.refresher,
    this.onSessionExpired,
  });

  static const _usedTokenKey = 'jwt.usedToken';
  static const _retriedKey = 'jwt.retried';

  final TokenStorage tokenStorage;

  /// Dio that replays a request after a refresh (the one this interceptor is
  /// attached to). Without it or without [refresher], a 401 ends the session.
  final Dio? retryDio;
  final TokenRefresher? refresher;
  final void Function()? onSessionExpired;

  Future<String?>? _refreshInFlight;

  static bool isPublicPath(String path) {
    final uri = Uri.tryParse(path);
    return ApiConstants.publicPaths.contains(uri?.path ?? path);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (isPublicPath(options.path)) {
      options.headers.remove('Authorization');
      return handler.next(options);
    }
    final token = await tokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_usedTokenKey] = token;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final usedToken = options.extra[_usedTokenKey] as String?;
    if (err.response?.statusCode != 401 ||
        isPublicPath(options.path) ||
        usedToken == null) {
      return handler.next(err);
    }

    if (options.extra[_retriedKey] == true ||
        retryDio == null ||
        refresher == null) {
      // Even a fresh JWT is refused: the session is over.
      await _endSession();
      return handler.next(err);
    }

    final String? newToken;
    try {
      newToken = await _refreshAfter(usedToken);
    } on DioException catch (refreshError) {
      // Offline or server down while refreshing: keep the session.
      return handler.next(
        DioException(
          requestOptions: options,
          type: refreshError.type,
          error: refreshError.error,
          message: refreshError.message,
        ),
      );
    }
    if (newToken == null) return handler.next(err);

    options.extra[_retriedKey] = true;
    try {
      final response = await retryDio!.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// The JWT to replay with, or null when the session is over.
  Future<String?> _refreshAfter(String usedToken) async {
    final current = await tokenStorage.getAccessToken();
    if (current == null) return null;
    // Another request already refreshed the session.
    if (current != usedToken) return current;

    return _refreshInFlight ??= _refresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<String?> _refresh() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _endSession();
      return null;
    }
    try {
      final tokens = await refresher!.refresh(refreshToken);
      await tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens.accessToken;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500) {
        await _endSession();
        return null;
      }
      rethrow;
    } on FormatException {
      await _endSession();
      return null;
    }
  }

  Future<void> _endSession() async {
    // Only the first of several concurrent failures notifies.
    if (!await tokenStorage.hasTokens()) return;
    await tokenStorage.clearTokens();
    onSessionExpired?.call();
  }
}
