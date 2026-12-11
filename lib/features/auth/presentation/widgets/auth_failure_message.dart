import '../../../../l10n/app_localizations.dart';
import '../../domain/models/auth_failure.dart';

/// Message of a failure for a banner. Field errors are shown on their field.
String authFailureMessage(AppLocalizations l10n, AuthFailure failure) {
  return switch (failure.kind) {
    AuthFailureKind.invalidCredentials => l10n.invalidCredentials,
    AuthFailureKind.invalidLink => l10n.linkInvalidTitle,
    AuthFailureKind.sessionExpired => l10n.sessionExpired,
    AuthFailureKind.tooManyAttempts => l10n.authTooManyAttempts,
    AuthFailureKind.network => l10n.authNetworkError,
    AuthFailureKind.server => l10n.authServerError,
    AuthFailureKind.validation => l10n.authValidationError,
    AuthFailureKind.unknown => l10n.authUnknownError,
  };
}

/// Whether a banner is needed besides the field errors.
bool needsBanner(AuthFailure failure, Set<String> displayedFields) {
  if (failure.kind != AuthFailureKind.validation) return true;
  return failure.fieldErrors.keys.any((f) => !displayedFields.contains(f));
}
