import '../../../../core/dtos/legal_document_dto.dart';
import '../../../../core/models/legal_document.dart';
import '../../domain/models/legal_acceptance.dart';
import '../../domain/repositories/legal_repository.dart';
import '../datasources/legal_datasource.dart';
import '../dtos/legal_acceptances_dto.dart';

class ApiLegalRepository implements LegalRepository {
  const ApiLegalRepository({required this.datasource});

  final LegalDatasource datasource;

  @override
  Future<List<LegalDocument>> getDocuments() async {
    return LegalDocumentDto.listFromJson(await datasource.getDocuments());
  }

  @override
  Future<LegalAcceptances> getAcceptances() async {
    return LegalAcceptancesDto.fromJson(await datasource.getAcceptances());
  }

  @override
  Future<LegalAcceptances> accept(List<LegalDocument> documents) async {
    final data = await datasource.accept(acceptedVersionsOf(documents));
    return LegalAcceptancesDto.fromJson(data);
  }
}
