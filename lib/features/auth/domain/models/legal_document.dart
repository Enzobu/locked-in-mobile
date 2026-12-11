enum LegalDocumentType { termsOfService, termsOfSale, privacyPolicy, other }

/// A legal document in force, that registration must accept by version.
class LegalDocument {
  const LegalDocument({
    required this.key,
    required this.version,
    required this.url,
  });

  /// Identifier of the API (`terms_of_service`…), sent back on registration.
  final String key;
  final String version;
  final String url;

  LegalDocumentType get type => switch (key) {
    'terms_of_service' => LegalDocumentType.termsOfService,
    'terms_of_sale' => LegalDocumentType.termsOfSale,
    'privacy_policy' => LegalDocumentType.privacyPolicy,
    _ => LegalDocumentType.other,
  };

  @override
  bool operator ==(Object other) =>
      other is LegalDocument &&
      other.key == key &&
      other.version == version &&
      other.url == url;

  @override
  int get hashCode => Object.hash(key, version, url);
}
