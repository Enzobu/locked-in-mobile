import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_info/app_info.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/network/app_version_interceptor.dart';
import '../../data/datasources/remote_config_datasource.dart';
import '../../data/repositories/update_policy_repository_impl.dart';
import '../../domain/models/app_version.dart';
import '../../domain/models/update_policy.dart';
import '../../domain/models/update_status.dart';
import '../../domain/repositories/update_policy_repository.dart';

const _playStoreUrl = 'https://play.google.com/store/apps/details?id=';

/// Null when the build has no `APP_CONFIG_URL`: the check is then disabled,
/// and only a 426 answer of the API can block the app.
final updatePolicyRepositoryProvider = Provider<UpdatePolicyRepository?>((ref) {
  final url = AppConfig.current.remoteConfigUrl;
  if (url.isEmpty) return null;
  return UpdatePolicyRepositoryImpl(
    datasource: HttpRemoteConfigDatasource(url: url),
  );
});

final updateStatusProvider =
    AsyncNotifierProvider<UpdateStatusNotifier, UpdateStatus>(
      UpdateStatusNotifier.new,
    );

/// Decides whether the running version must be updated (#145).
///
/// Fails open: when the remote configuration is unreachable or invalid, the
/// app keeps working. Call [recheck] when the app comes back to foreground.
class UpdateStatusNotifier extends AsyncNotifier<UpdateStatus> {
  @override
  Future<UpdateStatus> build() async {
    final appInfo = ref.watch(appInfoProvider);
    final serverRequiresUpdate = ref.watch(serverRequiresUpdateProvider);
    final policy = await _fetchPolicy(appInfo.platform);
    final storeUrl = policy?.storeUrl ?? _fallbackStoreUrl(appInfo);

    if (serverRequiresUpdate) return UpdateRequired(storeUrl: storeUrl);

    final current = AppVersion.tryParse(appInfo.version);
    if (policy != null && current != null && policy.requiresUpdate(current)) {
      return UpdateRequired(storeUrl: storeUrl);
    }
    return const UpdateNotRequired();
  }

  void recheck() => ref.invalidateSelf();

  Future<UpdatePolicy?> _fetchPolicy(AppPlatform platform) async {
    final repository = ref.read(updatePolicyRepositoryProvider);
    if (repository == null || platform == AppPlatform.other) return null;
    try {
      return await repository.fetchPolicy(platform.name);
    } on Object {
      return null;
    }
  }

  static String? _fallbackStoreUrl(AppInfo appInfo) {
    if (appInfo.platform == AppPlatform.android &&
        appInfo.packageName.isNotEmpty) {
      return '$_playStoreUrl${appInfo.packageName}';
    }
    return null;
  }
}
