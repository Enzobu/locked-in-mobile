/// Build-time configuration of the app (#105).
///
/// Every value comes from `--dart-define-from-file=config/<env>.json`: there
/// is no default value, so a build made without a configuration file fails at
/// startup instead of silently talking to a test backend. The release scripts
/// (`scripts/release.sh`) run the same validation before building, so a bad
/// production configuration fails the build itself.
///
/// This file must stay pure Dart (no Flutter import): `tool/check_config.dart`
/// imports it to validate a configuration file outside of the app.
library;

/// Deployment environment of a build.
enum AppEnvironment {
  dev,
  staging,
  prod;

  /// Parses the `APP_ENV` value, or returns null when it is unknown.
  static AppEnvironment? tryParse(String value) {
    for (final environment in values) {
      if (environment.name == value) return environment;
    }
    return null;
  }
}

/// Names of the `--dart-define` keys read by [AppConfig].
abstract final class AppConfigKeys {
  static const environment = 'APP_ENV';
  static const apiBaseUrl = 'API_BASE_URL';
  static const stripePublishableKey = 'STRIPE_PUBLISHABLE_KEY';
  static const sentryDsn = 'SENTRY_DSN';
  static const remoteConfigUrl = 'APP_CONFIG_URL';

  static const all = [
    environment,
    apiBaseUrl,
    stripePublishableKey,
    sentryDsn,
    remoteConfigUrl,
  ];
}

class AppConfig {
  const AppConfig({
    required this.environmentName,
    required this.apiBaseUrl,
    required this.stripePublishableKey,
    this.sentryDsn = '',
    this.remoteConfigUrl = '',
  });

  /// Builds a configuration from raw key/value pairs, as found in a
  /// `config/<env>.json` file. Missing keys are empty.
  factory AppConfig.fromMap(Map<String, Object?> values) {
    String read(String key) => (values[key] ?? '').toString().trim();
    return AppConfig(
      environmentName: read(AppConfigKeys.environment),
      apiBaseUrl: read(AppConfigKeys.apiBaseUrl),
      stripePublishableKey: read(AppConfigKeys.stripePublishableKey),
      sentryDsn: read(AppConfigKeys.sentryDsn),
      remoteConfigUrl: read(AppConfigKeys.remoteConfigUrl),
    );
  }

  /// Configuration compiled into the running app.
  static const current = AppConfig(
    environmentName: String.fromEnvironment(AppConfigKeys.environment),
    apiBaseUrl: String.fromEnvironment(AppConfigKeys.apiBaseUrl),
    stripePublishableKey: String.fromEnvironment(
      AppConfigKeys.stripePublishableKey,
    ),
    sentryDsn: String.fromEnvironment(AppConfigKeys.sentryDsn),
    remoteConfigUrl: String.fromEnvironment(AppConfigKeys.remoteConfigUrl),
  );

  static const stripeTestKeyPrefix = 'pk_test_';
  static const stripeLiveKeyPrefix = 'pk_live_';

  /// Raw `APP_ENV` value; see [environment] for the parsed one.
  final String environmentName;

  /// Root URL of the Symfony API, without trailing slash.
  final String apiBaseUrl;

  /// Stripe publishable key: `pk_live_…` in production, `pk_test_…` elsewhere.
  final String stripePublishableKey;

  /// Sentry DSN of the mobile project. Empty disables crash reporting.
  final String sentryDsn;

  /// URL of the remote JSON giving the minimum supported version (#145).
  /// Empty disables the check; required in production.
  final String remoteConfigUrl;

  AppEnvironment? get environment => AppEnvironment.tryParse(environmentName);

  bool get isProduction => environment == AppEnvironment.prod;

  /// Returns every problem of this configuration; empty when it is valid.
  List<String> validate() {
    final errors = <String>[];
    final env = environment;

    if (env == null) {
      errors.add(
        '${AppConfigKeys.environment} must be one of '
        '${AppEnvironment.values.map((e) => e.name).join(', ')} '
        '(got "$environmentName"). Build with '
        '--dart-define-from-file=config/<env>.json.',
      );
    }

    final requireHttps = env != AppEnvironment.dev;
    _checkUrl(
      errors,
      AppConfigKeys.apiBaseUrl,
      apiBaseUrl,
      required: true,
      requireHttps: requireHttps,
    );
    if (apiBaseUrl.endsWith('/')) {
      errors.add('${AppConfigKeys.apiBaseUrl} must not end with "/".');
    }

    final key = stripePublishableKey;
    if (key.isEmpty) {
      errors.add('${AppConfigKeys.stripePublishableKey} is required.');
    } else if (env != null) {
      final expectedPrefix = env == AppEnvironment.prod
          ? stripeLiveKeyPrefix
          : stripeTestKeyPrefix;
      if (!key.startsWith(expectedPrefix)) {
        errors.add(
          '${AppConfigKeys.stripePublishableKey} must start with '
          '"$expectedPrefix" in the ${env.name} environment.',
        );
      }
    }

    _checkUrl(
      errors,
      AppConfigKeys.sentryDsn,
      sentryDsn,
      required: false,
      requireHttps: true,
    );
    _checkUrl(
      errors,
      AppConfigKeys.remoteConfigUrl,
      remoteConfigUrl,
      required: env == AppEnvironment.prod,
      requireHttps: requireHttps,
    );

    return errors;
  }

  static void _checkUrl(
    List<String> errors,
    String key,
    String value, {
    required bool required,
    required bool requireHttps,
  }) {
    if (value.isEmpty) {
      if (required) errors.add('$key is required.');
      return;
    }
    final uri = Uri.tryParse(value);
    final validScheme = requireHttps
        ? uri?.scheme == 'https'
        : (uri?.scheme == 'https' || uri?.scheme == 'http');
    if (uri == null || !validScheme || uri.host.isEmpty) {
      errors.add(
        '$key must be an absolute ${requireHttps ? 'https' : 'http(s)'} URL '
        '(got "$value").',
      );
    }
  }
}

/// Thrown at startup when the compiled configuration is invalid.
class InvalidAppConfigException implements Exception {
  const InvalidAppConfigException(this.errors);

  final List<String> errors;

  @override
  String toString() =>
      'Invalid app configuration:\n- ${errors.join('\n- ')}\n'
      'See README.md, section "Configuration".';
}
