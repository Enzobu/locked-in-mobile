/// A new session returned after a password or email change: every previous
/// token of the account is revoked, so the app must switch to these.
class SessionTokens {
  const SessionTokens({required this.token, required this.refreshToken});

  final String token;
  final String refreshToken;
}
