---
phase: 01-foundation-auth-album-setup
plan: 05
subsystem: ui
tags: [flutter, riverpod, supabase, go_router, dart]

# Dependency graph
requires:
  - phase: 01-02
    provides: Supabase schema (stickers, albums, user_stickers tables), RLS, seed data
  - phase: 01-03
    provides: supabaseClientProvider, authProvider, GoRouter scaffold
provides:
  - Sticker/Album/UserSticker models with Supabase JSON mapping
  - AlbumService (fetchAlbum, createAlbum, fetchStickers, fetchUserStickers)
  - albumServiceProvider Riverpod provider
  - albumProvider, stickersProvider, userStickersProvider FutureProviders
  - albumProgressProvider (kTotalStickers = 1028 constant)
  - HomeScreen with N/1028 progress display and LinearProgressIndicator
  - AlbumSelectionScreen with "Start 2026 Panini World Cup Collection" button
  - AlbumViewScreen with ExpansionTile per team, Special section sorted last
  - GoRouter wired: /home → HomeScreen, /album-selection → AlbumSelectionScreen, /album → AlbumViewScreen
affects: [02-collection-management, 03-search-insights]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - FutureProvider chaining (userStickersProvider awaits albumProvider.future)
    - Riverpod 3.x .value instead of .valueOrNull for AsyncValue unwrapping
    - ExpansionTile for hierarchical album display (team → sticker slots)
    - withValues(alpha:) instead of deprecated withOpacity() for color opacity

key-files:
  created:
    - lib/models/sticker.dart
    - lib/models/album.dart
    - lib/models/user_sticker.dart
    - lib/services/album_service.dart
    - lib/providers/album_provider.dart
    - lib/screens/album/album_selection_screen.dart
    - lib/screens/album/album_view_screen.dart
    - lib/screens/home_screen.dart
  modified:
    - lib/router/app_router.dart
    - test/fixtures/mock_supabase.dart
    - test/services/album_service_test.dart
    - test/screens/album_selection_test.dart
    - test/widgets/album_progress_test.dart
    - test/screens/album_view_test.dart

key-decisions:
  - "Riverpod 3.x uses .value not .valueOrNull on AsyncValue — applied consistently across all providers"
  - "Flutter deprecates withOpacity(); replaced with withValues(alpha:) throughout album screens"
  - "userStickersProvider chains on albumProvider.future to avoid fetching without album context"
  - "Special team sorted last via explicit sort comparator, not by name; all other teams sorted by first sticker pageOrder"

patterns-established:
  - "Model pattern: fromJson factory with typed casting, equality by id field"
  - "Service pattern: AlbumService takes SupabaseClient, exposed via Provider"
  - "Provider chaining: FutureProvider awaits another FutureProvider via .future"
  - "Screen pattern: ConsumerWidget using ref.watch for async data with .when() handlers"

requirements-completed: [ALBU-01, ALBU-02, ALBU-04, DATA-01, DATA-03]

# Metrics
duration: 4min
completed: 2026-05-08
---

# Phase 01 Plan 05: Album Data Layer and UI Summary

**Supabase-backed album data layer with HomeScreen progress display (N/1028 stickers), AlbumSelectionScreen, and team-organized AlbumViewScreen using ExpansionTile widgets**

## Performance

- **Duration:** 4 min
- **Started:** 2026-05-08T06:07:32Z
- **Completed:** 2026-05-08T06:11:57Z
- **Tasks:** 2 of 2 auto tasks complete (1 checkpoint awaiting human verification)
- **Files modified:** 14

## Accomplishments

- Three Dart models (Sticker, Album, UserSticker) mapping exact Supabase table schemas with fromJson factories
- AlbumService with four Supabase query methods; albumServiceProvider wired to supabaseClientProvider
- Four Riverpod providers: albumProvider, stickersProvider, userStickersProvider, albumProgressProvider with kTotalStickers = 1028
- Three album UI screens fully implemented and wired into GoRouter
- 10 tests passing across 4 test files; 0 analyze issues

## Task Commits

Each task was committed atomically:

1. **Task 1: Sticker/Album/UserSticker models and AlbumService** - `c30c216` (feat)
2. **Task 2: Riverpod album providers and album UI screens** - `4ae9a16` (feat)

## Files Created/Modified

