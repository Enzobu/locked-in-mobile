import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:locked_in_mobile/app/router.dart';
import 'package:locked_in_mobile/features/auth/presentation/auth_routes.dart';
import 'package:locked_in_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/check_email_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:locked_in_mobile/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestApp({AuthState? initialAuthState}) {
    return ProviderScope(
      overrides: [
        if (initialAuthState != null)
          authProvider.overrideWith(() {
            return _FakeAuthNotifier(initialAuthState);
          }),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final router = ref.watch(routerProvider);
          return MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
          );
        },
      ),
    );
  }

  group('Router with auth', () {
    testWidgets('redirects to login when unauthenticated', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          initialAuthState: const AuthState(status: AuthStatus.unauthenticated),
        ),
      );
      await tester.pumpAndSettle();

      // Should show login screen
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('shows navigation when authenticated', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          initialAuthState: const AuthState(status: AuthStatus.authenticated),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(4));
    });

    testWidgets('navigates between tabs when authenticated', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          initialAuthState: const AuthState(status: AuthStatus.authenticated),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Carte'));
      await tester.pumpAndSettle();
      expect(find.text('Carte'), findsWidgets);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Profil'), findsWidgets);
    });
  });

  group('Router - emailed links and auth screens', () {
    Future<GoRouter> pumpAt(
      WidgetTester tester,
      AuthStatus status,
      String location,
    ) async {
      await tester.pumpWidget(
        createTestApp(initialAuthState: AuthState(status: status)),
      );
      // The splash screen animates forever: pump instead of settling.
      await tester.pump(const Duration(seconds: 1));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).first),
      );
      final router = container.read(routerProvider)..go(location);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      return router;
    }

    testWidgets('a reset link opens without a session', (tester) async {
      await pumpAt(
        tester,
        AuthStatus.unauthenticated,
        '${AuthRoutes.resetPassword}?token=abc',
      );

      expect(find.byType(ResetPasswordScreen), findsOneWidget);
    });

    testWidgets('a reset link opens while the session is checked', (
      tester,
    ) async {
      await pumpAt(
        tester,
        AuthStatus.initial,
        '${AuthRoutes.resetPassword}?token=abc',
      );

      expect(find.byType(ResetPasswordScreen), findsOneWidget);
    });

    testWidgets('a verification link opens even when logged in', (
      tester,
    ) async {
      await pumpAt(tester, AuthStatus.authenticated, AuthRoutes.verifyEmail);

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
    });

    testWidgets('the check-email screen is reachable logged out', (
      tester,
    ) async {
      await pumpAt(
        tester,
        AuthStatus.unauthenticated,
        AuthRoutes.checkEmailFor('a@test.fr'),
      );

      expect(find.byType(CheckEmailScreen), findsOneWidget);
    });

    testWidgets('auth screens send a logged-in user home', (tester) async {
      await pumpAt(tester, AuthStatus.authenticated, AuthRoutes.forgotPassword);

      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('private screens send a logged-out user to login', (
      tester,
    ) async {
      await pumpAt(tester, AuthStatus.unauthenticated, '/reservations');

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(this._initialState);

  final AuthState _initialState;

  @override
  AuthState build() {
    return _initialState;
  }
}
