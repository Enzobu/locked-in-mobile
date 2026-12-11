abstract class ProfileDatasource {
  /// `GET /api/customers/me`.
  Future<Map<String, dynamic>> getProfile();

  /// `PATCH /api/customers`: only the fields of [changes] are modified.
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> changes);

  /// `POST /api/customers/me/password`, returns `{token, refreshToken}`.
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// `POST /api/customers/me/email/confirm`, returns `{token, refreshToken}`.
  Future<Map<String, dynamic>> confirmEmailChange(String token);

  /// `DELETE /api/customers/me` with the current password.
  Future<void> deleteAccount({required String password});

  /// `GET /api/customers/me/export`.
  Future<Map<String, dynamic>> exportPersonalData();
}
