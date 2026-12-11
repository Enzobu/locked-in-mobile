import '../../../../core/models/legal_document.dart';
import '../../../../core/utils/json_helpers.dart';
import '../../domain/models/legal_acceptance.dart';

/// Response of `GET`/`POST /api/customers/me/legal-acceptances`.
class LegalAcceptancesDto {
  const LegalAcceptancesDto._();

  static LegalAcceptances fromJson(Map<String, dynamic> json) {
    final documents = <LegalDocumentStatus>[];
    for (final item in json['documents'] as List<dynamic>? ?? const []) {
      final map = item as Map<String, dynamic>;
      final type = LegalDocumentType.fromApi(map['document'] as String?);
      if (type == null) continue;
      documents.add(
        LegalDocumentStatus(
          document: LegalDocument(
            type: type,
            version: map['currentVersion'] as String,
            url: map['url'] as String,
          ),
          acceptedVersion: map['acceptedVersion'] as String?,
          acceptedAt: JsonHelpers.parseDateTimeOrNull(map, 'acceptedAt'),
          upToDate: map['upToDate'] as bool? ?? false,
        ),
      );
    }
    return LegalAcceptances(
      upToDate: json['upToDate'] as bool? ?? false,
      documents: documents,
    );
  }
}
