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
- Target: Web-first, native mobile later

**Timeline Constraint:** MVP in 2 weeks max

---

## Current Position

| Item | Status | Notes |
|------|--------|-------|
| **Roadmap** | Complete | 3 phases identified, 27/27 requirements mapped |
| **Current Phase** | Phase 1 (Foundation) | In Progress |
| **Active Plan** | Plan 02 of 05 — Checkpoint | Awaiting user: "schema applied" |
| **Progress** | 40% Phase 1 | Plans 01-01 (complete) and 01-02 tasks 1-2 complete |

**Phase Status:**
- Phase 1 (Foundation): In Progress (2/5 plans complete, 01-02 at checkpoint)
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

- **Plan 01-02 at checkpoint**: Awaiting user to apply SQL migrations to Supabase project and confirm with "schema applied". Plans 01-03, 01-04, 01-05 are blocked until schema is live.

---

## Next Steps

1. User applies SQL to Supabase (see Plan 01-02 checkpoint instructions)
2. User types "schema applied" to resume Plan 01-02 continuation
3. Execute Plans 01-03 (auth), 01-04 (album), 01-05 (sticker UI) in parallel (Wave 2)

---

## Session Continuity

**What Changed This Session:**
- Plan 01-01: Flutter project created, pubspec.yaml configured with all dependencies
- Plan 01-02: Database schema (4 tables), RLS policies, sticker seed (1028 rows) SQL files created
- Plan 01-02 is at checkpoint:human-verify — user must apply SQL to Supabase

**Completed Plans:**
- 01-01: Flutter project bootstrap, app skeleton, Wave 0 test scaffolds (commits da6b8ce, e76d366) — COMPLETE (01-01-SUMMARY.md)
- 01-02 Tasks 1-2: Schema + RLS + Seed SQL files (commits e3a3245, 9962399) — at checkpoint

**For Next Session:**
- Load STATE.md and .planning/phases/01-foundation-auth-album-setup/01-02-SUMMARY.md
- User must confirm "schema applied" before continuing
- After confirmation: Plans 01-03, 01-04, 01-05 can execute in parallel (Wave 2)

---

*State snapshot updated: 2026-05-08*
