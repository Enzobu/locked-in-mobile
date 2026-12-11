import '../../../../core/network/dio_client.dart';

abstract class LegalDatasource {
  Future<dynamic> getDocuments();

  Future<Map<String, dynamic>> getAcceptances();

  Future<Map<String, dynamic>> accept(Map<String, String> acceptedVersions);
}

class ApiLegalDatasource implements LegalDatasource {
  const ApiLegalDatasource({required this.dioClient});

  final DioClient dioClient;

  static const _documentsPath = '/api/legal/documents';
  static const _acceptancesPath = '/api/customers/me/legal-acceptances';

  @override
  Future<dynamic> getDocuments() async {
    final response = await dioClient.get<dynamic>(_documentsPath);
    return response.data;
  }

  @override
  Future<Map<String, dynamic>> getAcceptances() async {
    final response = await dioClient.get<Map<String, dynamic>>(
      _acceptancesPath,
    );
    return response.data!;
  }

  @override
  Future<Map<String, dynamic>> accept(
    Map<String, String> acceptedVersions,
  ) async {
    final response = await dioClient.post<Map<String, dynamic>>(
      _acceptancesPath,
      data: {'acceptedVersions': acceptedVersions},
    );
    return response.data!;
  }
}
