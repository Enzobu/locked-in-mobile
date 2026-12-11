import 'package:dio/dio.dart';

/// One field error of a 422 response (`violations` of API Platform).
class ApiViolation {
  const ApiViolation({
    required this.propertyPath,
    required this.message,
    this.code,
  });

  final String propertyPath;
  final String message;
  final String? code;

  @override
  bool operator ==(Object other) =>
      other is ApiViolation &&
      other.propertyPath == propertyPath &&
      other.message == message &&
      other.code == code;

  @override
  int get hashCode => Object.hash(propertyPath, message, code);
}

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
    this.isNetworkError = false,
    this.retryAfter,
  });

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Connection timeout',
          isNetworkError: true,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No internet connection',
          isNetworkError: true,
        );
      case DioExceptionType.badResponse:
        final statusCode = response?.statusCode;
        final data = response?.data;
        final message = _extractMessage(data) ?? 'Server error';
        return ApiException(
          message: message,
          statusCode: statusCode,
          data: data,
          retryAfter: _parseRetryAfter(response?.headers.value('retry-after')),
        );
      case DioExceptionType.cancel:
        return const ApiException(message: 'Request cancelled');
      default:
        return ApiException(message: error.message ?? 'Unknown error');
    }
  }

  final String message;
  final int? statusCode;
  final dynamic data;

  /// True when the server could not be reached (offline, timeout): the
  /// request may well succeed later, nothing says the session is invalid.
  final bool isNetworkError;

  /// `Retry-After` of a 429, when the server sent one.
  final Duration? retryAfter;

  bool get isBadRequest => statusCode == 400;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isUnprocessable => statusCode == 422;
  bool get isTooManyRequests => statusCode == 429;
  bool get isServerError => statusCode != null && statusCode! >= 500;

  /// Field errors of a 422 (`violations`), empty otherwise.
  List<ApiViolation> get violations {
    final raw = data is Map ? (data as Map)['violations'] : null;
    if (raw is! List) return const [];
    return [
      for (final v in raw)
        if (v is Map)
          ApiViolation(
            propertyPath: v['propertyPath'] as String? ?? '',
            message: v['message'] as String? ?? '',
            code: v['code'] as String?,
          ),
    ];
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] as String? ??
          data['error'] as String? ??
          data['detail'] as String?;
    }
    return null;
  }

  static Duration? _parseRetryAfter(String? value) {
    final seconds = value == null ? null : int.tryParse(value.trim());
    return seconds == null ? null : Duration(seconds: seconds);
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
