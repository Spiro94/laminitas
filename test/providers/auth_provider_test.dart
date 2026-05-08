// Tests for AuthNotifier — covers AUTH-01, AUTH-02, AUTH-04, AUTH-05
// Production code: lib/providers/auth_provider.dart (created in plan 01-03)

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthNotifier', () {
    test(
      'signUp: emits loading then data(user) on success',
      () async {
        // TODO: implement in plan 01-03 when auth_provider.dart exists
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'signIn: emits loading then data(user) on success',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'signIn: emits loading then error on invalid credentials',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'signOut: emits loading then data(null)',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'build: returns existing user when session is valid (AUTH-04)',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'build: refreshes session when expired and returns user',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'build: returns null and signs out when refresh fails',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );

    test(
      'double-tap guard: ignores signIn call when already loading',
      () async {
        expect(true, isTrue);
      },
      skip: 'Wave 0 stub — implement in plan 01-03',
    );
  });
}
