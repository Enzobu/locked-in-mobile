import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../core/models/locker.dart';
import '../core/models/reservation.dart';
import '../features/auth/presentation/auth_routes.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/check_email_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/reset_password_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/verify_email_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/screens/locker_bay_detail_screen.dart';
import '../features/map/presentation/screens/map_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/reservations/presentation/screens/reservation_detail_screen.dart';
import '../features/reservations/presentation/screens/reservation_flow_screen.dart';
import '../features/reservations/presentation/screens/reservations_screen.dart';
import '../l10n/app_localizations.dart';
import 'session_scope.dart';

class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen(authProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authChangeNotifier = _AuthChangeNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    // After a session ended, the launch link (an emailed one) is stale.
    overridePlatformDefaultLocation: ref.read(sessionRestartedProvider),
    refreshListenable: authChangeNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      // Emailed links work whatever the session, even while it is checked.
      if (AuthRoutes.fromEmailLink.contains(location)) return null;

      final status = ref.read(authProvider).status;
      final isOnSplash = location == '/';
      if (status == AuthStatus.initial) return isOnSplash ? null : '/';

      final isAuthenticated = status == AuthStatus.authenticated;
      if (isOnSplash) return isAuthenticated ? '/home' : AuthRoutes.login;

      final isOnAuth = AuthRoutes.guestOnly.contains(location);
      if (!isAuthenticated && !isOnAuth) return AuthRoutes.login;
      if (isAuthenticated && isOnAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: AuthRoutes.login,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: AuthRoutes.register,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: RegisterScreen()),
      ),
      GoRoute(
        path: AuthRoutes.forgotPassword,
        pageBuilder: (context, state) => _buildSlideTransitionPage(
          key: state.pageKey,
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: AuthRoutes.checkEmail,
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: CheckEmailScreen(
            email: state.uri.queryParameters[AuthRoutes.emailParam],
          ),
        ),
      ),
      GoRoute(
        path: AuthRoutes.verifyEmail,
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: VerifyEmailScreen(
            token: state.uri.queryParameters[AuthRoutes.tokenParam],
          ),
        ),
      ),
      GoRoute(
        path: AuthRoutes.resetPassword,
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: ResetPasswordScreen(
            token: state.uri.queryParameters[AuthRoutes.tokenParam],
          ),
        ),
      ),
      GoRoute(
        path: '/bay/:id',
        pageBuilder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return _buildSlideTransitionPage(
            key: state.pageKey,
            child: LockerBayDetailScreen(lockerBayId: id),
          );
        },
      ),
      GoRoute(
        path: '/reservation',
        pageBuilder: (context, state) {
          final locker = state.extra! as Locker;
          return _buildSlideTransitionPage(
            key: state.pageKey,
            child: ReservationFlowScreen(locker: locker),
          );
        },
      ),
      GoRoute(
        path: '/reservation/detail',
        pageBuilder: (context, state) {
          final reservation = state.extra! as Reservation;
          return _buildSlideTransitionPage(
            key: state.pageKey,
            child: ReservationDetailScreen(reservation: reservation),
          );
        },
      ),
      GoRoute(
        path: '/profile/edit',
        pageBuilder: (context, state) => _buildSlideTransitionPage(
          key: state.pageKey,
          child: const EditProfileScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, state) => const MapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservations',
                builder: (context, state) => const ReservationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

CustomTransitionPage<void> _buildSlideTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: FadeTransition(
          opacity: Tween<double>(begin: 0.5, end: 1).animate(curvedAnimation),
          child: child,
        ),
      );
    },
  );
}

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(LucideIcons.home),
              selectedIcon: const Icon(LucideIcons.home),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(LucideIcons.mapPin),
              selectedIcon: const Icon(LucideIcons.mapPin),
              label: l10n.map,
            ),
            NavigationDestination(
              icon: const Icon(LucideIcons.calendarCheck),
              selectedIcon: const Icon(LucideIcons.calendarCheck),
              label: l10n.reservations,
            ),
            NavigationDestination(
              icon: const Icon(LucideIcons.userCircle2),
              selectedIcon: const Icon(LucideIcons.userCircle2),
              label: l10n.profile,
            ),
          ],
        ),
      ),
    );
  }
}
