import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug log of the HTTP traffic that never prints a secret: the
/// `Authorization` header, passwords and tokens are masked.
///
/// Only added in debug builds (see `DioClient`): release builds log nothing.
class RedactingLogInterceptor extends Interceptor {
  RedactingLogInterceptor({void Function(String message)? logPrint})
    : _log = logPrint ?? debugPrint;

  static const mask = '***';

  static const _sensitiveHeaders = {'authorization', 'cookie', 'set-cookie'};

  static const _sensitiveKeys = {
    'password',
    'currentpassword',
    'newpassword',
    'plainpassword',
    'token',
    'refreshtoken',
    'clientsecret',
  };

  final void Function(String message) _log;

  /// Copy of [value] where every sensitive field is replaced by [mask].
  static Object? redact(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key: _sensitiveKeys.contains(entry.key.toString().toLowerCase())
              ? mask
              : redact(entry.value),
      };
    }
    if (value is List) return [for (final item in value) redact(item)];
    return value;
  }

  static Map<String, Object?> redactHeaders(Map<String, dynamic> headers) => {
    for (final entry in headers.entries)
      entry.key: _sensitiveHeaders.contains(entry.key.toLowerCase())
          ? mask
          : entry.value,
  };

  static String redactUri(Uri uri) {
    if (uri.queryParameters.isEmpty) return uri.toString();
    return uri
        .replace(
          queryParameters: {
            for (final entry in uri.queryParameters.entries)
              entry.key: _sensitiveKeys.contains(entry.key.toLowerCase())
                  ? mask
                  : entry.value,
          },
        )
        .toString();
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log('→ ${options.method} ${redactUri(options.uri)}');
    _log('  headers: ${redactHeaders(options.headers)}');
    if (options.data != null) _log('  body: ${redact(options.data)}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(
      '← ${response.statusCode} ${response.requestOptions.method} '
      '${redactUri(response.requestOptions.uri)}',
    );
    if (response.data != null) _log('  body: ${redact(response.data)}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(
      '✗ ${err.response?.statusCode ?? err.type.name} '
      '${err.requestOptions.method} ${redactUri(err.requestOptions.uri)}',
    );
    final data = err.response?.data;
    if (data != null) _log('  body: ${redact(data)}');
    handler.next(err);
  }
}
