import '../../../../core/models/customer.dart';
import '../models/profile_update.dart';
import '../models/session_tokens.dart';

abstract class ProfileRepository {
  Future<Customer> getProfile();

  /// Returns the updated profile; a requested email change shows up as
  /// [Customer.pendingEmail] until confirmed.
  Future<Customer> updateProfile(ProfileUpdate update);

  /// Revokes every session of the account and returns the new one.
  Future<SessionTokens> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Applies a pending email change from the emailed link token. Revokes
  /// every session of the account and returns the new one.
  Future<SessionTokens> confirmEmailChange(String token);

  /// Erases the account (anonymised on the server). Confirmed by password.
  Future<void> deleteAccount({required String password});

  /// Personal data export (GDPR portability), as pretty-printed JSON.
  Future<String> exportPersonalData();
}