- `lib/models/sticker.dart` - Sticker model with fromJson, number/playerName/team/position/rarity/pageOrder fields
- `lib/models/album.dart` - Album model mapping albums table (id, userId, albumType, name, timestamps)
- `lib/models/user_sticker.dart` - UserSticker model (stickerId FK, ownedCount, notes)
- `lib/services/album_service.dart` - AlbumService + albumServiceProvider
- `lib/providers/album_provider.dart` - albumProvider, stickersProvider, userStickersProvider, albumProgressProvider, kTotalStickers=1028
- `lib/screens/album/album_selection_screen.dart` - "Start 2026 Panini World Cup Collection" button, calls createAlbum then navigates /home
- `lib/screens/album/album_view_screen.dart` - ExpansionTile per team, _StickerSlotTile for each slot, Special sorted last
- `lib/screens/home_screen.dart` - Progress card with "N/1028 stickers (X%)" and LinearProgressIndicator, logout action
- `lib/router/app_router.dart` - Added routeAlbumSelection, wired /home → HomeScreen, /album-selection → AlbumSelectionScreen, /album → AlbumViewScreen
- `test/fixtures/mock_supabase.dart` - Added MockAlbumService
- `test/services/album_service_test.dart` - 2 passing unit tests for Sticker/UserSticker fromJson
- `test/screens/album_selection_test.dart` - 2 passing widget tests
- `test/widgets/album_progress_test.dart` - 3 passing progress calculation tests
- `test/screens/album_view_test.dart` - 3 passing sticker grouping tests

## Decisions Made

- Riverpod 3.x `.value` used instead of `.valueOrNull` (removed in 3.x) — consistent with Plan 01-03 decision
- Flutter `withValues(alpha:)` replaces deprecated `withOpacity()` throughout album screens
- `userStickersProvider` awaits `albumProvider.future` directly to avoid fetching without a valid album ID
- Special team sorted last using an explicit comparator; other teams sorted by their first sticker's `pageOrder` to mirror physical album page order

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed valueOrNull → .value for Riverpod 3.x compatibility**
- **Found during:** Task 2 (album_provider.dart creation)
- **Issue:** Plan's code used `.valueOrNull` which was removed in Riverpod 3.x; IDE reported undefined getter errors on all three provider uses
- **Fix:** Replaced all `.valueOrNull` calls with `.value` per the Riverpod 3.x decision already in STATE.md
- **Files modified:** lib/providers/album_provider.dart, lib/screens/album/album_selection_screen.dart
- **Verification:** flutter analyze reports 0 errors
- **Committed in:** 4ae9a16 (Task 2 commit)

**2. [Rule 1 - Bug] Replaced withOpacity() with withValues(alpha:)**
- **Found during:** Task 2 (album_view_screen.dart creation)
- **Issue:** Flutter deprecated withOpacity(); IDE flagged 3 uses in album_view_screen.dart
- **Fix:** Replaced all three occurrences with .withValues(alpha: 0.2)
- **Files modified:** lib/screens/album/album_view_screen.dart
- **Verification:** flutter analyze reports 0 issues
- **Committed in:** 4ae9a16 (Task 2 commit)

**3. [Rule 3 - Blocking] Import order fix in mock_supabase.dart**
- **Found during:** Task 1 (mock_supabase.dart update)
- **Issue:** Appended import after class declarations causing directive_after_declaration error
- **Fix:** Moved AlbumService import to top of file with other imports
- **Files modified:** test/fixtures/mock_supabase.dart
- **Verification:** flutter analyze reports 0 errors
- **Committed in:** c30c216 (Task 1 commit)

---

**Total deviations:** 3 auto-fixed (2 Rule 1 bugs, 1 Rule 3 blocking)
**Impact on plan:** All fixes necessary for Riverpod 3.x compatibility and Flutter API currency. No scope creep.

## Issues Encountered

- Plan 01-04 had already been executed before this plan ran, so app_router.dart already contained real auth screen imports (LoginScreen, SignupScreen, PasswordResetScreen). The router update preserved those imports while adding the album routes.

## Next Phase Readiness

- All 5 Phase 1 plans complete after human checkpoint verification
- HomeScreen, AlbumSelectionScreen, AlbumViewScreen ready for Phase 2 (collection management: mark stickers owned, scan duplicates)
- AlbumService.fetchUserStickers and createAlbum provide the data layer Phase 2 builds on
- Blocker: Supabase schema still needs to be applied if Plan 01-02 checkpoint was not completed

---
*Phase: 01-foundation-auth-album-setup*
*Completed: 2026-05-08*
