# Phase 1: Foundation - Auth & Album Setup - Context

**Gathered:** 2026-05-07  
**Status:** Ready for planning

<domain>
## Phase Boundary

Establish secure user accounts and album infrastructure so users can create and access their collections. This phase delivers:
- User authentication (sign up, login, password reset)
- Album creation and structure
- Session management across devices
- Foundation for sticker data (research + seed Supabase)

Does NOT include: sticker entry UI, search, statistics, offline-first sync, or trading features.

</domain>

<decisions>
## Implementation Decisions

### Authentication (Supabase Auth)
- Use Supabase built-in authentication
- Support email/password AND OAuth (Google, GitHub)
- Password reset via email link (user clicks link to reset)
- Session auto sign-out after 30 days
- Allow simultaneous login on multiple devices (user can be logged in on phone and web at same time)

### State Management (Riverpod 3.X)
- Use Riverpod 3.X with AsyncNotifiers for all async operations
- Single AuthNotifier (not split across multiple providers) managing user authentication state
- Auth state emits `AsyncValue<User?>` — loading, data, or error states
- Errors flow directly through AsyncValue (not separate error stream)

### Data Persistence Strategy
- **NOT implementing local persistence in Phase 1** — app is online-only for MVP
- Offline-first architecture deferred to Phase 2/3 (when we add Isar + sync logic)
- Implication: Phase 1 assumes good connectivity; Phase 2 will add offline support

### Album Data Source & Structure
- **Research required**: Investigate physical Panini 2026 World Cup album structure (how teams and pages are organized)
- **Data sources for sticker info**: Research and compile from:
  - Panini official website (if they publish sticker lists)
  - Wikipedia/fan wikis (community-curated, usually complete)
  - Kaggle or similar open datasets (pre-compiled Panini data if available)
- **Data loading**: Seed Supabase database with 2026 Panini sticker data during Phase 1 (so users can start adding stickers immediately)
- **Storage**: Store sticker metadata (number, player name, team, position, rarity level) in Supabase PostgreSQL

### Album UI & Progress Display
- Album organized by **team pages** (mirror the physical Panini album structure)
- Progress display shows **overall completion % only** in Phase 1 (no per-team breakdown yet — defer to Phase 2)
- Album pages/teams structure mirrors physical album (research will inform exact organization)

### Claude's Discretion
- Exact OAuth flow implementation details (provider setup, redirect handling)
- Session token storage strategy (local vs Supabase managed)
- Exact Riverpod provider naming and folder structure
- UI styling and visual hierarchy (Material 3 available by default)

</decisions>

<specifics>
## Specific Ideas

- "Build something that feels better to use than existing alternatives" — Auth flow should be frictionless, not friction
- "Make tracking and swapping frictionless" — Users should feel the app enables them, not slows them down
- Album structure should match what collectors expect from the physical album — familiarity matters

</specifics>

<canonical_refs>
## Canonical References

Downstream agents (researcher and planner) MUST read these:

### Supabase & Authentication
- `https://supabase.com/docs/guides/auth` — Supabase Auth documentation (Recommended: read for OAuth setup)
- `.planning/research/STACK.md` (if exists) — Technology stack recommendations

### Riverpod & State Management
- `https://riverpod.dev/docs/about_riverpod` — Riverpod 3.X core concepts
- `https://riverpod.dev/docs/essentials/first_steps` — AsyncNotifier patterns

### Project Context
- `.planning/PROJECT.md` — Core value and constraints
- `.planning/REQUIREMENTS.md` — Phase 1 requirements (AUTH-01 through AUTH-05, ALBU-01, ALBU-02, ALBU-04, DATA-01, DATA-03)
- `.planning/ROADMAP.md` — Phase 1 goal and success criteria

</canonical_refs>

<code_context>
## Existing Code Insights

### Current State
- Fresh Flutter project with Material Design setup
- No existing components, hooks, or patterns
- `pubspec.yaml` minimal — will need to add Supabase, Riverpod, and other dependencies

### Reusable Assets (TBD during research)
- Material 3 widgets built-in (buttons, forms, navigation)
- Flutter's built-in TextField and Form for auth UI

### Established Patterns
- No patterns yet — Phase 1 establishes foundational architecture (auth, state management)

### Integration Points
- `main.dart` — Entry point; will initialize Riverpod and Supabase
- Auth state should be accessible globally (Riverpod provider)

</code_context>

<deferred>
## Deferred Ideas

- **Local offline-first persistence** — Use Isar for local caching in Phase 2/3
- **Per-team progress breakdown** — Show completion % by team (Phase 2 or later)
- **OAuth provider selection UI** — Defer implementation details; research will inform
- **Advanced session management** — Multi-device synchronization, concurrent request handling (Phase 2)

</deferred>

---

*Phase: 01-foundation-auth-album-setup*  
*Context gathered: 2026-05-07*
