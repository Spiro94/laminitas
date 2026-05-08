# Roadmap: Laminitas

**Core Value:** Easy tracking and coordination of sticker swaps with friends  
**Scope:** v1 MVP (2-week focused build)  
**Requirements:** 27 total

## Phases Overview

| # | Phase | Goal | Requirements | Success Criteria |
|---|-------|------|--------------|------------------|
| 1 | Foundation: Auth & Album Setup | User can create account, authenticate, and set up albums | AUTH-01 through AUTH-05, ALBU-01, ALBU-02, ALBU-04, DATA-01, DATA-03 | 5 |
| 2 | Collection Management | User can manually add stickers and track their collection | COLL-01 through COLL-05, ALBU-03, ALBU-05, ALBU-06, COND-01 | 5 |
| 3 | Search & Insights | User can search stickers and view completion statistics | SRCH-01 through SRCH-04, STAT-01, STAT-02, STAT-03, DATA-02 | 5 |

**Total Requirements Mapped:** 27/27 (100% coverage)

---

## Phase Details

### Phase 1: Foundation: Auth & Album Setup

**Goal:** Establish secure user accounts and album infrastructure so users can create and access their collections.

**Depends on:** Nothing (first phase)

**Requirements:**
- AUTH-01: User can create account with email and password
- AUTH-02: User can log in with existing email/password
- AUTH-03: User can reset password via email link
- AUTH-04: User session persists across app restarts
- AUTH-05: User can log out from any screen
- ALBU-01: User can create new album (select 2026 Panini World Cup)
- ALBU-02: User can view album progress as percentage complete
- ALBU-04: User can view album organized by team/pages
- DATA-01: User's collection data persists across app sessions
- DATA-03: User collection data does not sync until app is online (offline-first)

**Success Criteria:**
1. User can create account with email and password and immediately log in
2. User can log in on app restart and session persists without re-authenticating
3. User can reset forgotten password via email link and regain access
4. User can log out from any screen and return to login
5. User can create a new album, view it organized by team/pages, and see completion percentage

**Plans:** 5 plans

Plans:
- [x] 01-01-PLAN.md — Bootstrap: pubspec.yaml dependencies, app skeleton, Wave 0 test scaffolds
- [ ] 01-02-PLAN.md — Database schema, RLS policies, Panini 2026 sticker seed SQL + human checkpoint (AT CHECKPOINT: awaiting "schema applied")
- [ ] 01-03-PLAN.md — AuthNotifier, AuthService, GoRouter, SplashScreen wired into main.dart
- [ ] 01-04-PLAN.md — Login, Signup, PasswordReset screens + OAuth + logout + human checkpoint
- [ ] 01-05-PLAN.md — Album models, AlbumService, providers, HomeScreen, AlbumViewScreen + human checkpoint

---

### Phase 2: Collection Management

**Goal:** Enable users to manually build their sticker collection by adding, editing, and viewing owned stickers with duplicate tracking.

**Depends on:** Phase 1 (authentication and album structure required)

**Requirements:**
- COLL-01: User can add sticker to collection by number and player name
- COLL-02: User can view total count of owned stickers
- COLL-03: User can track duplicate count for each sticker
- COLL-04: User can delete sticker entry from collection
- COLL-05: User can edit sticker details after entry (update count, condition notes)
- ALBU-03: User can view missing stickers list (exportable/shareable format)
- ALBU-05: User can view how many duplicate stickers they have (for trading)
- ALBU-06: User can mark album pages as complete when all stickers acquired
- COND-01: User can add optional notes/condition field for each sticker (e.g., "mint", "good", "fair")

**Success Criteria:**
1. User can manually add a sticker to their collection by number and player name
2. User can edit sticker entry (update count, add condition notes) and delete stickers
3. User can view total owned stickers count and duplicate count per sticker
4. User can view missing stickers list and mark album pages as complete
5. Collection displays duplicate counts and condition notes for trading reference

**Plans:** TBD

---

### Phase 3: Search & Insights

**Goal:** Help users discover and analyze stickers in their collection through search and statistics, plus enable cloud backup.

**Depends on:** Phase 2 (collection data exists to search and analyze)

**Requirements:**
- SRCH-01: User can search stickers by number (e.g., "123" finds sticker 123)
- SRCH-02: User can search stickers by player name (e.g., "Messi" finds all Messi stickers)
- SRCH-03: User can search stickers by team (e.g., "Argentina" finds all Argentina stickers)
- SRCH-04: User can view sticker details (player name, team, position, rarity level)
- STAT-01: User can view completion percentage by team
- STAT-02: User can view total duplicates count
- STAT-03: User can view collection size compared to total album size
- DATA-02: User's collection syncs to cloud and is accessible from multiple devices

**Success Criteria:**
1. User can search stickers by number, player name, or team and see filtered results
2. User can view sticker details including player name, team, position, and rarity level
3. User can view completion percentage by team and total duplicate count
4. User can view collection size vs. total album size (e.g., "250/680")
5. Collection syncs to cloud and is accessible when logging in from another device

**Plans:** TBD

---

## Progress Tracking

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Foundation: Auth & Album Setup | 1/5 | In Progress (01-02 at checkpoint) | — |
| 2. Collection Management | 0/3 | Not started | — |
| 3. Search & Insights | 0/3 | Not started | — |

---

## Notes

- **Parallelization**: Phases 2 and 3 can run in parallel after Phase 1 completes (auth and album structure are foundational)
- **MVP Timeline**: All 3 phases target 2-week delivery
- **Trading Engine**: Deferred to v2 (SWAP-01 through SWAP-08 not in roadmap)
- **Smart Features**: Camera/OCR/QR features deferred to v2
- **Offline-First**: Phase 1 establishes local data persistence; Phase 3 adds cloud sync with offline fallback
