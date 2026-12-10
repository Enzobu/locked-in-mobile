import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart' show Stripe;
import 'package:package_info_plus/package_info_plus.dart';

import '../core/app_info/app_info.dart';
import '../core/config/app_config.dart';
import '../core/monitoring/crash_reporting.dart';
import 'app.dart';

/// URL scheme Stripe returns to after a 3-D Secure or redirect payment.
const stripeUrlScheme = 'lockedin';

/// Starts the app: validates the build configuration (#105), installs crash
/// reporting (#131) and reads the build identity (#145).
Future<void> bootstrap({AppConfig config = AppConfig.current}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final errors = config.validate();
  if (errors.isNotEmpty) throw InvalidAppConfigException(errors);

  await CrashReporting.init(
    config: config,
    appRunner: () async {
      Stripe.publishableKey = config.stripePublishableKey;
      Stripe.urlScheme = stripeUrlScheme;

      final appInfo = await _readAppInfo();
      runApp(
        ProviderScope(
          overrides: [appInfoProvider.overrideWithValue(appInfo)],
          child: const LockedInApp(),
        ),
      );
    },
  );
}

Future<AppInfo> _readAppInfo() async {
  final info = await PackageInfo.fromPlatform();
  return AppInfo(
    packageName: info.packageName,
    version: info.version,
    buildNumber: info.buildNumber,
    platform: AppPlatform.fromTarget(defaultTargetPlatform),
  );
}
