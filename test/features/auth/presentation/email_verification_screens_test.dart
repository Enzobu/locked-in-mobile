import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/features/auth/presentation/auth_routes.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/check_email_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/widgets/auth_info_banner.dart';
import 'package:locked_in_mobile/features/auth/presentation/widgets/resend_link_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_test_harness.dart';
import '../auth_widget_harness.dart';

void main() {
  late AuthHarness harness;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    harness = AuthHarness();
  });

  String verifyLink(String token) =>
      '${AuthRoutes.verifyEmail}?${AuthRoutes.tokenParam}=$token';

  Finder resendButton() => find.descendant(
    of: find.byType(ResendLinkButton),
    matching: find.byType(OutlinedButton),
  );

  group('VerifyEmailScreen', () {
    testWidgets('confirms the address, opens the session, goes home', (
      tester,
    ) async {
      await pumpAuthApp(tester, harness, verifyLink('valid'));

      expect(harness.datasource.verifiedTokens, ['valid']);
      expect(find.byKey(homeKey), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(homeKey)),
      );
      expect(container.read(authProvider).status, AuthStatus.authenticated);
      expect(await harness.tokenStorage.getAccessToken(), 'jwt-verified');
    });

    testWidgets('an expired link offers a new one', (tester) async {
      harness.datasource.verifyError = const ApiException(
        statusCode: 400,
        message: 'This link is invalid',
      );
      final router = await pumpAuthApp(tester, harness, verifyLink('old'));

      expect(find.byType(InvalidLinkView), findsOneWidget);
      await tapVisible(tester, find.byType(FilledButton));
      expect(currentPath(router), AuthRoutes.checkEmail);
    });

    testWidgets('offline, the link can be retried', (tester) async {
      harness.datasource.verifyError = const ApiException(
        message: 'offline',
        isNetworkError: true,
      );
      await pumpAuthApp(tester, harness, verifyLink('valid'));
      expect(find.byType(InvalidLinkView), findsNothing);

      harness.datasource.verifyError = null;
      await tapVisible(tester, find.byType(FilledButton));

      expect(harness.datasource.verifiedTokens, ['valid', 'valid']);
      expect(find.byKey(homeKey), findsOneWidget);
    });

    testWidgets('a link without token is invalid', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.verifyEmail);

      expect(find.byType(InvalidLinkView), findsOneWidget);
      expect(harness.datasource.verifiedTokens, isEmpty);
    });
  });

  group('CheckEmailScreen', () {
    testWidgets('after registration, waits before resending', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.checkEmailFor('a@test.fr'));

      expect(find.byType(CheckEmailScreen), findsOneWidget);
      expect(tester.widget<OutlinedButton>(resendButton()).onPressed, isNull);

      await tester.pump(ResendLinkButton.defaultCooldown);
      await tester.pump(const Duration(seconds: 1));
      await tapVisible(tester, resendButton());

      expect(harness.datasource.resendRequests, ['a@test.fr']);
      expect(find.byType(AuthInfoBanner), findsOneWidget);
    });

    testWidgets('without a known address, asks for it', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.checkEmail);

      await tapVisible(tester, resendButton());
      expect(harness.datasource.resendRequests, isEmpty);

      await enterField(tester, 0, 'a@test.fr');
      await tapVisible(tester, resendButton());
      expect(harness.datasource.resendRequests, ['a@test.fr']);
    });
  });
}
