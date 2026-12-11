/// Paths of the auth screens.
abstract final class AuthRoutes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const checkEmail = '/check-email';

  /// Opened from the emailed links `lockedin://app/verify-email?token=…` and
  /// `lockedin://app/reset-password?token=…`.
  static const verifyEmail = '/verify-email';
  static const resetPassword = '/reset-password';

  /// Only without a session: an authenticated user is sent home.
  static const guestOnly = {login, register, forgotPassword, checkEmail};

  /// Opened from an email whatever the session: never redirected.
  static const fromEmailLink = {verifyEmail, resetPassword};

  static const tokenParam = 'token';
  static const emailParam = 'email';

  static String checkEmailFor(String? email) => Uri(
    path: checkEmail,
    queryParameters: email == null || email.isEmpty
        ? null
        : {emailParam: email},
  ).toString();
}
