/// Raw calls of the auth API. Throws `ApiException`.
abstract class AuthDatasource {
  /// `{token, refreshToken}`.
  Future<Map<String, dynamic>> login(String email, String password);

  Future<void> register({
    required String email,
    required String password,
    required String firstname,
    required String lastname,
    required Map<String, String> acceptedLegalVersions,
  });

  /// `{token, refreshToken}`.
  Future<Map<String, dynamic>> verifyEmail(String token);

  Future<void> resendVerificationEmail(String email);

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({required String token, required String password});

  Future<Map<String, dynamic>> getCurrentCustomer();

  Future<List<Map<String, dynamic>>> getLegalDocuments();

  /// Revokes the refresh token on the server.
  Future<void> logout(String refreshToken);
}
