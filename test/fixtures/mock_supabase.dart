import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:laminitas/services/auth_service.dart';
import 'package:laminitas/services/album_service.dart';

/// Mock SupabaseClient for use in unit and widget tests.
class MockSupabaseClient extends Mock implements SupabaseClient {}

/// Mock GoTrueClient (Supabase auth client) for use in unit tests.
class MockGoTrueClient extends Mock implements GoTrueClient {}

/// Fake AuthResponse for use with mocktail when() stubs.
class FakeAuthResponse extends Fake implements AuthResponse {}

/// Mock Session for session state stubs (needs Mock so when() can stub getters).
class FakeSession extends Mock implements Session {}

/// Fake User for auth state stubs.
class FakeUser extends Fake implements User {}

/// Mock AuthService for use in unit tests.
/// Use this instead of mocking SupabaseClient directly.
class MockAuthService extends Mock implements AuthService {}

/// Mock AlbumService for use in widget tests.
class MockAlbumService extends Mock implements AlbumService {}
