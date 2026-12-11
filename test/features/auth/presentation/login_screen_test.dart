import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/features/auth/presentation/auth_routes.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/check_email_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:locked_in_mobile/features/auth/presentation/widgets/auth_info_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_test_harness.dart';
import '../auth_widget_harness.dart';

void main() {
  late AuthHarness harness;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    harness = AuthHarness();
  });

  Future<void> fillAndSubmit(WidgetTester tester) async {
    await enterField(tester, 0, 'a@test.fr');
    await enterField(tester, 1, 'password1');
    await tapVisible(tester, find.byType(FilledButton));
  }

  group('LoginScreen', () {
    testWidgets('logs in with valid credentials', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.login);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );

      await fillAndSubmit(tester);

      expect(container.read(authProvider).status, AuthStatus.authenticated);
      expect(await harness.tokenStorage.getRefreshToken(), 'refresh-a@test.fr');
    });

    testWidgets('does not call the API with an invalid form', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.login);

      await enterField(tester, 0, 'not-an-email');
      await tapVisible(tester, find.byType(FilledButton));

      expect(await harness.tokenStorage.hasTokens(), isFalse);
      expect(find.byType(AuthErrorBanner), findsNothing);
    });

    testWidgets('a refused login suggests confirming the address', (
      tester,
    ) async {
      harness.datasource.loginError = const ApiException(
        statusCode: 401,
        message: 'Invalid credentials.',
      );
      await pumpAuthApp(tester, harness, AuthRoutes.login);

      await fillAndSubmit(tester);

      expect(find.byType(AuthErrorBanner), findsOneWidget);
      await tapVisible(
        tester,
        find.byKey(const Key('resendVerificationButton')),
      );
      final screen = tester.widget<CheckEmailScreen>(
        find.byType(CheckEmailScreen),
      );
      expect(screen.email, 'a@test.fr');
    });

    testWidgets('shows the expired session notice', (tester) async {
      await pumpAuthApp(
        tester,
        harness,
        AuthRoutes.login,
        overrides: [
          initialAuthNoticeProvider.overrideWithValue(
            AuthNotice.sessionExpired,
          ),
        ],
      );

      expect(find.byType(AuthInfoBanner), findsOneWidget);
    });

    testWidgets('opens the forgotten password screen', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.login);

      await tapVisible(tester, find.byKey(const Key('forgotPasswordButton')));

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    });
  });
}
