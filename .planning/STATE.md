# Project State: Laminitas

**Project:** Laminitas (Sticker Collection Tracker)  
**Phase:** Phase 1 (Foundation) — In Progress  
**Date:** 2026-05-08

---

## Core Reference

**Project Value:** Easy tracking and coordination of sticker swaps with friends

**Scope:** v1 MVP (2-week build) - Collection tracking for 2026 Panini FIFA World Cup album

**Technical Stack:**
- Frontend: Flutter
- Backend: Supabase (PostgreSQL + auth + real-time sync)
- Target: Mobile-only (iOS and Android)

**Timeline Constraint:** MVP in 2 weeks max

---

## Current Position

| Item | Status | Notes |
|------|--------|-------|
| **Roadmap** | Complete | 3 phases identified, 27/27 requirements mapped |
| **Current Phase** | Phase 1 (Foundation) | In Progress |
| **Active Plan** | Plan 05 of 05 | 01-05 tasks 1-2 done; at checkpoint:human-verify |
| **Progress** | 95% Phase 1 | Plans 01-01, 01-02, 01-03, 01-04, 01-05 tasks 1-2 complete |

**Phase Status:**
- Phase 1 (Foundation): In Progress (5/5 plans at human-verify checkpoint; all auto tasks complete)
- Phase 2 (Collection Management): Blocked until Phase 1
- Phase 3 (Search & Insights): Blocked until Phase 2 (can parallelize with Phase 2 after Phase 1)

---

## Roadmap Summary

**3 Phases | 27 Requirements | 2-Week Delivery**

| Phase | Focus | Requirements |
|-------|-------|--------------|
| 1 | Auth + Album Setup | 10 (AUTH, ALBU core, DATA persistence) |
| 2 | Collection Management | 9 (COLL, ALBU remaining, COND) |
| 3 | Search + Insights | 8 (SRCH, STAT, DATA sync) |

---

## Key Decisions

