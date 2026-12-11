/// Legal documents the customer accepts (backend `LegalDocument` enum).
enum LegalDocumentType {
  termsOfService('terms_of_service'),
  termsOfSale('terms_of_sale'),
  privacyPolicy('privacy_policy');

  const LegalDocumentType(this.apiValue);

  final String apiValue;

  static LegalDocumentType? fromApi(String? value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}

/// A legal document in force: its version (publication date) and URL.
class LegalDocument {
  const LegalDocument({
    required this.type,
    required this.version,
    required this.url,
  });

  final LegalDocumentType type;
  final String version;
  final String url;

  @override
  bool operator ==(Object other) =>
      other is LegalDocument &&
      other.type == type &&
      other.version == version &&
      other.url == url;

  @override
  int get hashCode => Object.hash(type, version, url);
}

/// Versions to send as `acceptedVersions` (registration, new acceptance).
Map<String, String> acceptedVersionsOf(Iterable<LegalDocument> documents) => {
  for (final document in documents) document.type.apiValue: document.version,
};
