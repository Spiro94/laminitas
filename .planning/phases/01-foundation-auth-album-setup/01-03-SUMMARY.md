---
phase: 01-foundation-auth-album-setup
plan: "03"
subsystem: auth
tags: [auth, riverpod, supabase, go_router, tdd]
dependency_graph:
  requires: [01-01]
  provides: [authProvider, AuthNotifier, AuthService, appRouterProvider, SplashScreen]
  affects: [01-04, 01-05]
tech_stack:
  added: []
  patterns:
    - AsyncNotifier<User?> as single source of truth for auth state
    - AuthService injection pattern for testability (avoids mocking Supabase.instance)
    - ChangeNotifier bridge (_AuthStateNotifier) to trigger GoRouter refresh from Riverpod
    - LoadingAuthNotifier subclass pattern for SplashScreen widget tests
key_files:
  created:
    - lib/providers/supabase_provider.dart
    - lib/services/auth_service.dart
    - lib/providers/auth_provider.dart
    - lib/screens/splash_screen.dart
    - lib/router/app_router.dart
  modified:
    - lib/main.dart
    - test/providers/auth_provider_test.dart
    - test/screens/splash_screen_test.dart
    - test/fixtures/mock_supabase.dart
decisions:
  - "FakeSession changed from Fake to Mock so mocktail can stub getters during when() registration"
  - "signInWithOAuth returns Future<bool> not Future<AuthResponse> in supabase_flutter v2"
  - "Riverpod 3.x uses .value instead of .valueOrNull on AsyncValue"
  - "LoadingAuthNotifier subclass used in splash tests instead of overrideWith closure (type safety)"
metrics:
  duration_seconds: 260
  completed_date: "2026-05-08"
  tasks_completed: 2
  files_created: 5
  files_modified: 4
---

# Phase 1 Plan 3: Auth State Management — Summary

**One-liner:** Single `AsyncNotifier<User?>` auth backbone with `AuthService` injection, `isExpired` session check, double-tap guard, and GoRouter redirects wired into `MaterialApp.router`.

## What Was Built

### Task 1: AuthService, supabase_provider, AuthNotifier

- `lib/providers/supabase_provider.dart`: `supabaseClientProvider` exposes `Supabase.instance.client` as an overridable Riverpod `Provider<SupabaseClient>`.
- `lib/services/auth_service.dart`: `AuthService` class wraps all `GoTrueClient` calls (signUp, signIn, signOut, resetPassword, refreshSession, signInWithOAuth). `authServiceProvider` injects it via Riverpod.
- `lib/providers/auth_provider.dart`: `AuthNotifier extends AsyncNotifier<User?>` with:
  - `build()` checks `session.isExpired` and calls `refreshSession()` on startup; signs out and returns null on refresh failure (AUTH-04)
  - `signIn`, `signUp`, `signOut` all guard against double-tap with `if (state.isLoading) return`
  - `resetPassword` and `signInWithOAuth` implemented without changing auth state directly

### Task 2: GoRouter, SplashScreen, main.dart

- `lib/screens/splash_screen.dart`: `ConsumerWidget` showing `CircularProgressIndicator` + "Loading Laminitas..." during auth init. GoRouter handles all routing decisions.
- `lib/router/app_router.dart`: `createAppRouter(Ref)` builds `GoRouter` with:
  - Redirect logic: loading → `/`, authenticated on auth route → `/home`, unauthenticated on protected route → `/login`
  - `_AuthStateNotifier` bridges Riverpod `authProvider` changes to GoRouter `refreshListenable`
  - All placeholder routes defined: `/login`, `/signup`, `/password-reset`, `/home`, `/album`
  - `appRouterProvider` scopes router to Riverpod
- `lib/main.dart`: Updated to `ConsumerWidget` using `MaterialApp.router(routerConfig: ref.watch(appRouterProvider))`

## Tests

| File | Tests | Result |
|------|-------|--------|
| test/providers/auth_provider_test.dart | 8 | PASS |
| test/screens/splash_screen_test.dart | 3 | PASS |
| **Total** | **11** | **11/11** |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] `FakeSession` changed from `Fake` to `Mock`**
- **Found during:** Task 1 test execution
- **Issue:** `FakeSession extends Fake` throws `UnimplementedError` when mocktail calls `isExpired` during `when()` stub registration (before the stub is set up)
- **Fix:** Changed `FakeSession` to `extends Mock` so mocktail can intercept property access during stub setup
- **Files modified:** test/fixtures/mock_supabase.dart
- **Commit:** e8cfe96

**2. [Rule 1 - Bug] `signInWithOAuth` return type corrected to `Future<bool>`**
- **Found during:** Task 1 implementation
- **Issue:** Plan showed `Future<AuthResponse>` but `supabase_flutter` v2 `signInWithOAuth` actually returns `Future<bool>`
- **Fix:** Updated `AuthService.signInWithOAuth` return type to `Future<bool>`; updated `AuthNotifier.signInWithOAuth` to discard the return value
- **Files modified:** lib/services/auth_service.dart, lib/providers/auth_provider.dart
- **Commit:** e8cfe96

**3. [Rule 1 - Bug] `valueOrNull` renamed to `.value` in Riverpod 3.x**
- **Found during:** Task 1 test execution
- **Issue:** Plan used `AsyncValue.valueOrNull` but Riverpod 3.1.0 exposes `.value` (returns null when not in data state) — `valueOrNull` no longer exists
- **Fix:** Replaced all `valueOrNull` with `.value` in test file and `app_router.dart`
- **Files modified:** test/providers/auth_provider_test.dart, lib/router/app_router.dart
- **Commit:** e8cfe96, 115ff98

**4. [Rule 1 - Bug] Splash screen test override pattern fixed for type safety**
- **Found during:** Task 2 test writing
- **Issue:** Plan used `authProvider.overrideWith(() => _LoadingAuthNotifier())` but `overrideWith` requires a factory returning `AuthNotifier` exactly — an anonymous class can't be implicitly cast
- **Fix:** Extracted `LoadingAuthNotifier extends AuthNotifier` as a named class; used `authProvider.overrideWith(LoadingAuthNotifier.new)`
- **Files modified:** test/screens/splash_screen_test.dart
- **Commit:** 115ff98

## Commits

| Hash | Message |
|------|---------|
| e8cfe96 | feat(01-03): implement AuthService, supabase_provider, and AuthNotifier |
| 115ff98 | feat(01-03): implement GoRouter, SplashScreen, and wire into main.dart |
