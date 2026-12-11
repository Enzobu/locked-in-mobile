/// Paths of the profile screens, declared in `app/router.dart`.
abstract final class ProfileRoutes {
  static const edit = '/profile/edit';
  static const invoices = '/profile/invoices';
  static const deleteAccount = '/profile/delete-account';

  /// Legal documents and acceptance state; public (also before login).
  static const legal = '/legal';

  /// Help and contact; public (also before login).
  static const support = '/support';

  /// Target of the link emailed after an email change
  /// (`lockedin://app/confirm-email-change?token=…`).
  static const confirmEmailChange = '/confirm-email-change';

  static const reservationIdParam = 'reservationId';
  static const tokenParam = 'token';

  /// Screens reachable without a session.
  static const publicPaths = {legal, support};

  static String reservationInvoices(int reservationId) =>
      '$invoices?$reservationIdParam=$reservationId';
}
