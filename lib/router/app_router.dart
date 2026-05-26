import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/password_reset_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/album/album_selection_screen.dart';
import '../screens/album/album_view_screen.dart';
import '../screens/search_screen.dart';
import '../screens/statistics_screen.dart';
import '../screens/trade_selection_screen.dart';
import '../providers/album_provider.dart';

// Route name constants — use these instead of magic strings
const String routeSplash = '/';
const String routeLogin = '/login';
const String routeSignup = '/signup';
const String routePasswordReset = '/password-reset';
const String routeHome = '/home';
const String routeAlbumSelection = '/album-selection';
const String routeSearch = '/search';
const String routeStats = '/stats';
const String routeTrade = '/trade';
const String routeAlbum = '/album';

/// GoRouter instance. Uses ref.read(authProvider) for redirect logic.
/// Redirect fires every time authProvider state changes (via refreshListenable).
GoRouter createAppRouter(Ref ref) {
  return GoRouter(
    initialLocation: routeSplash,
    redirect: (context, state) {
      final authState = ref.read(authProvider);

      final isOnAuthRoute = state.matchedLocation == routeLogin ||
          state.matchedLocation == routeSignup ||
          state.matchedLocation == routePasswordReset;

      // Still loading — stay on auth routes so spinner shows; otherwise hold on splash
      if (authState.isLoading) return isOnAuthRoute ? null : routeSplash;

      final isAuthenticated = authState.value != null;

      if (isAuthenticated) {
        // Authenticated user trying to access auth routes → redirect to home
        if (isOnAuthRoute) return routeHome;

        // Check if user has an album
        final albumState = ref.read(albumProvider);
        if (albumState.hasValue &&
            albumState.value == null &&
            state.matchedLocation != routeAlbumSelection) {
          return routeAlbumSelection;
        }

        // Redirect away from selection if already has album
        if (albumState.hasValue &&
            albumState.value != null &&
            state.matchedLocation == routeAlbumSelection) {
          return routeHome;
        }
      }

      // Unauthenticated user trying to access protected routes → redirect to login
      if (!isAuthenticated && !isOnAuthRoute) return routeLogin;

      // Unauthenticated user on splash screen → redirect to login once loading completes
      if (!isAuthenticated && state.matchedLocation == routeSplash) {
        return routeLogin;
      }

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
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: routeAlbumSelection,
        builder: (context, state) => const AlbumSelectionScreen(),
      ),
      GoRoute(
        path: routeAlbum,
        builder: (context, state) => const AlbumViewScreen(),
      ),
GoRoute(
  path: routeSearch,
  builder: (context, state) => const SearchScreen(),
),
GoRoute(
  path: routeStats,
  builder: (context, state) => const StatisticsScreen(),
),
GoRoute(
  path: routeTrade,
  builder: (context, state) => const TradeSelectionScreen(),
),
    ],
  );
}

/// ChangeNotifier that triggers GoRouter refresh when authProvider changes.
class _AuthStateNotifier extends ChangeNotifier {
  _AuthStateNotifier(Ref ref) {
    ref.listen(authProvider, (prev, next) => notifyListeners());
    ref.listen(albumProvider, (prev, next) => notifyListeners());
  }
}

/// Provider for the GoRouter instance. Scoped to Riverpod.
final appRouterProvider = Provider<GoRouter>((ref) {
  return createAppRouter(ref);
});
