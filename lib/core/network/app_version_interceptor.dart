import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_info/app_info.dart';

/// Header names identifying the app build on every API request (#145).
abstract final class AppVersionHeaders {
  static const version = 'X-App-Version';
  static const build = 'X-App-Build';
  static const platform = 'X-App-Platform';
}

/// HTTP status the API may answer when the app version is no longer
/// supported (426 Upgrade Required).
const upgradeRequiredStatusCode = 426;

/// True once the API answered [upgradeRequiredStatusCode]: the forced update
/// screen is then shown even if the remote configuration is unreachable.
final serverRequiresUpdateProvider = StateProvider<bool>((ref) => false);

class AppVersionInterceptor extends Interceptor {
  AppVersionInterceptor({required this.appInfo, this.onUpgradeRequired});

  final AppInfo appInfo;
  final void Function()? onUpgradeRequired;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[AppVersionHeaders.version] = appInfo.version;
    options.headers[AppVersionHeaders.build] = appInfo.buildNumber;
    options.headers[AppVersionHeaders.platform] = appInfo.platform.name;
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == upgradeRequiredStatusCode) {
      onUpgradeRequired?.call();
    }
    handler.next(err);
  }
}
