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

  Future<AuthResponse> signUp(String email, String password) =>
      _auth.signUp(email: email, password: password);

  Future<AuthResponse> signIn(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();

  Future<void> resetPassword(String email) =>
      _auth.resetPasswordForEmail(
        email,
        redirectTo: deepLinkRedirectUrl,
      );

  Future<AuthResponse> refreshSession() => _auth.refreshSession();

  Future<bool> signInWithOAuth(OAuthProvider provider) =>
      _auth.signInWithOAuth(
        provider,
        redirectTo: deepLinkRedirectUrl,
      );

  Stream<AuthState> get onAuthStateChange => _auth.onAuthStateChange;
}

final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});
