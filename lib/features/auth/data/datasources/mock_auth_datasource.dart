import '../../../../core/mock/mock_data.dart';
import '../../../../core/network/api_exception.dart';
import 'auth_datasource.dart';

/// Offline stand-in for [AuthDatasource], with the same answers as the API.
///
/// Any password of 8 characters or more logs in the mock customer; the
/// emailed tokens are `valid-token`, anything else is an invalid link.
class MockAuthDatasource implements AuthDatasource {
  MockAuthDatasource({this.latency = const Duration(milliseconds: 300)});

  static const validEmailToken = 'valid-token';

  final Duration latency;
  bool _isLoggedIn = false;

  Map<String, dynamic> _session() => {
    'token': 'mock-jwt-${DateTime.now().microsecondsSinceEpoch}',
    'refreshToken': 'mock-refresh-${DateTime.now().microsecondsSinceEpoch}',
  };

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    await Future<void>.delayed(latency);
    if (email.isEmpty || password.length < 8) {
      throw const ApiException(
        statusCode: 401,
        message: 'Invalid credentials.',
      );
    }
    _isLoggedIn = true;
    return _session();
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String firstname,
    required String lastname,
    required Map<String, String> acceptedLegalVersions,
  }) async {
    await Future<void>.delayed(latency);
  }

  @override
  Future<Map<String, dynamic>> verifyEmail(String token) async {
    await Future<void>.delayed(latency);
    if (token != validEmailToken) {
      throw const ApiException(
        statusCode: 400,
        message: 'This link is invalid or has expired.',
      );
    }
    _isLoggedIn = true;
    return _session();
  }

  @override
  Future<void> resendVerificationEmail(String email) =>
      Future<void>.delayed(latency);

  @override
  Future<void> requestPasswordReset(String email) =>
      Future<void>.delayed(latency);

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (token != validEmailToken) {
      throw const ApiException(
        statusCode: 400,
        message: 'This link is invalid or has expired.',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> getCurrentCustomer() async {
    await Future<void>.delayed(latency);
    if (!_isLoggedIn) {
      throw const ApiException(statusCode: 401, message: 'Not authenticated');
    }
    return MockData.currentCustomer;
  }

  @override
  Future<List<Map<String, dynamic>>> getLegalDocuments() async {
    await Future<void>.delayed(latency);
    return const [
      {
        'document': 'terms_of_service',
        'version': '2026-12-11',
        'url': 'https://example.com/legal/terms-of-service',
      },
      {
        'document': 'terms_of_sale',
        'version': '2026-12-11',
        'url': 'https://example.com/legal/terms-of-sale',
      },
      {
        'document': 'privacy_policy',
        'version': '2026-12-11',
        'url': 'https://example.com/legal/privacy-policy',
      },
    ];
  }

  @override
  Future<void> logout(String refreshToken) async {
    await Future<void>.delayed(latency);
    _isLoggedIn = false;
  }
}
