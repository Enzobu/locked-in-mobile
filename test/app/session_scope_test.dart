import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/app/session_scope.dart';
import 'package:locked_in_mobile/core/network/session_events.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/auth_test_harness.dart';
import '../features/auth/fake_auth_datasource.dart';

/// Stands for any data cached for the user (reservations, profile…).
final _cachedUserData = StateProvider<String?>((ref) => null);

void main() {
  late AuthHarness harness;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    harness = AuthHarness()..storeSession();
  });

  Future<void> pumpScope(WidgetTester tester) async {
    await tester.pumpWidget(
      SessionScope(
        overrides: harness.overrides,
        child: Consumer(
          builder: (context, ref, _) {
            ref.watch(authProvider);
            return const Directionality(
              textDirection: TextDirection.ltr,
              child: Text('app'),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.text('app')));

  group('SessionScope', () {
    testWidgets('logout drops everything cached for the user', (tester) async {
      await pumpScope(tester);
      expect(container(tester).read(authProvider).isAuthenticated, isTrue);
      container(tester).read(_cachedUserData.notifier).state = 'A data';

      await container(tester).read(authProvider.notifier).logout();
      await tester.pumpAndSettle();

      final fresh = container(tester);
      expect(fresh.read(_cachedUserData), isNull);
      expect(fresh.read(authProvider).status, AuthStatus.unauthenticated);
      expect(fresh.read(authProvider).notice, isNull);
      expect(fresh.read(sessionRestartedProvider), isTrue);
    });

    testWidgets('an expired session restarts with the notice', (tester) async {
      await pumpScope(tester);
      container(tester).read(_cachedUserData.notifier).state = 'A data';

      await harness.tokenStorage.clearTokens();
      container(tester).read(sessionEventsProvider).notifySessionExpired();
      await tester.pumpAndSettle();

      final fresh = container(tester);
      expect(fresh.read(_cachedUserData), isNull);
      expect(fresh.read(authProvider).notice, AuthNotice.sessionExpired);
    });

    testWidgets('A logs out, B logs in: B sees nothing of A', (tester) async {
      await pumpScope(tester);
      container(tester).read(_cachedUserData.notifier).state = 'A data';

      await container(tester).read(authProvider.notifier).logout();
      await tester.pumpAndSettle();
      harness.datasource.customer = FakeAuthDatasource.customerJson(id: 2);
      await container(tester).read(authProvider.notifier).login('b@b.c', 'pw');
      await tester.pumpAndSettle();

      final state = container(tester).read(authProvider);
      expect(state.customer?.id, 2);
      expect(container(tester).read(_cachedUserData), isNull);
    });

    testWidgets('another account taking over also restarts', (tester) async {
      await pumpScope(tester);
      final first = container(tester);
      first.read(_cachedUserData.notifier).state = 'A data';

      harness.datasource.customer = FakeAuthDatasource.customerJson(id: 2);
      await first.read(authProvider.notifier).completeEmailVerification('t');
      await tester.pumpAndSettle();

      final fresh = container(tester);
      expect(identical(fresh, first), isFalse);
      expect(fresh.read(_cachedUserData), isNull);
      expect(fresh.read(authProvider).customer?.id, 2);
    });

    testWidgets('a profile update keeps the session', (tester) async {
      await pumpScope(tester);
      final first = container(tester);
      first.read(_cachedUserData.notifier).state = 'A data';

      await first.read(authProvider.notifier).refreshCustomer();
      await tester.pumpAndSettle();

      expect(identical(container(tester), first), isTrue);
      expect(first.read(_cachedUserData), 'A data');
    });
  });
}
