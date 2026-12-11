import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locked_in_mobile/core/constants/app_links.dart';
import 'package:locked_in_mobile/core/utils/link_launcher.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/legal_providers.dart';
import 'package:locked_in_mobile/features/profile/presentation/screens/legal_screen.dart';
import 'package:locked_in_mobile/features/profile/presentation/screens/support_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_test_helpers.dart';

void main() {
  late FakeLegalRepository legal;
  late FakeLinkLauncher launcher;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    legal = FakeLegalRepository();
    launcher = FakeLinkLauncher();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    bool authenticated = true,
  }) async {
    await tester.pumpWidget(
      localizedApp(
        screen,
        overrides: [
          authProvider.overrideWith(
            () => FakeAuthNotifier(authenticated ? testCustomer : null),
          ),
          legalRepositoryProvider.overrideWithValue(legal),
          linkLauncherProvider.overrideWithValue(launcher),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  group('LegalScreen', () {
    testWidgets('opens the URL of the version in force', (tester) async {
      await pump(tester, const LegalScreen(), authenticated: false);

      await tester.tap(find.text('Conditions générales de vente'));
      await tester.pumpAndSettle();

      expect(launcher.urls, ['https://legal.test/terms-of-sale']);
    });

    testWidgets('falls back to the website when the API is unreachable', (
      tester,
    ) async {
      legal.error = apiError(503);
      await pump(tester, const LegalScreen(), authenticated: false);

      await tester.tap(find.text('Politique de confidentialité'));
      await tester.pumpAndSettle();

      expect(launcher.urls.single, startsWith(AppLinks.legalBaseUrl));
    });

    testWidgets('lets the customer accept a new version', (tester) async {
      legal.upToDate = false;
      await pump(tester, const LegalScreen());

      await tester.tap(find.byKey(const Key('acceptLegalButton')));
      await tester.pumpAndSettle();

      expect(legal.accepted.single, testLegalDocuments);
      expect(find.byKey(const Key('acceptLegalButton')), findsNothing);
    });

    testWidgets('hides the acceptance state before login', (tester) async {
      legal.upToDate = false;
      await pump(tester, const LegalScreen(), authenticated: false);

      expect(find.byKey(const Key('acceptLegalButton')), findsNothing);
    });
  });

  group('SupportScreen', () {
    testWidgets('pre-fills an email to report a stuck locker', (tester) async {
      await pump(tester, const SupportScreen());

      await tester.tap(find.byKey(const Key('supportReportLocker')));
      await tester.pumpAndSettle();

      final email = launcher.emails.single;
      expect(email.to, AppLinks.supportEmail);
      expect(email.subject, isNotEmpty);
      expect(email.body, isNotEmpty);
    });

    testWidgets('tells the user when no mail app is available', (tester) async {
      launcher = FakeLinkLauncher(succeeds: false);
      await pump(tester, const SupportScreen());

      await tester.tap(find.byKey(const Key('supportContact')));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
