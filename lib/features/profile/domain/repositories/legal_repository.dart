import '../../../../core/models/legal_document.dart';
import '../models/legal_acceptance.dart';

abstract class LegalRepository {
  /// Documents in force (public endpoint).
  Future<List<LegalDocument>> getDocuments();

  Future<LegalAcceptances> getAcceptances();

  /// Accepts the versions the app displayed; they must be the ones in force.
  Future<LegalAcceptances> accept(List<LegalDocument> documents);
}
