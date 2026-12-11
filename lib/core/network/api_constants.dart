class ApiConstants {
  ApiConstants._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api-lockedin.enzo-palermo.com',
  );

  static const stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue:
        'pk_test_51T7FfaRqlzFKHYHmkwJzz5BQ3Ji72OugXdqYzYAETKczgvmzCHA6S3TPAejacdO9NBUIqcfB7aHsH6LjL0762brd002p1Rayje',
  );

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 15);

  // Auth endpoints (public: no Authorization header, a 401 is never a
  // session expiry).
  static const login = '/api/login';
  static const register = '/api/register';
  static const registerVerify = '/api/register/verify';
  static const registerResendVerification = '/api/register/resend-verification';
  static const passwordForgot = '/api/password/forgot';
  static const passwordReset = '/api/password/reset';
  static const tokenRefresh = '/api/token/refresh';
  static const logout = '/api/logout';
  static const legalDocuments = '/api/legal/documents';

  static const publicPaths = {
    login,
    register,
    registerVerify,
    registerResendVerification,
    passwordForgot,
    passwordReset,
    tokenRefresh,
    logout,
    legalDocuments,
  };

  // Endpoints
  static const reservations = '/api/reservations';
  static String reservationById(int id) => '/api/reservations/$id';
  static String customerIri(int id) => '/api/customers/$id';
  static String lockerIri(int id) => '/api/lockers/$id';
  static String lockerById(int id) => '/api/lockers/$id';
  static String customerMe = '/api/customers/me';

  // Locker endpoints
  static String openLocker(int id) => '/api/locker/$id/open';

  // Payment endpoints
  static const paymentIntents = '/api/payments/intents';
  static String closeReservation(int id) => '/api/reservations/$id/close';
}
