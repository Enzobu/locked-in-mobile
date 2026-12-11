import '../models/update_policy.dart';

abstract class UpdatePolicyRepository {
  /// Policy of [platform] (`android`, `ios`), or null when no policy is
  /// published. Throws when the remote configuration cannot be read.
  Future<UpdatePolicy?> fetchPolicy(String platform);
}
