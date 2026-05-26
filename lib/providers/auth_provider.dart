import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

/// Single source of truth for authentication state.
/// Emits `AsyncValue<User?>` — loading during operations, data(user) when
/// authenticated, data(null) when logged out, error on failures.
///
/// Per user decision: single AuthNotifier, NOT split across multiple providers.
/// Errors flow through AsyncValue — no separate error stream.
final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<User?> {
  late AuthService _authService;
  static final _log = Logger('AuthNotifier');

  @override
  FutureOr<User?> build() async {
    _authService = ref.watch(authServiceProvider);

    final session = _authService.currentSession;

    // No session — user must log in
    if (session == null) return null;

    // Session exists but may be expired (pitfall: always check isExpired)
    if (session.isExpired) {
      try {
        final refreshed = await _authService.refreshSession();
        return refreshed.user;
      } catch (_) {
        // Refresh failed — sign out and force re-login
        await _authService.signOut();
        return null;
      }
    }

    // Session is valid
    return session.user;
  }

  Future<void> signUp(String email, String password) async {
    // Guard against double-tap
    if (state.isLoading) return;
    _log.info('🔐 AuthNotifier.signUp: starting for $email');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await _authService.signUp(email, password);
      if (response.user == null) {
        throw Exception('Sign-up succeeded but returned null user');
      }
      _log.info('🔐 AuthNotifier.signUp: complete, user ${response.user!.id}');
      return response.user;
    });
    if (state.hasError) {
      _log.severe('🔐 AuthNotifier.signUp: error — ${state.error}', state.error, state.stackTrace);
    }
  }

  Future<void> signIn(String email, String password) async {
    if (state.isLoading) return;
    _log.info('🔐 AuthNotifier.signIn: starting for $email');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await _authService.signIn(email, password);
      if (response.user == null) {
        throw Exception('Sign-in succeeded but returned null user');
      }
      _log.info('🔐 AuthNotifier.signIn: complete, user ${response.user!.id}');
      return response.user;
    });
    if (state.hasError) {
      _log.severe('🔐 AuthNotifier.signIn: error — ${state.error}', state.error, state.stackTrace);
    }
  }

  Future<void> signOut() async {
    if (state.isLoading) return;
    _log.info('🔐 AuthNotifier.signOut: starting');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _authService.signOut();
      _log.info('🔐 AuthNotifier.signOut: complete');
      return null;
    });
    if (state.hasError) {
      _log.severe('🔐 AuthNotifier.signOut: error — ${state.error}', state.error, state.stackTrace);
    }
  }

  Future<void> resetPassword(String email) async {
    _log.info('🔐 AuthNotifier.resetPassword: starting for $email');
    // Does not change login state — just sends email
    final result = await AsyncValue.guard(() => _authService.resetPassword(email));
    if (result.hasError) {
      _log.severe('🔐 AuthNotifier.resetPassword: error — ${result.error}', result.error, result.stackTrace);
    } else {
      _log.info('🔐 AuthNotifier.resetPassword: complete');
    }
  }

  Future<void> signInWithOAuth(OAuthProvider provider) async {
    if (state.isLoading) return;
    _log.info('🔐 AuthNotifier.signInWithOAuth: starting for $provider');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _authService.signInWithOAuth(provider);
      // OAuth completes via deep link + onAuthStateChange
      // Return current user (stream update will re-trigger build)
      final user = _authService.currentUser;
      _log.info('🔐 AuthNotifier.signInWithOAuth: complete, user ${user?.id}');
      return user;
    });
    if (state.hasError) {
      _log.severe('🔐 AuthNotifier.signInWithOAuth: error — ${state.error}', state.error, state.stackTrace);
    }
  }
}
