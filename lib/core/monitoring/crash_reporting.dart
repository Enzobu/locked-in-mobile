import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../config/app_config.dart';

/// Crash reporting and global error handlers (#131).
///
/// Errors go to Sentry, the tool already used by the backend (#135), when the
/// build has a `SENTRY_DSN`. Without one, errors are only logged locally.
///
/// Privacy: no default PII (no IP address), no screenshot,
/// no performance tracing, and the user is identified by its numeric customer
/// id only (pseudonymous; never the email or the name).
abstract final class CrashReporting {
  static const _logName = 'locked_in';

  /// Set by scripts/release.sh so that events match the uploaded symbols.
  static const _release = String.fromEnvironment('SENTRY_RELEASE');
  static const _dist = String.fromEnvironment('SENTRY_DIST');

  /// Installs the global handlers, then starts Sentry (when configured) and
  /// runs [appRunner].
  static Future<void> init({
    required AppConfig config,
    required FutureOr<void> Function() appRunner,
  }) async {
    _installGlobalHandlers();
    if (config.sentryDsn.isEmpty) {
      await appRunner();
      return;
    }
    await SentryFlutter.init((options) {
      options
        ..dsn = config.sentryDsn
        ..environment = config.environmentName
        ..sendDefaultPii = false
        ..attachScreenshot = false
        ..tracesSampleRate = null
        ..debug = false;
      if (_release.isNotEmpty) options.release = _release;
      if (_dist.isNotEmpty) options.dist = _dist;
    }, appRunner: appRunner);
  }

  /// Flutter framework errors and uncaught asynchronous errors. Sentry chains
  /// its own handlers on top of these when it starts.
  static void _installGlobalHandlers() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      if (!kDebugMode) {
        _log(details.exception, details.stack, 'Flutter error');
      }
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _log(error, stack, 'Uncaught error');
      return true;
    };
  }

  /// Attaches the signed-in customer to the next reports; null on sign-out.
  static void setUserId(int? customerId) {
    if (!Sentry.isEnabled) return;
    Sentry.configureScope(
      (scope) => scope.setUser(
        customerId == null ? null : SentryUser(id: customerId.toString()),
      ),
    );
  }

  /// Reports an error that was caught but must not go unnoticed.
  static Future<void> recordError(Object error, StackTrace? stack) async {
    _log(error, stack, 'Recorded error');
    if (Sentry.isEnabled) {
      await Sentry.captureException(error, stackTrace: stack);
    }
  }

  static void _log(Object error, StackTrace? stack, String message) {
    developer.log(
      message,
      name: _logName,
      error: error,
      stackTrace: stack,
      level: 1000,
    );
  }
}
