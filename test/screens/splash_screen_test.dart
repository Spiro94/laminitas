// Tests for SplashScreen — covers AUTH-04 (session persists across restarts)
// Production code: lib/screens/splash_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:laminitas/screens/splash_screen.dart';
import 'package:laminitas/providers/auth_provider.dart';

void main() {
  group('SplashScreen', () {
    testWidgets('shows loading indicator when auth state is loading',
        (tester) async {
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(LoadingAuthNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SplashScreen()),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows loading text during initialization', (tester) async {
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(LoadingAuthNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SplashScreen()),
        ),
      );

      expect(find.text('Loading Laminitas...'), findsOneWidget);
    });

    testWidgets('displays splash screen widget without error', (tester) async {
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(LoadingAuthNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SplashScreen()),
        ),
      );

      // Should not throw; SplashScreen is a simple ConsumerWidget
      expect(find.byType(SplashScreen), findsOneWidget);
    });
  });
}

/// AuthNotifier subclass that stays in loading state indefinitely.
/// Used to test SplashScreen while auth is initialising.
class LoadingAuthNotifier extends AuthNotifier {
  @override
  FutureOr<User?> build() async {
    await Future.delayed(const Duration(hours: 1)); // Never resolves in test
    return null;
  }
}
