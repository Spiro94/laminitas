import 'dart:developer' as developer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/supabase_config.dart';
import '../providers/supabase_provider.dart';

/// Wraps Supabase auth calls. Injected into AuthNotifier via Riverpod.
/// Keeping auth calls here makes AuthNotifier testable without
/// needing to mock Supabase.instance (which is a static singleton).
class AuthService {
  final SupabaseClient _client;
  const AuthService(this._client);

  GoTrueClient get _auth => _client.auth;

  Session? get currentSession => _auth.currentSession;
  User? get currentUser => _auth.currentUser;

  Future<AuthResponse> signUp(String email, String password) async {
    try {
      developer.log('🔄 signUp: starting for $email', name: 'auth');
      final response = await _auth.signUp(email: email, password: password);
      developer.log('✅ signUp: success — user ${response.user?.id}', name: 'auth');
      return response;
    } catch (e, st) {
      developer.log('❌ signUp failed: $e', stackTrace: st, name: 'auth');
      rethrow;
    }
  }

  Future<AuthResponse> signIn(String email, String password) async {
    try {
      developer.log('🔄 signIn: starting for $email', name: 'auth');
      final response = await _auth.signInWithPassword(email: email, password: password);
      developer.log('✅ signIn: success — user ${response.user?.id}', name: 'auth');
      return response;
    } catch (e, st) {
      developer.log('❌ signIn failed: $e', stackTrace: st, name: 'auth');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      developer.log('🔄 signOut: starting', name: 'auth');
      await _auth.signOut();
      developer.log('✅ signOut: success', name: 'auth');
    } catch (e, st) {
      developer.log('❌ signOut failed: $e', stackTrace: st, name: 'auth');
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      developer.log('🔄 resetPassword: starting for $email', name: 'auth');
      await _auth.resetPasswordForEmail(email, redirectTo: deepLinkRedirectUrl);
      developer.log('✅ resetPassword: email sent', name: 'auth');
    } catch (e, st) {
      developer.log('❌ resetPassword failed: $e', stackTrace: st, name: 'auth');
      rethrow;
    }
  }

  Future<AuthResponse> refreshSession() async {
    try {
      developer.log('🔄 refreshSession: starting', name: 'auth');
      final response = await _auth.refreshSession();
      developer.log('✅ refreshSession: success', name: 'auth');
      return response;
    } catch (e, st) {
      developer.log('❌ refreshSession failed: $e', stackTrace: st, name: 'auth');
      rethrow;
    }
  }

  Future<bool> signInWithOAuth(OAuthProvider provider) async {
    try {
      developer.log('🔄 signInWithOAuth: starting for ${provider.name}', name: 'auth');
      final result = await _auth.signInWithOAuth(provider, redirectTo: deepLinkRedirectUrl);
      developer.log('✅ signInWithOAuth: browser launched', name: 'auth');
      return result;
    } catch (e, st) {
      developer.log('❌ signInWithOAuth failed: $e', stackTrace: st, name: 'auth');
      rethrow;
    }
  }

  Stream<AuthState> get onAuthStateChange {
    developer.log('📡 onAuthStateChange: stream subscribed', name: 'auth');
    return _auth.onAuthStateChange;
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});
