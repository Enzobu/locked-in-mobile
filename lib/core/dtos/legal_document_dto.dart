import '../models/legal_document.dart';

class LegalDocumentDto {
  const LegalDocumentDto({
    required this.document,
    required this.version,
    required this.url,
  });

  factory LegalDocumentDto.fromJson(Map<String, dynamic> json) {
    return LegalDocumentDto(
      document: json['document'] as String,
      version: json['version'] as String,
      url: json['url'] as String,
    );
  }

  final String document;
  final String version;
  final String url;

  /// Null for a document type this version of the app does not know.
  LegalDocument? toDomain() {
    final type = LegalDocumentType.fromApi(document);
    if (type == null) return null;
    return LegalDocument(type: type, version: version, url: url);
  }

  /// Parses `GET /api/legal/documents` (plain JSON list or Hydra collection).
  static List<LegalDocument> listFromJson(dynamic data) {
    final items = data is Map<String, dynamic>
        ? (data['hydra:member'] ?? data['member']) as List<dynamic>? ?? []
        : data as List<dynamic>;
    return items
        .map((e) => LegalDocumentDto.fromJson(e as Map<String, dynamic>))
        .map((dto) => dto.toDomain())
        .whereType<LegalDocument>()
        .toList();
  }
}
