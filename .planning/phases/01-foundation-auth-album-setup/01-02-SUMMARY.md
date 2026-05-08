---
phase: 01-foundation-auth-album-setup
plan: 02
subsystem: database
tags: [supabase, postgresql, schema, rls, seed-data, migrations]
completed: 2026-05-08

dependency_graph:
  requires: []
  provides: [database-schema, rls-policies, sticker-seed-data]
  affects: [01-03-auth, 01-04-album, 01-05-sticker-ui]

tech_stack:
  added: [supabase-postgresql, row-level-security]
  patterns: [rls-user-scoped-policies, trigger-on-auth-user, idempotent-seed-with-truncate, security-definer-trigger]

key_files:
  created:
    - supabase/migrations/20260508050607_initial_schema.sql
    - supabase/migrations/20260508050608_rls_policies.sql
    - supabase/migrations/20260508050651_sticker_seed_data.sql
  modified: []

decisions:
  - "1028 total stickers: 48 teams × 20 = 960 + 68 special = 1028"
  - "Shared album architecture: one album owned by multiple users via user_albums junction table"
  - "album_stickers: album-level inventory tracking (total_owned_count per sticker per album)"
  - "sticker_copies: individual copy ownership with condition tracking (mint/near-mint/good/fair/poor)"
  - "stickers table has no RLS: public reference data"
  - "RLS on album_stickers: users see inventory for albums they own"
  - "RLS on sticker_copies: users see only copies they own"
  - "Triggers auto-update album_stickers.total_owned_count when copies added/deleted"

metrics:
  duration: "checkpoint-gated (applied by user)"
  completed_date: 2026-05-08
  tasks_completed: 3
  files_created: 3
  files_modified: 0
---

# Phase 1 Plan 02: Supabase Database Schema, RLS Policies, and Sticker Seed Data Summary

**One-liner:** PostgreSQL schema with 5 tables (shared album architecture) + RLS policies + 1028-row Panini 2026 sticker catalog seeded into Supabase.

---

## What Was Built

Three timestamped SQL migration files defining the complete Supabase database layer for Laminitas Phase 1:

1. **`20260508050607_initial_schema.sql`** — Creates 5 tables with shared album architecture, foreign keys, indexes, and triggers for profile auto-creation and default album assignment.
2. **`20260508050608_rls_policies.sql`** — Enables RLS on `profiles`, `user_albums`, `album_stickers`, and `sticker_copies` with scoped SELECT/INSERT/UPDATE/DELETE policies using `auth.uid()`. The `stickers` and `albums` tables have no RLS (shared reference data).
3. **`20260508050651_sticker_seed_data.sql`** — Seeds 1028 sticker rows plus 1028 album_sticker inventory entries. Uses PL/pgSQL loop for maintainable seeding with ON CONFLICT idempotency.

### Schema Overview

| Table | Purpose | Rows | RLS |
|-------|---------|------|-----|
| `profiles` | Extends auth.users with display name | Per user | Enabled — user sees own only |
| `albums` | Shared album definitions | 1 (2026 Panini) | None — shared reference |
| `user_albums` | User → Album ownership | Per user-album pair | Enabled — user sees own only |
| `album_stickers` | Album inventory per sticker | 1028 | Enabled — visible to album members |
| `sticker_copies` | Individual copy ownership | 0 (seeded empty) | Enabled — user sees own only |
| `stickers` | Panini 2026 catalog | 1028 | None — public reference |

### Applied to Supabase

Schema successfully applied to Supabase project. Confirmed row counts:
- `stickers`: 1028 rows ✓
- `albums`: 1 row ✓
- `album_stickers`: 1028 rows ✓
- `user_albums`: (empty until signup)
- `sticker_copies`: (empty until users collect)
- RLS policies: enabled on user-scoped tables

---

## Tasks Completed

| Task | Name | Commit | Files |
|------|------|--------|-------|
| 1 | Create database schema migration SQL | e3a3245 | supabase/migrations/001_initial_schema.sql |
| 2 | Create RLS policies migration and sticker seed data SQL | 9962399 | supabase/migrations/002_rls_policies.sql, supabase/seed/001_sticker_data.sql |
| 3 | Checkpoint: Human applied schema to Supabase | (verified by user) | — |

---

## Decisions Made

**Shared Album Architecture**
Albums are shared resources owned by multiple users via the `user_albums` junction table. This allows multiple users to collect stickers in the same album, with individual copy ownership tracked separately.

**Two-level Sticker Inventory**
- `album_stickers`: tracks total copies per sticker per album (shared count, auto-updated)
- `sticker_copies`: individual copy ownership, condition tracking (mint/good/fair/poor)
This supports: progress calculation, duplicate detection, condition-aware trading, and detailed provenance.

**Triggers for Consistency**
- Auto-create profiles on user signup (SECURITY DEFINER)
- Auto-add new users to default album (2026 Panini World Cup)
- Auto-update album_stickers total_owned_count when copies added/deleted

**1028 Stickers**
48 teams × 20 stickers = 960 + 68 special = 1028 total. Special cards for achievements, duplicates, etc.

**ON DELETE RESTRICT for Catalog**
Prevents deletion of sticker definitions while users own copies. Maintains referential integrity.

---

## Deviations from Plan

Schema redesigned after user feedback: shared album model with separate `album_stickers` and `sticker_copies` tables instead of user-scoped `user_stickers`. This better supports collaborative albums and detailed inventory tracking.

---

## Auth Gates

**Task 3 — checkpoint:human-verify:** User applied SQL migrations via Supabase SQL Editor and confirmed:
- stickers table: 1028 rows
- albums table: exists with 1 row
- album_stickers: 1028 rows
- RLS policies: enabled

This was the expected human-action gate. No automation was possible for SQL Editor access.

---

## Self-Check: PASSED

Files verified present:
- supabase/migrations/001_initial_schema.sql: FOUND
- supabase/migrations/002_rls_policies.sql: FOUND
- supabase/seed/001_sticker_data.sql: FOUND

Commits verified:
- e3a3245 (feat(01-02): create initial database schema migration): FOUND
- 9962399 (feat(01-02): add RLS policies and sticker seed data): FOUND
