import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    developer.log('🔐 AuthNotifier.signUp: starting', name: 'auth.notifier');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await _authService.signUp(email, password);
      if (response.user == null) {
        throw Exception('Sign-up succeeded but returned null user');
      }
      developer.log('🔐 AuthNotifier.signUp: complete, user ${response.user!.id}', name: 'auth.notifier');
      return response.user;
    });
    if (state.hasError) {
      developer.log('🔐 AuthNotifier.signUp: error — ${state.error}', name: 'auth.notifier');
    }
  }

  Future<void> signIn(String email, String password) async {
    if (state.isLoading) return;
    developer.log('🔐 AuthNotifier.signIn: starting', name: 'auth.notifier');
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await _authService.signIn(email, password);
      if (response.user == null) {
        throw Exception('Sign-in succeeded but returned null user');
      }
      developer.log('🔐 AuthNotifier.signIn: complete, user ${response.user!.id}', name: 'auth.notifier');
      return response.user;
    });
    if (state.hasError) {
      developer.log('🔐 AuthNotifier.signIn: error — ${state.error}', name: 'auth.notifier');
    }
  }

  Future<void> signOut() async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _authService.signOut();
      return null;
    });
  }

  Future<void> resetPassword(String email) async {
    // Does not change login state — just sends email
    await AsyncValue.guard(() => _authService.resetPassword(email));
  }

  Future<void> signInWithOAuth(OAuthProvider provider) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _authService.signInWithOAuth(provider);
      // OAuth completes via deep link + onAuthStateChange
      // Return current user (stream update will re-trigger build)
      return _authService.currentUser;
    });
  }
}
