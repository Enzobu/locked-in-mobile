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

  group('ApiException 422 violations', () {
    const unprocessable = ApiException(
      message: 'email: This value is not a valid email address.',
      statusCode: 422,
      data: {
        'detail': 'email: This value is not a valid email address.',
        'violations': [
          {
            'propertyPath': 'email',
            'message': 'This value is not a valid email address.',
            'code': 'bd79c0ab-ddba-46cc-a703-a7a4b08de310',
          },
          {
            'propertyPath': 'email',
            'message': 'Second message ignored.',
            'code': 'other',
          },
          {
            'propertyPath': '',
            'message': 'Business rule.',
            'code': 'invalid_legal_acceptance',
          },
        ],
      },
    );

    test('maps each property path to its first message', () {
      expect(unprocessable.fieldErrors, {
        'email': 'This value is not a valid email address.',
        '': 'Business rule.',
      });
    });

    test('exposes the violation codes and detail', () {
      expect(
        unprocessable.violationCodes,
        contains('invalid_legal_acceptance'),
      );
      expect(unprocessable.detail, startsWith('email:'));
      expect(unprocessable.isUnprocessable, isTrue);
    });

    test('returns no field errors without violations', () {
      const conflict = ApiException(
        message: 'Conflict',
        statusCode: 409,
        data: {'detail': 'Email already used.'},
      );
      expect(conflict.fieldErrors, isEmpty);
      expect(conflict.violationCodes, isEmpty);
      expect(conflict.isConflict, isTrue);
      expect(const ApiException(message: 'x').fieldErrors, isEmpty);
    });

    test('flags rate limiting', () {
      const limited = ApiException(message: 'Too many', statusCode: 429);
      expect(limited.isTooManyRequests, isTrue);
    });
  });
}
