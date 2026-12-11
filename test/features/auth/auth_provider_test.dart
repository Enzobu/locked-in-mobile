import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/core/network/session_events.dart';
import 'package:locked_in_mobile/features/auth/domain/models/auth_failure.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_harness.dart';

const _offline = ApiException(message: 'offline', isNetworkError: true);

final _fastRetries = authRetryDelaysProvider.overrideWithValue(const [
  Duration(milliseconds: 10),
  Duration(milliseconds: 300),
]);

void main() {
  late AuthHarness harness;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    harness = AuthHarness();
  });

  group('AuthNotifier - startup', () {
    test('without a stored session, the user is logged out', () async {
      final container = harness.container();
      addTearDown(container.dispose);

      expect(container.read(authProvider).status, AuthStatus.initial);
      await pumpEventQueue();

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.notice, isNull);
      expect(harness.datasource.customerCalls, 0);
    });

    test('a stored session restores the profile', () async {
      harness.storeSession();
      final container = harness.container();
      addTearDown(container.dispose);

      container.read(authProvider);
      await pumpEventQueue();

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.customer?.id, 1);
      expect(state.customer?.birthDate, isNull);
    });

    test('a refused session logs out with the expiry notice', () async {
      harness
        ..storeSession()
        ..datasource.customerError = const ApiException(
          statusCode: 401,
          message: 'expired',
        );
      final container = harness.container();
      addTearDown(container.dispose);

      container.read(authProvider);
      await pumpEventQueue();

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.notice, AuthNotice.sessionExpired);
    });

    test('offline at startup keeps the session and retries', () async {
      harness
        ..storeSession()
        ..datasource.customerError = _offline;
      final container = harness.container(extra: [_fastRetries]);
      addTearDown(container.dispose);

      container.read(authProvider);
      await pumpEventQueue();

      var state = container.read(authProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.customer, isNull);
      expect(harness.datasource.customerCalls, 1);

      harness.datasource.customerError = null;
      await Future<void>.delayed(const Duration(milliseconds: 30));

      state = container.read(authProvider);
      expect(harness.datasource.customerCalls, 2);
      expect(state.status, AuthStatus.authenticated);
      expect(state.customer?.id, 1);
    });

    test('offline retries slow down', () async {
      harness
        ..storeSession()
        ..datasource.customerError = _offline;
      final container = harness.container(extra: [_fastRetries]);
      addTearDown(container.dispose);

      container.read(authProvider);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(harness.datasource.customerCalls, 2);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(harness.datasource.customerCalls, 2);

      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(harness.datasource.customerCalls, 3);
    });

    test('a session refused while retrying logs out', () async {
      harness
        ..storeSession()
        ..datasource.customerError = _offline;
      final container = harness.container(extra: [_fastRetries]);
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();

      harness.datasource.customerError = const ApiException(
        statusCode: 401,
        message: 'expired',
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.notice, AuthNotice.sessionExpired);
    });

    test('starts with the notice handed over by the session scope', () async {
      final container = harness.container(
        extra: [
          initialAuthNoticeProvider.overrideWithValue(
            AuthNotice.sessionExpired,
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(authProvider);
      await pumpEventQueue();

      expect(container.read(authProvider).notice, AuthNotice.sessionExpired);
    });
  });

  group('AuthNotifier - login and logout', () {
    test('login opens a new session with the profile', () async {
      final container = harness.container();
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();
      final before = container.read(authProvider).sessionId;

      await container.read(authProvider.notifier).login('a@b.c', 'password1');

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.authenticated);
      expect(state.customer?.email, 'customer1@test.com');
      expect(state.sessionId, before + 1);
      expect(await harness.tokenStorage.getRefreshToken(), 'refresh-a@b.c');
    });

    test('a refused login throws and stays logged out', () async {
      harness.datasource.loginError = const ApiException(
        statusCode: 401,
        message: 'Invalid credentials.',
      );
      final container = harness.container();
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();

      await expectLater(
        container.read(authProvider.notifier).login('a@b.c', 'bad'),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.kind,
            'kind',
            AuthFailureKind.invalidCredentials,
          ),
        ),
      );
      expect(container.read(authProvider).status, AuthStatus.unauthenticated);
    });

    test('email verification opens a session', () async {
      final container = harness.container();
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();

      await container
          .read(authProvider.notifier)
          .completeEmailVerification('valid');

      expect(container.read(authProvider).status, AuthStatus.authenticated);
      expect(await harness.tokenStorage.getAccessToken(), 'jwt-verified');
    });

    test('logout erases the session without notice', () async {
      harness.storeSession();
      final container = harness.container();
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();

      await container.read(authProvider.notifier).logout();
      await pumpEventQueue();

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.notice, isNull);
      expect(await harness.tokenStorage.hasTokens(), isFalse);
      expect(harness.datasource.revokedRefreshTokens, ['stored-refresh']);
    });

    test('an expiry from the network layer logs out with a notice', () async {
      harness.storeSession();
      final container = harness.container();
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();

      container.read(sessionEventsProvider).notifySessionExpired();
      await pumpEventQueue();

      final state = container.read(authProvider);
      expect(state.status, AuthStatus.unauthenticated);
      expect(state.notice, AuthNotice.sessionExpired);
    });

    test('clearNotice forgets the expiry message', () async {
      final container = harness.container(
        extra: [
          initialAuthNoticeProvider.overrideWithValue(
            AuthNotice.sessionExpired,
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(authProvider);
      await pumpEventQueue();

      container.read(authProvider.notifier).clearNotice();

      expect(container.read(authProvider).notice, isNull);
    });
  });
}
