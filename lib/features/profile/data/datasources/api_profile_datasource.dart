import '../../../../core/network/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import 'profile_datasource.dart';

class ApiProfileDatasource implements ProfileDatasource {
  const ApiProfileDatasource({required this.dioClient});

  final DioClient dioClient;

  static const _updateProfilePath = '/api/customers';
  static const _passwordPath = '/api/customers/me/password';
  static const _confirmEmailPath = '/api/customers/me/email/confirm';
  static const _exportPath = '/api/customers/me/export';

  @override
  Future<Map<String, dynamic>> getProfile() async {
    final response = await dioClient.get<Map<String, dynamic>>(
      ApiConstants.customerMe,
    );
    return response.data!;
  }

  @override
  Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> changes,
  ) async {
    // DioClient.patch sends application/merge-patch+json, accepted here.
    final response = await dioClient.patch<Map<String, dynamic>>(
      _updateProfilePath,
      data: changes,
    );
    return response.data!;
  }

  @override
  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await dioClient.post<Map<String, dynamic>>(
      _passwordPath,
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
    return response.data!;
  }

  @override
  Future<Map<String, dynamic>> confirmEmailChange(String token) async {
    final response = await dioClient.post<Map<String, dynamic>>(
      _confirmEmailPath,
      data: {'token': token},
    );
    return response.data!;
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    await dioClient.delete<void>(
      ApiConstants.customerMe,
      data: {'password': password},
    );
  }

  @override
  Future<Map<String, dynamic>> exportPersonalData() async {
    final response = await dioClient.get<Map<String, dynamic>>(_exportPath);
    return response.data!;
  }
}
