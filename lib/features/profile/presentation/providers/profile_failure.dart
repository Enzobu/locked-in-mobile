import '../../../../core/network/api_exception.dart';

/// What went wrong in an account operation, mapped to a localized message
/// by the screens.
enum ProfileFailure {
  /// 403: the current password is wrong.
  incorrectPassword,

  /// 409 on an email change: the address belongs to another account.
  emailTaken,

  /// 409 on an account deletion: a reservation or a payment is open.
  openReservation,

  /// 400 on an email confirmation: invalid, expired or already used link.
  invalidLink,

  /// 429: too many wrong passwords, retry later.
  tooManyAttempts,

  /// 503: a provider (Stripe) is unavailable, nothing was changed.
  serviceUnavailable,

  /// 422 with field errors.
  invalidFields,

  network,
  generic;

  /// [onConflict] is what a 409 means for the operation (email taken by
  /// default).
  static ProfileFailure fromError(
    Object error, {
    ProfileFailure onConflict = ProfileFailure.emailTaken,
  }) {
    if (error is! ApiException) return ProfileFailure.generic;
    if (error.statusCode == null) return ProfileFailure.network;
    return switch (error.statusCode) {
      400 => ProfileFailure.invalidLink,
      403 => ProfileFailure.incorrectPassword,
      409 => onConflict,
      422 => ProfileFailure.invalidFields,
      429 => ProfileFailure.tooManyAttempts,
      503 => ProfileFailure.serviceUnavailable,
      _ => ProfileFailure.generic,
    };
  }
}
