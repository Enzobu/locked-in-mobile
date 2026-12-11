/// Why an auth request failed, independently of HTTP.
enum AuthFailureKind {
  /// Wrong email or password, or an address not confirmed yet: the API
  /// answers both the same way so as not to reveal which accounts exist.
  invalidCredentials,

  /// The emailed link is invalid, expired or already used.
  invalidLink,

  /// The session is no longer valid: log in again.
  sessionExpired,

  /// Some fields were refused (see [AuthFailure.fieldErrors]).
  validation,

  tooManyAttempts,
  network,
  server,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(
    this.kind, {
    this.fieldErrors = const {},
    this.message,
    this.retryAfter,
  });

  final AuthFailureKind kind;

  /// Messages of the API by field (`email`, `password`…), already in the
  /// language of the app.
  final Map<String, String> fieldErrors;

  /// Message of the API when no field is concerned.
  final String? message;

  final Duration? retryAfter;

  @override
  String toString() => 'AuthFailure($kind, $fieldErrors, $message)';
}
