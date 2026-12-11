import '../../../../l10n/app_localizations.dart';
import '../../domain/models/credentials_policy.dart';

/// Form validators of the auth screens.
class AuthValidators {
  const AuthValidators(this.l10n);

  final AppLocalizations l10n;

  String? email(String? value) {
    if (value == null || value.trim().isEmpty) return l10n.emailRequired;
    if (!CredentialsPolicy.isEmail(value)) return l10n.emailInvalid;
    return null;
  }

  /// Only presence: an existing password may predate the current policy.
  String? existingPassword(String? value) {
    if (value == null || value.isEmpty) return l10n.passwordRequired;
    return null;
  }

  String? newPassword(String? value) {
    if (value == null || value.trim().isEmpty) return l10n.passwordRequired;
    if (value.length < CredentialsPolicy.passwordMinLength) {
      return l10n.passwordTooShort;
    }
    if (value.length > CredentialsPolicy.passwordMaxLength) {
      return l10n.passwordTooLong;
    }
    return null;
  }

  String? Function(String?) confirmation(String Function() password) {
    return (value) {
      if (value == null || value.isEmpty) return l10n.confirmPasswordRequired;
      if (value != password()) return l10n.passwordsDoNotMatch;
      return null;
    };
  }

  String? required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }
}
