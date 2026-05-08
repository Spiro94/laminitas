import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Mock SupabaseClient for use in unit and widget tests.
class MockSupabaseClient extends Mock implements SupabaseClient {}

/// Mock GoTrueClient (Supabase auth client) for use in unit tests.
class MockGoTrueClient extends Mock implements GoTrueClient {}

/// Fake AuthResponse for use with mocktail when() stubs.
class FakeAuthResponse extends Fake implements AuthResponse {}

/// Fake Session for session state stubs.
class FakeSession extends Fake implements Session {}

/// Fake User for auth state stubs.
class FakeUser extends Fake implements User {}
