import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import 'auth_datasource.dart';

class ApiAuthDatasource implements AuthDatasource {
  const ApiAuthDatasource({required this.dioClient, this.languageCode});

  final DioClient dioClient;

  /// Language of the app: validation messages and emails are sent in it.
  final String Function()? languageCode;

  Options? get _localized {
    final code = languageCode?.call();
    return code == null ? null : Options(headers: {'Accept-Language': code});
  }

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await dioClient.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    return response.data ?? const {};
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String firstname,
    required String lastname,
    required Map<String, String> acceptedLegalVersions,
  }) async {
    final locale = languageCode?.call();
    await dioClient.post<dynamic>(
      ApiConstants.register,
      data: {
        'email': email,
        'password': password,
        'firstname': firstname,
        'lastname': lastname,
        'acceptedLegalVersions': acceptedLegalVersions,
        'locale': ?locale,
      },
      options: _localized,
    );
  }

  @override
  Future<Map<String, dynamic>> verifyEmail(String token) async {
    final response = await dioClient.post<Map<String, dynamic>>(
      ApiConstants.registerVerify,
      data: {'token': token},
      options: _localized,
    );
    return response.data ?? const {};
  }

  @override
  Future<void> resendVerificationEmail(String email) async {
    await dioClient.post<dynamic>(
      ApiConstants.registerResendVerification,
      data: {'email': email},
      options: _localized,
    );
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await dioClient.post<dynamic>(
      ApiConstants.passwordForgot,
      data: {'email': email},
      options: _localized,
    );
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await dioClient.post<dynamic>(
      ApiConstants.passwordReset,
      data: {'token': token, 'password': password},
      options: _localized,
    );
  }

  @override
  Future<Map<String, dynamic>> getCurrentCustomer() async {
    final response = await dioClient.get<Map<String, dynamic>>(
      ApiConstants.customerMe,
    );
    return response.data!;
  }

  @override
  Future<List<Map<String, dynamic>>> getLegalDocuments() async {
    final response = await dioClient.get<List<dynamic>>(
      ApiConstants.legalDocuments,
    );
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  @override
  Future<void> logout(String refreshToken) async {
    await dioClient.post<dynamic>(
      ApiConstants.logout,
      data: {'refreshToken': refreshToken},
    );
  }
}
