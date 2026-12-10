import '../../domain/models/update_policy.dart';
import '../../domain/repositories/update_policy_repository.dart';
import '../datasources/remote_config_datasource.dart';
import '../dtos/update_policy_dto.dart';

class UpdatePolicyRepositoryImpl implements UpdatePolicyRepository {
  const UpdatePolicyRepositoryImpl({required this.datasource});

  final RemoteConfigDatasource datasource;

  @override
  Future<UpdatePolicy?> fetchPolicy(String platform) async {
    final json = await datasource.fetch();
    return UpdatePolicyDto.fromJson(json, platform)?.toDomain();
  }
}
