// Tests for AuthNotifier — covers AUTH-01, AUTH-02, AUTH-04, AUTH-05
// Production code: lib/providers/auth_provider.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:laminitas/providers/auth_provider.dart';
import 'package:laminitas/services/auth_service.dart';
import '../fixtures/mock_supabase.dart';

void main() {
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    // Default: no existing session
    when(() => mockAuthService.currentSession).thenReturn(null);
    when(() => mockAuthService.currentUser).thenReturn(null);
  });

  ProviderContainer makeContainer() {
    return ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(mockAuthService),
      ],
    );
  }

  group('AuthNotifier', () {
    test('signUp: emits loading then data(user) on success', () async {
      final fakeUser = FakeUser();
      when(() => mockAuthService.signUp('a@b.com', 'pass'))
          .thenAnswer((_) async => AuthResponse(user: fakeUser, session: null));

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(authProvider.future);
      await container.read(authProvider.notifier).signUp('a@b.com', 'pass');

      expect(container.read(authProvider).value, fakeUser);
    });

    test('signIn: emits loading then data(user) on success', () async {
      final fakeUser = FakeUser();
      when(() => mockAuthService.signIn('a@b.com', 'pass'))
          .thenAnswer((_) async => AuthResponse(user: fakeUser, session: null));

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(authProvider.future);
      await container.read(authProvider.notifier).signIn('a@b.com', 'pass');

      expect(container.read(authProvider).value, fakeUser);
    });

    test('signIn: emits loading then error on invalid credentials', () async {
      when(() => mockAuthService.signIn(any(), any()))
          .thenThrow(AuthException('Invalid login credentials'));

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(authProvider.future);
      await container.read(authProvider.notifier).signIn('a@b.com', 'wrong');

      expect(container.read(authProvider).hasError, isTrue);
    });

    test('signOut: emits loading then data(null)', () async {
      when(() => mockAuthService.signOut()).thenAnswer((_) async {});

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(authProvider.future);
      await container.read(authProvider.notifier).signOut();

      expect(container.read(authProvider).value, isNull);
      expect(container.read(authProvider).hasError, isFalse);
    });

    test('build: returns existing user when session is valid (AUTH-04)',
        () async {
      final fakeUser = FakeUser();
      final fakeSession = FakeSession();
      when(() => fakeSession.isExpired).thenReturn(false);
      when(() => fakeSession.user).thenReturn(fakeUser);
      when(() => mockAuthService.currentSession).thenReturn(fakeSession);

      final container = makeContainer();
      addTearDown(container.dispose);

      final user = await container.read(authProvider.future);
      expect(user, fakeUser);
    });

    test('build: refreshes session when expired and returns user', () async {
      final fakeUser = FakeUser();
      final fakeSession = FakeSession();
      when(() => fakeSession.isExpired).thenReturn(true);
      when(() => mockAuthService.currentSession).thenReturn(fakeSession);
      when(() => mockAuthService.refreshSession())
          .thenAnswer((_) async => AuthResponse(user: fakeUser, session: null));

      final container = makeContainer();
      addTearDown(container.dispose);

      final user = await container.read(authProvider.future);
      expect(user, fakeUser);
    });

    test('build: returns null and signs out when refresh fails', () async {
      final fakeSession = FakeSession();
      when(() => fakeSession.isExpired).thenReturn(true);
      when(() => mockAuthService.currentSession).thenReturn(fakeSession);
      when(() => mockAuthService.refreshSession())
          .thenThrow(AuthException('Refresh token expired'));
      when(() => mockAuthService.signOut()).thenAnswer((_) async {});

      final container = makeContainer();
      addTearDown(container.dispose);

      final user = await container.read(authProvider.future);
      expect(user, isNull);
      verify(() => mockAuthService.signOut()).called(1);
    });

    test('double-tap guard: ignores signIn call when already loading',
        () async {
      // Simulate slow signIn
      when(() => mockAuthService.signIn(any(), any())).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return AuthResponse(user: FakeUser(), session: null);
      });

      final container = makeContainer();
      addTearDown(container.dispose);

      await container.read(authProvider.future);

      // Fire two signIn calls in parallel
      final notifier = container.read(authProvider.notifier);
      final f1 = notifier.signIn('a@b.com', 'pass');
      final f2 = notifier.signIn('a@b.com', 'pass'); // should be ignored

      await Future.wait([f1, f2]);

      // signIn should have been called only once
      verify(() => mockAuthService.signIn(any(), any())).called(1);
    });
  });
}