| Decision | Rationale | Status |
|----------|-----------|--------|
| Mobile-only (iOS/Android) | Focus on native mobile experience; web deferred to v2 | Locked |
| 3-phase delivery | Allows parallelization of Phases 2 & 3 after Phase 1; aligns with MVP timeline | Locked |
| Foundation → Collection → Search | Natural workflow: setup → use → analyze | Locked |
| Offline-first architecture | Phase 1 local persistence + Phase 3 cloud sync = resilient MVP | Locked |
| Defer v2 features | Trading engine, camera, smart features, notifications pushed to v2 | Locked |
| Email auth only | OAuth deferred; sufficient for MVP | Locked |
| Dropped riverpod_test | Incompatible with riverpod_annotation ^4.0.0 (requires riverpod 3.x vs riverpod_test's 2.x); mocktail alone used for test mocking | Plan 01-01 |
| 1028 total stickers (not 980) | 48 teams x 20 = 960 + 68 special = 1028; research said 980 but math gives 1028 | Plan 01-02 |
| stickers table has no RLS | Public reference data; GRANT SELECT to anon and authenticated roles | Plan 01-02 |
| user_stickers.sticker_id uses ON DELETE RESTRICT | Prevents catalog deletion from breaking collections | Plan 01-02 |
| Profile trigger uses SECURITY DEFINER | Allows trigger to insert into profiles before user has a session | Plan 01-02 |
| FakeSession uses Mock not Fake | mocktail needs Mock to stub getters during when() registration; Fake throws UnimplementedError before stub is set | Plan 01-03 |
| Riverpod 3.x: AsyncValue.value not .valueOrNull | valueOrNull removed in Riverpod 3.x; .value returns null when not in data state | Plan 01-03 |
| signInWithOAuth returns Future<bool> | supabase_flutter v2 signInWithOAuth returns bool (launched browser), not AuthResponse | Plan 01-03 |
| Consumer widget in /home GoRoute | Used Consumer to access ref for logout button without changing route builder signature | Plan 01-04 |
| Keep authState.value in router | Maintain Riverpod 3.x .value (not .valueOrNull) consistency established in plan 01-03 | Plan 01-04 |
| withValues(alpha:) replaces withOpacity() | Flutter deprecated withOpacity(); withValues(alpha:) is the current API | Plan 01-05 |
| userStickersProvider awaits albumProvider.future | Chains providers to avoid fetching user_stickers without a valid album ID | Plan 01-05 |

---

## Accumulated Context

**Research Findings:**
- Standard granularity (5-8 phases) appropriate for 27-requirement project
- Parallelization enabled: can run Phases 2 & 3 concurrently after Phase 1
- 2026 Panini album has 680 stickers with defined team/page structure
- Existing apps lack intuitive UI and don't facilitate in-person swaps—Laminitas solves both

**Architecture Notes:**
- Data model: User → Album → Stickers (owned/missing/duplicates)
- Search layer: Full-text search on number, player name, team
- Sync: Offline-first with cloud backup (Supabase real-time)
- No friend features in v1 (trading deferred to v2)

**MVP Scope Confirmed:**
- Manual sticker entry (no camera/OCR in v1)
- Single album (2026 Panini)
- Cloud storage required, offline fallback required
- Progress tracking by team and total
- Duplicate tracking for future trading

**Out of Scope for v1:**
- Trading engine (SWAP-01 through SWAP-08)
- Camera integration (IMG-01, QR-01)
- Friend features (all SWAP-* requirements)
- Marketplace, notifications, gamification
- Real-time multiplayer coordination

---

## Blockers / Issues

- **Plan 01-02 at checkpoint**: Awaiting user to apply SQL migrations to Supabase project and confirm with "schema applied". All screens are built; Supabase must be live for end-to-end flow to work.
- **Plan 01-04 at checkpoint:human-verify**: User must verify full auth flow (login, signup, password reset) in browser.
- **Plan 01-05 at checkpoint:human-verify**: User must verify album creation, progress display (0/1028), team view (ExpansionTile), and data persistence.

---

## Next Steps

1. User applies SQL to Supabase (see Plan 01-02 checkpoint) if not done yet
2. User verifies auth flow (Plan 01-04 checkpoint) — type "auth verified"
3. User verifies album flow (Plan 01-05 checkpoint) — type "album verified"
4. Phase 1 complete → begin Phase 2 (Collection Management)

---

## Session Continuity

**What Changed This Session:**
- Plan 01-05: Sticker/Album/UserSticker models, AlbumService, albumProvider/stickersProvider/userStickersProvider, HomeScreen, AlbumSelectionScreen, AlbumViewScreen created; GoRouter /home /album /album-selection wired to real screens
- 10 tests passing; 0 analyze issues

**Completed Plans:**
- 01-01: Flutter project bootstrap, app skeleton, Wave 0 test scaffolds (commits da6b8ce, e76d366) — COMPLETE (01-01-SUMMARY.md)
- 01-02 Tasks 1-2: Schema + RLS + Seed SQL files (commits e3a3245, 9962399) — at checkpoint (schema not yet applied)
- 01-03: Auth backbone — AuthService, AuthNotifier, GoRouter, SplashScreen, main.dart wired (commits e8cfe96, 115ff98) — COMPLETE (01-03-SUMMARY.md)
- 01-04 Tasks 1-2: Auth screens (LoginScreen, SignupScreen, PasswordResetScreen, AuthFormField) + GoRouter wiring (commits 1062ddd, 56a168b) — at checkpoint:human-verify (01-04-SUMMARY.md)
- 01-05 Tasks 1-2: Album data layer + UI screens (commits c30c216, 4ae9a16) — at checkpoint:human-verify (01-05-SUMMARY.md)

**For Next Session:**
- Load STATE.md and 01-05-SUMMARY.md
- Apply SQL to Supabase if not done (Plan 01-02 checkpoint still pending)
- User verifies auth flow (Plan 01-04 checkpoint) — type "auth verified"
- User verifies album flow (Plan 01-05 checkpoint) — type "album verified"
- Both checkpoints clear → Phase 1 complete → begin Phase 2

---

*State snapshot updated: 2026-05-08 — after Plan 01-05 auto tasks complete; awaiting checkpoint:human-verify*
