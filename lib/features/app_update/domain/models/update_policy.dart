import 'app_version.dart';

/// Minimum supported version of the app on one platform (#145).
class UpdatePolicy {
  const UpdatePolicy({this.minimumVersion, this.storeUrl});

  /// Older versions are blocked; null when no minimum is set.
  final AppVersion? minimumVersion;

  /// Store page of the app; null when the configuration does not give one.
  final String? storeUrl;

  bool requiresUpdate(AppVersion current) {
    final minimum = minimumVersion;
    return minimum != null && current < minimum;
  }
}
