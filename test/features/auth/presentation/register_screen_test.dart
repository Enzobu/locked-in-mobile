import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/network/api_exception.dart';
import 'package:locked_in_mobile/features/auth/presentation/auth_routes.dart';
import 'package:locked_in_mobile/features/auth/presentation/widgets/legal_acceptance_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_test_harness.dart';
import '../auth_widget_harness.dart';

void main() {
  late AuthHarness harness;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    harness = AuthHarness();
  });

  Future<void> fillForm(
    WidgetTester tester, {
    String password = 'long password',
    bool acceptTerms = true,
  }) async {
    await enterField(tester, 0, 'Ada');
    await enterField(tester, 1, 'Lovelace');
    await enterField(tester, 2, 'ada@test.fr');
    await enterField(tester, 3, password);
    await enterField(tester, 4, password);
    if (acceptTerms) await tapVisible(tester, find.byType(Checkbox));
  }

  Future<void> submit(WidgetTester tester) =>
      tapVisible(tester, find.byType(FilledButton));

  group('RegisterScreen', () {
    testWidgets('registers with the accepted documents, then asks to '
        'check the mailbox', (tester) async {
      final router = await pumpAuthApp(tester, harness, AuthRoutes.register);

      await fillForm(tester);
      await submit(tester);

      expect(harness.datasource.registeredVersions, {
        'terms_of_service': 'v1',
        'terms_of_sale': 'v1',
        'privacy_policy': 'v1',
      });
      expect(currentPath(router), AuthRoutes.checkEmailFor('ada@test.fr'));
      expect(await harness.tokenStorage.hasTokens(), isFalse);
    });

    testWidgets('refuses a password under 8 characters', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.register);

      await fillForm(tester, password: 'short12');
      await submit(tester);

      expect(harness.datasource.registeredVersions, isNull);
    });

    testWidgets('requires accepting the terms', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.register);

      await fillForm(tester, acceptTerms: false);
      await submit(tester);

      expect(harness.datasource.registeredVersions, isNull);
    });

    testWidgets('shows the API error on its field', (tester) async {
      harness.datasource.registerError = const ApiException(
        statusCode: 422,
        message: 'password: leaked',
        data: {
          'violations': [
            {'propertyPath': 'password', 'message': 'Mot de passe divulgué'},
          ],
        },
      );
      await pumpAuthApp(tester, harness, AuthRoutes.register);

      await fillForm(tester);
      await submit(tester);

      final passwordField = tester.widget<TextFormField>(
        find.byType(TextFormField).at(3),
      );
      expect(passwordField.forceErrorText, isNotNull);

      await enterField(tester, 3, 'another long password');
      await tester.pump();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(3))
            .forceErrorText,
        isNull,
      );
    });

    testWidgets('opens a legal document', (tester) async {
      await pumpAuthApp(tester, harness, AuthRoutes.register);

      final link = find.descendant(
        of: find.byType(LegalAcceptanceField),
        matching: find.byType(TextButton),
      );
      await tapVisible(tester, link.first);

      expect(openedLinks, [Uri.parse('https://x/tos')]);
    });
  });
}
