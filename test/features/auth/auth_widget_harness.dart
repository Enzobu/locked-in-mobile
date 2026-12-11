import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:locked_in_mobile/features/auth/presentation/auth_routes.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/check_email_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:locked_in_mobile/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:locked_in_mobile/l10n/app_localizations.dart';

import 'auth_test_harness.dart';

const homeKey = Key('home');

/// Opened legal links, recorded instead of launching a browser.
final openedLinks = <Uri>[];

/// Pumps the auth screens behind a router of their own, starting at
/// [location]. Returns the router to inspect the current location.
Future<GoRouter> pumpAuthApp(
  WidgetTester tester,
  AuthHarness harness,
  String location, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  openedLinks.clear();

  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(path: AuthRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AuthRoutes.register,
        builder: (_, _) => RegisterScreen(
          openLegalLink: (uri) async {
            openedLinks.add(uri);
            return true;
          },
        ),
      ),
      GoRoute(
        path: AuthRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AuthRoutes.checkEmail,
        builder: (_, state) => CheckEmailScreen(
          email: state.uri.queryParameters[AuthRoutes.emailParam],
        ),
      ),
      GoRoute(
        path: AuthRoutes.verifyEmail,
        builder: (_, state) => VerifyEmailScreen(
          token: state.uri.queryParameters[AuthRoutes.tokenParam],
        ),
      ),
      GoRoute(
        path: AuthRoutes.resetPassword,
        builder: (_, state) => ResetPasswordScreen(
          token: state.uri.queryParameters[AuthRoutes.tokenParam],
        ),
      ),
      GoRoute(
        path: VerifyEmailScreen.homeRoute,
        builder: (_, _) => const Scaffold(key: homeKey),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [...harness.overrides, ...overrides],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

String currentPath(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

Future<void> enterField(WidgetTester tester, int index, String text) async {
  final field = find.byType(TextFormField).at(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
