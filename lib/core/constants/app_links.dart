import '../models/legal_document.dart';

/// Public web pages and contacts of Locked In.
///
/// The legal documents in force come from `GET /api/legal/documents` (their
/// URL is set by the backend, `LEGAL_DOCUMENTS_BASE_URL`); the URLs below are
/// the fallback used offline or before the call answers. Every base can be
/// overridden at build time with `--dart-define`.
class AppLinks {
  AppLinks._();

  static const websiteBaseUrl = String.fromEnvironment(
    'WEBSITE_BASE_URL',
    defaultValue: 'https://lockedin.enzo-palermo.com',
  );

  static const supportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: 'support@lockedin.enzo-palermo.com',
  );

  static const legalBaseUrl = '$websiteBaseUrl/legal';

  /// Mentions légales: not versioned nor accepted, so not served by the API.
  static const legalNoticeUrl = '$legalBaseUrl/legal-notice';

  static const helpCenterUrl = '$websiteBaseUrl/help';

  /// Web page to request the deletion of an account without the app
  /// (required by the Google Play data safety form).
  static const accountDeletionUrl = '$websiteBaseUrl/account-deletion';

  static String fallbackLegalUrl(LegalDocumentType type) => switch (type) {
    LegalDocumentType.termsOfService => '$legalBaseUrl/terms-of-service',
    LegalDocumentType.termsOfSale => '$legalBaseUrl/terms-of-sale',
    LegalDocumentType.privacyPolicy => '$legalBaseUrl/privacy-policy',
  };
}
