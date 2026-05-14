# Laminitas

## What This Is

A sticker collection tracker for the 2026 FIFA World Cup Panini album. Users can track their owned and missing stickers, collaborate with friends on shared albums, and easily coordinate sticker swaps in person. Built as a superior alternative to existing apps with better UI/UX and missing functionality.

## Core Value

Make tracking and swapping Panini stickers frictionless—the app should feel better to use than existing alternatives and let friends coordinate trades in seconds.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] User can manually add stickers to their collection
- [ ] User can scan stickers (camera integration) to add them
- [ ] User can view their collection progress (owned/missing)
- [ ] User can create a new album
- [ ] User can join a friend's album (shared album)
- [ ] User can view shared album progress
- [ ] User can initiate a trade with a friend in the shared album
- [ ] User can select stickers to give and receive in a trade
- [ ] Trade is coordinated in person with UI confirmation on both sides
- [ ] User collections sync after a completed trade

### Out of Scope

- Location-based swap requests (v2)
- OAuth/social login (email auth sufficient for MVP)
- Web app (mobile-only — iOS/Android)
- Real-time notifications (v2)
- User profiles beyond collection tracking (v2)

## Context

The 2026 FIFA World Cup Panini album is a physical collectible with a defined sticker structure. Existing sticker tracker apps lack intuitive UI and don't facilitate in-person swapping well. This app solves both problems.

User motivation: Build something better than the current market and offer value to collectors completing the album this year.

## Constraints

- **Timeline**: MVP in 2 weeks max
- **Tech Stack**: Flutter (frontend), Supabase (backend/database)
- **Target Platforms**: iOS and Android only (mobile-only)
- **Target User**: Panini collectors working to complete the 2026 album

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| In-person swap coordination (not marketplace) | Matches natural user behavior; simpler scope for MVP | — Pending |
| Supabase backend | PostgreSQL + auth + real-time sync; better than Firebase for this data model | — Pending |
| Skip location-based discovery in v1 | Defer complexity; MVP focused on friend-based swaps | — Pending |

---
*Last updated: 2026-05-07 after initialization*
