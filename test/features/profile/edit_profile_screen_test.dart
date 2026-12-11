import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/profile/presentation/providers/profile_provider.dart';
import 'package:locked_in_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:locked_in_mobile/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_test_helpers.dart';

void main() {
  late FakeProfileRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeProfileRepository();
  });

  Widget app() {
    final router = GoRouter(
      initialLocation: '/profile/edit',
      routes: [
        GoRoute(
          path: '/profile',
          builder: (context, state) => const Scaffold(body: Text('PROFILE')),
        ),
        GoRoute(
          path: '/profile/edit',
          builder: (context, state) => const EditProfileScreen(),
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        authProvider.overrideWith(() => FakeAuthNotifier(testCustomer)),
        profileRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('fr')],
        locale: const Locale('fr'),
      ),
    );
  }

  Finder field(String text) => find.widgetWithText(TextFormField, text);
  final passwordField = find.byKey(const Key('currentPasswordField'));

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  group('EditProfileScreen', () {
    testWidgets('sends the phone in the international format', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.enterText(field('+33612345678'), '+33 7 00 00 00 00');
      await save(tester);

      expect(repository.updates.single.phone, '+33700000000');
      expect(find.text('PROFILE'), findsOneWidget);
    });

    testWidgets('refuses a national phone number before sending', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.enterText(field('+33612345678'), '0612345678');
      await save(tester);

      expect(repository.updates, isEmpty);
    });

    testWidgets('asks for the password only when the email changes', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(passwordField, findsNothing);

      await tester.enterText(field('jean@example.com'), 'new@example.com');
      await tester.pumpAndSettle();
      expect(passwordField, findsOneWidget);

      await save(tester);
      expect(repository.updates, isEmpty, reason: 'password is required');

      await tester.enterText(
        find.descendant(
          of: passwordField,
          matching: find.byType(TextFormField),
        ),
        'secret',
      );
      await save(tester);

      expect(repository.updates.single.email, 'new@example.com');
      expect(repository.updates.single.currentPassword, 'secret');
    });

    testWidgets('shows a 409 under the email, then clears it on edit', (
      tester,
    ) async {
      repository.error = apiError(409);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.enterText(field('jean@example.com'), 'taken@example.com');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: passwordField,
          matching: find.byType(TextFormField),
        ),
        'secret',
      );
      await save(tester);

      const taken = 'Cette adresse email est déjà utilisée';
      expect(find.text(taken), findsOneWidget);

      await tester.enterText(field('taken@example.com'), 'other@example.com');
      await tester.pumpAndSettle();
      expect(find.text(taken), findsNothing);

      // The stale error does not block the next submission.
      repository.error = null;
      await save(tester);
      expect(repository.updates.last.email, 'other@example.com');
    });

    testWidgets('shows the server message of a 422 under its field', (
      tester,
    ) async {
      repository.error = violation('lastname', 'Server says no.');
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.enterText(field('Dupont'), 'X');
      await save(tester);
      expect(find.text('Server says no.'), findsOneWidget);

      await tester.enterText(field('X'), 'Martin');
      await tester.pumpAndSettle();
      expect(find.text('Server says no.'), findsNothing);
    });

    testWidgets('shows a banner when attempts are rate limited', (
      tester,
    ) async {
      repository.error = apiError(429);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.enterText(field('Jean'), 'Pierre');
      await save(tester);

      expect(
        find.text('Trop de tentatives. Réessayez dans 15 minutes.'),
        findsOneWidget,
      );
    });
  });
}
