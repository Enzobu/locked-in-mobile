import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';

void main() {
  group('ApiException', () {
    test('isUnauthorized returns true for 401', () {
      const exception = ApiException(message: 'Unauthorized', statusCode: 401);
      expect(exception.isUnauthorized, isTrue);
      expect(exception.isForbidden, isFalse);
    });

    test('isForbidden returns true for 403', () {
      const exception = ApiException(message: 'Forbidden', statusCode: 403);
      expect(exception.isForbidden, isTrue);
    });

    test('isNotFound returns true for 404', () {
      const exception = ApiException(message: 'Not found', statusCode: 404);
      expect(exception.isNotFound, isTrue);
    });

    test('isServerError returns true for 500+', () {
      const exception = ApiException(message: 'Server error', statusCode: 500);
      expect(exception.isServerError, isTrue);
    });

    test('toString includes status code and message', () {
      const exception = ApiException(message: 'Not found', statusCode: 404);
      expect(exception.toString(), 'ApiException(404): Not found');
    });
  });

  group('ApiException.fromDioException', () {
    test('handles connection timeout', () {
      final dioError = DioException(
        type: DioExceptionType.connectionTimeout,
        requestOptions: RequestOptions(path: '/test'),
      );
      final exception = ApiException.fromDioException(dioError);
      expect(exception.message, 'Connection timeout');
    });

    test('handles connection error', () {
      final dioError = DioException(
        type: DioExceptionType.connectionError,
        requestOptions: RequestOptions(path: '/test'),
      );
      final exception = ApiException.fromDioException(dioError);
      expect(exception.message, 'No internet connection');
    });

    test('handles bad response with message in body', () {
      final dioError = DioException(
        type: DioExceptionType.badResponse,
        response: Response(
          statusCode: 422,
          data: {'message': 'Validation failed'},
          requestOptions: RequestOptions(path: '/test'),
        ),
        requestOptions: RequestOptions(path: '/test'),
      );
      final exception = ApiException.fromDioException(dioError);
      expect(exception.message, 'Validation failed');
      expect(exception.statusCode, 422);
    });

    test('handles bad response with error key', () {
      final dioError = DioException(
        type: DioExceptionType.badResponse,
        response: Response(
          statusCode: 400,
          data: {'error': 'Bad request'},
          requestOptions: RequestOptions(path: '/test'),
        ),
        requestOptions: RequestOptions(path: '/test'),
      );
      final exception = ApiException.fromDioException(dioError);
      expect(exception.message, 'Bad request');
    });

    test('handles cancelled request', () {
      final dioError = DioException(
        type: DioExceptionType.cancel,
        requestOptions: RequestOptions(path: '/test'),
      );
      final exception = ApiException.fromDioException(dioError);
      expect(exception.message, 'Request cancelled');
    });
  });

  group('ApiException - API contract', () {
    DioException badResponse(
      int status,
      Object? data, {
      Map<String, List<String>> headers = const {},
    }) {
      final options = RequestOptions(path: '/test');
      return DioException(
        type: DioExceptionType.badResponse,
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: status,
          data: data,
          headers: Headers.fromMap(headers),
        ),
      );
    }

    test('parses the violations of a 422', () {
      final exception = ApiException.fromDioException(
        badResponse(422, {
          'detail': 'email: invalid',
          'violations': [
            {'propertyPath': 'email', 'message': 'invalid', 'code': 'c1'},
            {'propertyPath': 'password', 'message': 'too short'},
          ],
        }),
      );

      expect(exception.isUnprocessable, isTrue);
      expect(exception.message, 'email: invalid');
      expect(exception.violations, const [
        ApiViolation(propertyPath: 'email', message: 'invalid', code: 'c1'),
        ApiViolation(propertyPath: 'password', message: 'too short'),
      ]);
    });

    test('has no violations outside a 422', () {
      expect(const ApiException(message: 'x').violations, isEmpty);
    });

    test('reads Retry-After of a 429', () {
      final exception = ApiException.fromDioException(
        badResponse(
          429,
          {'detail': 'slow down'},
          headers: {
            'retry-after': ['120'],
          },
        ),
      );

      expect(exception.isTooManyRequests, isTrue);
      expect(exception.retryAfter, const Duration(seconds: 120));
    });

    test('flags network errors', () {
      final exception = ApiException.fromDioException(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/x'),
          reason: 'offline',
        ),
      );

      expect(exception.isNetworkError, isTrue);
      expect(exception.statusCode, isNull);
    });
  });
}
