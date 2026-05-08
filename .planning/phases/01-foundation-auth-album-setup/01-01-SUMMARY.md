---
phase: 01-foundation-auth-album-setup
plan: 01
subsystem: project-bootstrap
tags: [flutter, supabase, riverpod, material3, test-scaffolds]
dependency_graph:
  requires: []
  provides: [pubspec-deps, app-skeleton, supabase-config, material3-theme, test-fixtures]
  affects: [01-02, 01-03, 01-04, 01-05]
tech_stack:
  added:
    - supabase_flutter ^2.4.0
    - flutter_riverpod ^3.0.0
    - riverpod_annotation ^4.0.0
    - go_router ^14.0.0
    - freezed_annotation ^3.0.0
    - json_annotation ^4.9.0
    - build_runner ^2.4.0
    - riverpod_generator ^4.0.0
    - freezed ^3.0.0
    - json_serializable ^6.8.0
    - riverpod_lint ^3.0.0
    - mocktail ^1.0.0
  patterns:
    - ProviderScope wrapping MaterialApp for Riverpod state management
    - Material 3 ColorScheme.fromSeed with FIFA blue (#1D4ED8)
    - Wave 0 skip-stub pattern for TDD scaffolding
key_files:
  created:
    - pubspec.yaml
    - lib/constants/supabase_config.dart
    - lib/constants/theme.dart
    - lib/main.dart
    - test/fixtures/mock_supabase.dart
    - test/providers/auth_provider_test.dart
    - test/screens/splash_screen_test.dart
    - test/screens/album_selection_test.dart
    - test/widgets/album_progress_test.dart
    - test/screens/album_view_test.dart
    - test/services/album_service_test.dart
  modified: []
decisions:
  - "Dropped riverpod_test: incompatible with riverpod_annotation ^4.0.0 (requires riverpod 3.x but riverpod_test requires 2.x)"
  - "Used newer package versions: riverpod_annotation ^4.0.0, freezed ^3.0.0, go_router ^14.0.0 vs plan-specified ^3.0.0, ^2.0.0, ^13.0.0"
  - "mocktail alone sufficient for testing without riverpod_test"
metrics:
  duration: ~5min (continuation of prior session work)
  completed: 2026-05-08
  tasks_completed: 3
  files_created: 11
---

# Phase 1 Plan 01: Bootstrap and Test Scaffolds Summary

Flutter project bootstrapped with all required dependencies (supabase_flutter, flutter_riverpod, riverpod_annotation, go_router, freezed, mocktail), Material 3 FIFA-blue theme, Supabase init stub in main.dart, and 7 Wave 0 test scaffolds with skip stubs ready for Wave 1 implementation.

## Tasks Completed

| Task | Description | Commit | Status |
|------|-------------|--------|--------|
| 1 | Install all dependencies and configure pubspec.yaml | da6b8ce | Complete |
| 2 | Create app skeleton — Supabase config, Material 3 theme, main.dart stub | e76d366 | Complete |
| 3 | Create Wave 0 test scaffolds — mocks and failing test stubs | e76d366 | Complete |

## What Was Built

### Task 1: Dependencies

`pubspec.yaml` configured with 7 production dependencies and 6 dev dependencies. `flutter pub get` resolves 120+ packages successfully.

### Task 2: App Skeleton

- `lib/constants/supabase_config.dart` — placeholder URL, anon key, deep link scheme/redirect URL constants
- `lib/constants/theme.dart` — Material 3 ThemeData with ColorScheme.fromSeed (FIFA blue #1D4ED8), centered AppBar, outlined InputDecoration, full-width ElevatedButton
- `lib/main.dart` — WidgetsFlutterBinding.ensureInitialized, Supabase.initialize with config constants, ProviderScope wrapping LaminitasApp with MaterialApp

### Task 3: Test Scaffolds

Seven test files created under `test/` with all tests marked `skip` (Wave 0 stubs):
- `test/fixtures/mock_supabase.dart` — MockSupabaseClient, MockGoTrueClient, FakeAuthResponse, FakeSession, FakeUser using mocktail
- `test/providers/auth_provider_test.dart` — 8 tests for AuthNotifier (signUp, signIn, signOut, session restore, double-tap guard)
- `test/screens/splash_screen_test.dart` — 3 tests for routing based on auth state
- `test/screens/album_selection_test.dart` — 2 tests for album selection UI
- `test/widgets/album_progress_test.dart` — 3 tests for progress percentage display
- `test/screens/album_view_test.dart` — 3 tests for team/sticker list structure
- `test/services/album_service_test.dart` — 2 tests for Supabase data fetching

`flutter test test/ --reporter=compact` exits 0 with 21 tests skipped, 0 failures.

## Verification Results

- `flutter analyze lib/main.dart lib/constants/`: No issues found
- `flutter test test/`: All tests skipped, 0 failures, exits 0
- `flutter pub get`: Resolves successfully

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Removed riverpod_test — incompatible with riverpod 3.x ecosystem**
- **Found during:** Task 1 dependency verification
- **Issue:** Plan specifies `riverpod_test: ^3.0.0` but no such version exists; all versions of riverpod_test require `riverpod ^2.x` which conflicts with `riverpod_annotation ^4.0.0` (requires riverpod 3.x)
- **Fix:** Removed riverpod_test from dev_dependencies; mocktail alone is sufficient for mock-based testing
- **Files modified:** pubspec.yaml
- **Impact:** No test functionality lost — mocktail provides all needed mock infrastructure; riverpod_test helpers are not used in Wave 0 stubs

**2. [Rule 1 - Compatible] Newer package versions than plan specified**
- **Found during:** Initial project setup (prior session)
- **Issue:** Plan specified riverpod_annotation ^3.0.0, freezed ^2.0.0, go_router ^13.0.0; project was initialized with newer compatible versions (^4.0.0, ^3.0.0, ^14.0.0 respectively)
- **Fix:** Accepted newer versions — they provide the same APIs with improvements
- **Files modified:** pubspec.yaml

## Self-Check: PASSED

- pubspec.yaml: FOUND with all required dependencies
- lib/constants/supabase_config.dart: FOUND with supabaseUrl, supabaseAnonKey, deepLinkScheme, deepLinkRedirectUrl
- lib/constants/theme.dart: FOUND with useMaterial3: true
- lib/main.dart: FOUND with ProviderScope and Supabase.initialize
- test/fixtures/mock_supabase.dart: FOUND
- test/providers/auth_provider_test.dart: FOUND
- test/screens/splash_screen_test.dart: FOUND
- test/screens/album_selection_test.dart: FOUND
- test/widgets/album_progress_test.dart: FOUND
- test/screens/album_view_test.dart: FOUND
- test/services/album_service_test.dart: FOUND
- Commit da6b8ce: FOUND (chore(01-01): install all dependencies)
- Commit e76d366: FOUND (first commit with skeleton + test scaffolds)
