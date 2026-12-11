import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final linkLauncherProvider = Provider<LinkLauncher>((ref) {
  return const LinkLauncher();
});

/// Opens web pages and contact links; overridden in tests.
class LinkLauncher {
  const LinkLauncher();

  /// Opens a web page in an in-app browser view. Returns false on failure.
  Future<bool> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } on Exception {
      return false;
    }
  }

  /// Opens the mail app with a pre-filled message. Returns false on failure.
  Future<bool> sendEmail({
    required String to,
    String? subject,
    String? body,
  }) async {
    final uri = Uri(
      scheme: 'mailto',
      path: to,
      query: _encodeQuery({'subject': ?subject, 'body': ?body}),
    );
    try {
      return await launchUrl(uri);
    } on Exception {
      return false;
    }
  }

  // mailto needs %20 for spaces, not the '+' of Uri.queryParameters.
  static String? _encodeQuery(Map<String, String> params) {
    if (params.isEmpty) return null;
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
