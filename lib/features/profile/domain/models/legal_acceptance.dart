import '../../../../core/models/legal_document.dart';

/// A legal document in force and the version the customer accepted.
class LegalDocumentStatus {
  const LegalDocumentStatus({
    required this.document,
    required this.upToDate,
    this.acceptedVersion,
    this.acceptedAt,
  });

  final LegalDocument document;
  final String? acceptedVersion;
  final DateTime? acceptedAt;
  final bool upToDate;
}

/// State of the customer's acceptances. When [upToDate] is false, the
/// backend refuses new bookings (403) until the new versions are accepted.
class LegalAcceptances {
  const LegalAcceptances({required this.upToDate, required this.documents});

  final bool upToDate;
  final List<LegalDocumentStatus> documents;

  List<LegalDocument> get currentDocuments =>
      documents.map((status) => status.document).toList();
}
