import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/features/auth/presentation/auth_routes.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/reset_password_screen.dart';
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

  String resetLink([String token = 'reset-token']) =>
      '${AuthRoutes.resetPassword}?${AuthRoutes.tokenParam}=$token';

  group('ForgotPasswordScreen', () {
    testWidgets('sends the link and confirms without revealing the '
        'account', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.forgotPassword);

      await enterField(tester, 0, 'a@test.fr');
      await tapVisible(tester, find.byType(FilledButton));

      expect(harness.datasource.resetRequests, ['a@test.fr']);
      expect(find.byType(ResendLinkButton), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('the resend button waits before another email', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.forgotPassword);
      await enterField(tester, 0, 'a@test.fr');
      await tapVisible(tester, find.byType(FilledButton));

      final button = find.descendant(
        of: find.byType(ResendLinkButton),
        matching: find.byType(OutlinedButton),
      );
      expect(tester.widget<OutlinedButton>(button).onPressed, isNull);

      await tester.pump(ResendLinkButton.defaultCooldown);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);

      await tapVisible(tester, button);
      expect(harness.datasource.resetRequests, ['a@test.fr', 'a@test.fr']);
    });

    testWidgets('does not send an invalid address', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.forgotPassword);

      await enterField(tester, 0, 'nope');
      await tapVisible(tester, find.byType(FilledButton));

      expect(harness.datasource.resetRequests, isEmpty);
    });
  });

  group('ResetPasswordScreen', () {
    testWidgets('a link without token is invalid', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.resetPassword);

      expect(find.byType(InvalidLinkView), findsOneWidget);
    });

    testWidgets('saves the new password then goes to login', (tester) async {
      final router = await pumpAuthApp(tester, harness, resetLink());

      await enterField(tester, 0, 'new long password');
      await enterField(tester, 1, 'new long password');
      await tapVisible(tester, find.byType(FilledButton));

      expect(currentPath(router), AuthRoutes.login);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('an expired link offers a new one', (tester) async {
      harness.datasource.resetError = const ApiException(
        statusCode: 400,
        message: 'This link is invalid',
      );
      final router = await pumpAuthApp(tester, harness, resetLink('old'));

      await enterField(tester, 0, 'new long password');
      await enterField(tester, 1, 'new long password');
      await tapVisible(tester, find.byType(FilledButton));

      expect(find.byType(InvalidLinkView), findsOneWidget);
      await tapVisible(tester, find.byType(FilledButton));
      expect(currentPath(router), AuthRoutes.forgotPassword);
    });

    testWidgets('mismatching passwords are not sent', (tester) async {
      final router = await pumpAuthApp(tester, harness, resetLink());

      await enterField(tester, 0, 'new long password');
      await enterField(tester, 1, 'other long password');
      await tapVisible(tester, find.byType(FilledButton));

      expect(currentPath(router), resetLink());
    });
  });
}
