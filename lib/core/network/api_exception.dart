import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.data});

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        return const ApiException(message: 'No internet connection');
      case DioExceptionType.badResponse:
        final statusCode = response?.statusCode;
        final data = response?.data;
        final message = _extractMessage(data) ?? 'Server error';
        return ApiException(
          message: message,
          statusCode: statusCode,
          data: data,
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

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isUnprocessable => statusCode == 422;
  bool get isTooManyRequests => statusCode == 429;
  bool get isServerError => statusCode != null && statusCode! >= 500;

  /// `detail` of an RFC 7807 problem body, if any.
  String? get detail {
    final body = data;
    return body is Map<String, dynamic> ? body['detail'] as String? : null;
  }

  /// Field errors of a 422: `violations[].propertyPath` to its `message`
  /// (backend #141). A business rule violation has an empty path and is
  /// keyed by `''`. Only the first message of each field is kept.
  Map<String, String> get fieldErrors {
    final body = data;
    if (body is! Map<String, dynamic>) return const {};
    final violations = body['violations'];
    if (violations is! List) return const {};

    final errors = <String, String>{};
    for (final violation in violations) {
      if (violation is! Map) continue;
      final path = violation['propertyPath'];
      final message = violation['message'];
      if (path is String && message is String) {
        errors.putIfAbsent(path, () => message);
      }
    }
    return errors;
  }

  /// `code` of each 422 violation (e.g. `invalid_legal_acceptance`).
  List<String> get violationCodes {
    final body = data;
    if (body is! Map<String, dynamic>) return const [];
    final violations = body['violations'];
    if (violations is! List) return const [];
    return [
      for (final violation in violations)
        if (violation is Map && violation['code'] is String)
          violation['code'] as String,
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

  @override
  String toString() => 'ApiException($statusCode): $message';
}
