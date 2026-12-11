import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/features/auth/data/datasources/auth_datasource.dart';

/// Scriptable [AuthDatasource] for the auth tests.
class FakeAuthDatasource implements AuthDatasource {
  Map<String, dynamic>? loginResponse;
  ApiException? loginError;
  ApiException? registerError;
  ApiException? verifyError;
  ApiException? resetError;
  ApiException? customerError;
  ApiException? logoutError;
  ApiException? emailError;

  final List<String> verifiedTokens = [];
  final List<String> revokedRefreshTokens = [];
  final List<String> resetRequests = [];
  final List<String> resendRequests = [];
  Map<String, String>? registeredVersions;
  int customerCalls = 0;

  static Map<String, dynamic> customerJson({int id = 1, String? email}) => {
    'id': id,
    'email': email ?? 'customer$id@test.com',
    'pendingEmail': null,
    'firstname': 'Test',
    'lastname': 'User',
    'birthDate': null,
    'phone': null,
    'locale': 'fr',
    'roles': ['ROLE_CUSTOMER'],
    'createdAt': '2026-12-10T16:08:38+00:00',
    'updatedAt': '2026-12-10T16:08:38+00:00',
    'addresses': <Map<String, dynamic>>[],
  };

  Map<String, dynamic> customer = customerJson();

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    if (loginError != null) throw loginError!;
    return loginResponse ??
        {'token': 'jwt-$email', 'refreshToken': 'refresh-$email'};
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String firstname,
    required String lastname,
    required Map<String, String> acceptedLegalVersions,
  }) async {
    if (registerError != null) throw registerError!;
    registeredVersions = acceptedLegalVersions;
  }

  @override
  Future<Map<String, dynamic>> verifyEmail(String token) async {
    verifiedTokens.add(token);
    if (verifyError != null) throw verifyError!;
    return {'token': 'jwt-verified', 'refreshToken': 'refresh-verified'};
  }

  @override
  Future<void> resendVerificationEmail(String email) async {
    if (emailError != null) throw emailError!;
    resendRequests.add(email);
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    if (emailError != null) throw emailError!;
    resetRequests.add(email);
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    if (resetError != null) throw resetError!;
  }

  @override
  Future<Map<String, dynamic>> getCurrentCustomer() async {
    customerCalls++;
    if (customerError != null) throw customerError!;
    return customer;
  }

  @override
  Future<List<Map<String, dynamic>>> getLegalDocuments() async => [
    {'document': 'terms_of_service', 'version': 'v1', 'url': 'https://x/tos'},
    {'document': 'terms_of_sale', 'version': 'v1', 'url': 'https://x/tsale'},
    {'document': 'privacy_policy', 'version': 'v1', 'url': 'https://x/pp'},
  ];

  @override
  Future<void> logout(String refreshToken) async {
    if (logoutError != null) throw logoutError!;
    revokedRefreshTokens.add(refreshToken);
  }
}
