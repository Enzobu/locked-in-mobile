import '../../../../core/models/customer.dart';
import '../models/legal_document.dart';
import '../models/registration_request.dart';

/// Every method throws an `AuthFailure` when the request fails.
abstract class AuthRepository {
  /// Whether a session is stored on the device.
  Future<bool> hasSession();

  /// Opens a session and stores it.
  Future<void> login(String email, String password);

  /// Creates the account. The API answers the same whether the address is new
  /// or not: the outcome is only told by email.
  Future<void> register(RegistrationRequest request);

  /// Confirms the address with the emailed token and opens a session.
  Future<void> verifyEmail(String token);

  Future<void> resendVerificationEmail(String email);

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({required String token, required String password});

  Future<Customer> getCurrentCustomer();

  Future<List<LegalDocument>> getLegalDocuments();

  /// Erases the session of the device and revokes it on the server when
  /// possible. Never fails.
  Future<void> logout();
}
