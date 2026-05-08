// Tests for SplashScreen — covers AUTH-04 (session persists across restarts)
// Production code: lib/screens/splash_screen.dart (created in plan 01-03)

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SplashScreen', () {
    testWidgets(
      'shows loading indicator when auth state is loading',
      (tester) async {
        expect(true, isTrue);
      },
      skip: true, // Wave 0 stub — implement in plan 01-03
    );

    testWidgets(
      'routes to home when user is authenticated',
      (tester) async {
        expect(true, isTrue);
      },
      skip: true, // Wave 0 stub — implement in plan 01-03
    );

    testWidgets(
      'routes to login when user is not authenticated',
      (tester) async {
        expect(true, isTrue);
      },
      skip: true, // Wave 0 stub — implement in plan 01-03
    );
  });
}
