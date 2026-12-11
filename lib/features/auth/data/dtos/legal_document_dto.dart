import '../../domain/models/legal_document.dart';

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

  LegalDocument toDomain() =>
      LegalDocument(key: document, version: version, url: url);
}
