import 'dart:convert';

import '../../../../core/dtos/customer_dto.dart';
import '../../../../core/models/customer.dart';
import '../../domain/models/profile_update.dart';
import '../../domain/models/session_tokens.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_datasource.dart';

class ApiProfileRepository implements ProfileRepository {
  const ApiProfileRepository({required this.datasource});

  final ProfileDatasource datasource;

  @override
  Future<Customer> getProfile() async {
    final data = await datasource.getProfile();
    return CustomerDto.fromJson(data).toDomain();
  }

  @override
  Future<Customer> updateProfile(ProfileUpdate update) async {
    final data = await datasource.updateProfile({
      'firstname': ?update.firstname,
      'lastname': ?update.lastname,
      'phone': ?update.phone,
      'email': ?update.email,
      'currentPassword': ?update.currentPassword,
    });
    return CustomerDto.fromJson(data).toDomain();
  }

  @override
  Future<SessionTokens> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await datasource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return _tokensFrom(data);
  }

  @override
  Future<SessionTokens> confirmEmailChange(String token) async {
    return _tokensFrom(await datasource.confirmEmailChange(token));
  }

  @override
  Future<void> deleteAccount({required String password}) {
    return datasource.deleteAccount(password: password);
  }

  @override
  Future<String> exportPersonalData() async {
    final data = await datasource.exportPersonalData();
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  SessionTokens _tokensFrom(Map<String, dynamic> data) => SessionTokens(
    token: data['token'] as String,
    refreshToken: data['refreshToken'] as String,
  );
}
