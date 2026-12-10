import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/app_info/app_info.dart';
import 'package:locked_in_mobile/core/network/app_version_interceptor.dart';

const _appInfo = AppInfo(
  packageName: 'com.lockedin.mobile',
  version: '1.2.3',
  buildNumber: '42',
  platform: AppPlatform.android,
);

DioException _errorWithStatus(int status) => DioException(
  response: Response(
    statusCode: status,
    requestOptions: RequestOptions(path: '/test'),
  ),
  requestOptions: RequestOptions(path: '/test'),
);

void main() {
  group('AppVersionInterceptor', () {
    test('sends the app version, build and platform', () {
      final options = RequestOptions(path: '/test');

      AppVersionInterceptor(
        appInfo: _appInfo,
      ).onRequest(options, RequestInterceptorHandler());

      expect(options.headers[AppVersionHeaders.version], '1.2.3');
      expect(options.headers[AppVersionHeaders.build], '42');
      expect(options.headers[AppVersionHeaders.platform], 'android');
    });

    test('reports a 426 answer', () {
      var called = false;
      final interceptor = AppVersionInterceptor(
        appInfo: _appInfo,
        onUpgradeRequired: () => called = true,
      );

      runZonedGuarded(
        () => interceptor.onError(
          _errorWithStatus(upgradeRequiredStatusCode),
          ErrorInterceptorHandler(),
        ),
        (_, _) {},
      );

      expect(called, isTrue);
    });

    test('ignores other errors', () {
      var called = false;
      final interceptor = AppVersionInterceptor(
        appInfo: _appInfo,
        onUpgradeRequired: () => called = true,
      );

      runZonedGuarded(
        () => interceptor.onError(
          _errorWithStatus(500),
          ErrorInterceptorHandler(),
        ),
        (_, _) {},
      );

      expect(called, isFalse);
    });
  });
}
