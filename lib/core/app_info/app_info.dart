import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Identity of the running build (#145): sent to the API with every request
/// and compared with the minimum supported version.
class AppInfo {
  const AppInfo({
    required this.packageName,
    required this.version,
    required this.buildNumber,
    required this.platform,
  });

  /// Used until [appInfoProvider] is overridden at startup (and in tests).
  static const unknown = AppInfo(
    packageName: '',
    version: '0.0.0',
    buildNumber: '0',
    platform: AppPlatform.other,
  );

  /// Application id, `com.lockedin.mobile` (#106).
  final String packageName;

  /// Version name, `1.2.3`.
  final String version;

  /// Build number, increasing with every store upload (#107).
  final String buildNumber;

  final AppPlatform platform;
}

enum AppPlatform {
  android,
  ios,
  other;

  static AppPlatform fromTarget(TargetPlatform target) => switch (target) {
    TargetPlatform.android => android,
    TargetPlatform.iOS => ios,
    _ => other,
  };
}

/// Overridden in `bootstrap.dart` with the values read from the platform.
final appInfoProvider = Provider<AppInfo>((ref) => AppInfo.unknown);
