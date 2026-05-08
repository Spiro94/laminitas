import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/password_reset_screen.dart';
import '../screens/splash_screen.dart';

// Route name constants — use these instead of magic strings
const String routeSplash = '/';
const String routeLogin = '/login';
const String routeSignup = '/signup';
const String routePasswordReset = '/password-reset';
const String routeHome = '/home';
const String routeAlbum = '/album';

/// GoRouter instance. Uses ref.read(authProvider) for redirect logic.
/// Redirect fires every time authProvider state changes (via refreshListenable).
GoRouter createAppRouter(Ref ref) {
  return GoRouter(
    initialLocation: routeSplash,
    redirect: (context, state) {
      final authState = ref.read(authProvider);

      // Still loading — stay on splash
      if (authState.isLoading) return routeSplash;

      final isAuthenticated = authState.value != null;
      final isOnAuthRoute = state.matchedLocation == routeLogin ||
          state.matchedLocation == routeSignup ||
          state.matchedLocation == routePasswordReset ||
          state.matchedLocation == routeSplash;

      // Authenticated user trying to access auth routes → redirect to home
      if (isAuthenticated && isOnAuthRoute) return routeHome;

      // Unauthenticated user trying to access protected routes → redirect to login
      if (!isAuthenticated && !isOnAuthRoute) return routeLogin;

      // No redirect needed
      return null;
    },
    refreshListenable: _AuthStateNotifier(ref),
    routes: [
      GoRoute(
        path: routeSplash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: routeLogin,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: routeSignup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: routePasswordReset,
        builder: (context, state) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: routeHome,
        // Placeholder home — replaced by plan 01-05 with album UI
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => Scaffold(
            appBar: AppBar(
              title: const Text('Laminitas'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: 'Log out',
                  onPressed: () => ref.read(authProvider.notifier).signOut(),
                ),
              ],
            ),
            body: const Center(child: Text('Album view — plan 01-05')),
          ),
        ),
      ),
      GoRoute(
        path: routeAlbum,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Album — plan 01-05')),
        ),
      ),
    ],
  );
}

/// ChangeNotifier that triggers GoRouter refresh when authProvider changes.
class _AuthStateNotifier extends ChangeNotifier {
  _AuthStateNotifier(Ref ref) {
    ref.listen(authProvider, (prev, next) => notifyListeners());
  }
}

/// Provider for the GoRouter instance. Scoped to Riverpod.
final appRouterProvider = Provider<GoRouter>((ref) {
  return createAppRouter(ref);
});
