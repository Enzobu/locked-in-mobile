/// Rules of the API on the credentials (`PasswordPolicy` of the backend).
abstract final class CredentialsPolicy {
  static const passwordMinLength = 8;
  static const passwordMaxLength = 4096;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static bool isEmail(String value) => _email.hasMatch(value.trim());
}
