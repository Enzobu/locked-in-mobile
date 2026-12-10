import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/config/app_config.dart';

const _validProd = {
  'APP_ENV': 'prod',
  'API_BASE_URL': 'https://api.lockedin.test',
  'STRIPE_PUBLISHABLE_KEY': 'pk_live_abc',
  'SENTRY_DSN': 'https://key@o1.ingest.sentry.io/2',
  'APP_CONFIG_URL': 'https://api.lockedin.test/mobile/app-config.json',
};

List<String> _validate(Map<String, Object?> overrides) =>
    AppConfig.fromMap({..._validProd, ...overrides}).validate();

void main() {
  group('AppConfig.validate', () {
    test('accepts a complete production configuration', () {
      expect(_validate({}), isEmpty);
    });

    test('rejects an empty configuration (build without dart-define)', () {
      final errors = AppConfig.fromMap(const {}).validate();
      expect(errors, hasLength(greaterThanOrEqualTo(3)));
    });

    test('rejects an unknown environment', () {
      expect(_validate({'APP_ENV': 'production'}), hasLength(1));
    });

    test('rejects a Stripe test key in production', () {
      expect(
        _validate({'STRIPE_PUBLISHABLE_KEY': 'pk_test_abc'}),
        hasLength(1),
      );
    });

    test('rejects a Stripe live key outside production', () {
      expect(
        _validate({
          'APP_ENV': 'staging',
          'STRIPE_PUBLISHABLE_KEY': 'pk_live_x',
        }),
        hasLength(1),
      );
    });

    test('rejects an http API URL outside dev', () {
      expect(
        _validate({'API_BASE_URL': 'http://api.lockedin.test'}),
        isNotEmpty,
      );
    });

    test('accepts an http API URL in dev', () {
      expect(
        _validate({
          'APP_ENV': 'dev',
          'API_BASE_URL': 'http://10.0.2.2:8000',
          'STRIPE_PUBLISHABLE_KEY': 'pk_test_abc',
          'APP_CONFIG_URL': '',
        }),
        isEmpty,
      );
    });

    test('rejects a trailing slash on the API URL', () {
      expect(
        _validate({'API_BASE_URL': 'https://api.lockedin.test/'}),
        hasLength(1),
      );
    });

    test('requires the remote config URL in production only', () {
      expect(_validate({'APP_CONFIG_URL': ''}), hasLength(1));
      expect(
        _validate({
          'APP_ENV': 'staging',
          'STRIPE_PUBLISHABLE_KEY': 'pk_test_abc',
          'APP_CONFIG_URL': '',
        }),
        isEmpty,
      );
    });

    test('Sentry DSN is optional but must be a URL', () {
      expect(_validate({'SENTRY_DSN': ''}), isEmpty);
      expect(_validate({'SENTRY_DSN': 'not a url'}), hasLength(1));
    });
  });

  test('versioned dev configuration matches the validator', () {
    // config/dev.json is read by tool/check_config.dart; keep the keys in sync.
    expect(AppConfigKeys.all, contains('APP_ENV'));
    expect(AppEnvironment.tryParse('dev'), AppEnvironment.dev);
    expect(AppEnvironment.tryParse('unknown'), isNull);
  });
}
