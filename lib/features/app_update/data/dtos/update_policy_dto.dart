import '../../domain/models/app_version.dart';
import '../../domain/models/update_policy.dart';

/// JSON of the remote configuration:
///
/// ```json
/// {
///   "minimum_version": { "android": "1.0.0", "ios": "1.0.0" },
///   "store_url": {
///     "android": "https://play.google.com/store/apps/details?id=com.lockedin.mobile",
///     "ios": "https://apps.apple.com/app/id0000000000"
///   }
/// }
/// ```
class UpdatePolicyDto {
  const UpdatePolicyDto({this.minimumVersion, this.storeUrl});

  /// Reads the entries of [platform]; null when the platform is absent.
  static UpdatePolicyDto? fromJson(Map<String, dynamic> json, String platform) {
    final minimum = _platformValue(json['minimum_version'], platform);
    final store = _platformValue(json['store_url'], platform);
    if (minimum == null && store == null) return null;
    return UpdatePolicyDto(minimumVersion: minimum, storeUrl: store);
  }

  static String? _platformValue(Object? section, String platform) {
    if (section is! Map) return null;
    final value = section[platform];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  final String? minimumVersion;
  final String? storeUrl;

  UpdatePolicy toDomain() => UpdatePolicy(
    minimumVersion: minimumVersion == null
        ? null
        : AppVersion.tryParse(minimumVersion!),
    storeUrl: storeUrl,
  );
}
