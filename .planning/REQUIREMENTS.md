# Requirements: Laminitas

**Defined:** 2026-05-07  
**Core Value:** Easy tracking and coordination of sticker swaps with friends

## v1 Requirements

MVP scope: Collection tracking for 2026 Panini FIFA World Cup album. Focus on core value with manual entry and search.

### Authentication & Accounts

- [ ] **AUTH-01**: User can create account with email and password
- [ ] **AUTH-02**: User can log in with existing email/password
- [ ] **AUTH-03**: User can reset password via email link
- [ ] **AUTH-04**: User session persists across app restarts
- [ ] **AUTH-05**: User can log out from any screen

### Collection Management

- [ ] **COLL-01**: User can add sticker to collection by number and player name
- [ ] **COLL-02**: User can view total count of owned stickers
- [ ] **COLL-03**: User can track duplicate count for each sticker
- [ ] **COLL-04**: User can delete sticker entry from collection
- [ ] **COLL-05**: User can edit sticker details after entry (update count, condition notes)

### Album Structure & Progress

- [ ] **ALBU-01**: User can create new album (select 2026 Panini World Cup)
- [ ] **ALBU-02**: User can view album progress as percentage complete
- [ ] **ALBU-03**: User can view missing stickers list (exportable/shareable format)
- [ ] **ALBU-04**: User can view album organized by team/pages
- [ ] **ALBU-05**: User can view how many duplicate stickers they have (for trading)
- [ ] **ALBU-06**: User can mark album pages as complete when all stickers acquired

### Search & Discovery

- [ ] **SRCH-01**: User can search stickers by number (e.g., "123" finds sticker 123)
- [ ] **SRCH-02**: User can search stickers by player name (e.g., "Messi" finds all Messi stickers)
- [ ] **SRCH-03**: User can search stickers by team (e.g., "Argentina" finds all Argentina stickers)
- [ ] **SRCH-04**: User can view sticker details (player name, team, position, rarity level)

### Statistics & Insights

- [ ] **STAT-01**: User can view completion percentage by team
- [ ] **STAT-02**: User can view total duplicates count
- [ ] **STAT-03**: User can view collection size compared to total album size

### Data Persistence & Sync

- [ ] **DATA-01**: User's collection data persists across app sessions
- [ ] **DATA-02**: User's collection syncs to cloud and is accessible from multiple devices
- [ ] **DATA-03**: User collection data does not sync until app is online (offline-first)

### Condition & Notes (Optional Enhancement)

- [ ] **COND-01**: User can add optional notes/condition field for each sticker (e.g., "mint", "good", "fair")

## v2 Requirements

Deferred to future release after v1 validation. Tracked but not in current roadmap.

### Friend Connections & Swapping

- **SWAP-01**: User can add friends by email/username
- **SWAP-02**: User can view friend's collection (with permission)
- **SWAP-03**: User can initiate trade request with friend
- **SWAP-04**: User can select stickers to give in trade and stickers to receive
- **SWAP-05**: Trade is confirmed in-person with UI on both sides
- **SWAP-06**: Both user collections update automatically after trade completion
- **SWAP-07**: User can view trade history with each friend
- **SWAP-08**: User can rate trading partner after successful swap

### Smart Features

- **QR-01**: User can scan sticker pack barcode to bulk-add stickers
- **IMG-01**: User can take photo of sticker to auto-populate details (image recognition)
- **SMART-01**: App suggests trading partners based on complementary collections
- **RARE-01**: User can view rarity score for each sticker

### Community & Gamification

- **COMM-01**: User can view global leaderboard (ranked by completion %)
- **PROF-01**: User can create public collection showcase
- **FORUM-01**: In-app forum for traders to discuss/coordinate swaps
- **REC-01**: App recommends valuable trades based on user collections

## Out of Scope

Explicitly excluded to maintain focus and avoid scope creep.

| Feature | Reason |
|---------|--------|
| Sticker marketplace/resale | Regulatory burden (payments, taxes, disputes); defer to external platforms |
| In-app cryptocurrency | Adds regulatory complexity; use traditional trading or gift cards |
| Augmented reality sticker viewer | High dev cost; doesn't solve core pain point; gimmicky |
| Sticker production/printing | Out of scope; Panini owns production |
| Battle/game modes | Distracts from core collecting; Panini owns IP |
| Condition photo gallery | Optional notes field sufficient for MVP |
| Push notifications (v1) | Non-blocking; defer to v2 |
| Search by rarity/position | Not essential for MVP; defer to v2 |

## Traceability

Which phases cover which requirements. Populated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| AUTH-01 | Phase 1 | Pending |
| AUTH-02 | Phase 1 | Pending |
| AUTH-03 | Phase 1 | Pending |
| AUTH-04 | Phase 1 | Pending |
| AUTH-05 | Phase 1 | Pending |
| COLL-01 | Phase 1 | Pending |
| COLL-02 | Phase 1 | Pending |
| COLL-03 | Phase 1 | Pending |
| COLL-04 | Phase 1 | Pending |
| COLL-05 | Phase 1 | Pending |
| ALBU-01 | Phase 1 | Pending |
| ALBU-02 | Phase 1 | Pending |
| ALBU-03 | Phase 1 | Pending |
| ALBU-04 | Phase 1 | Pending |
| ALBU-05 | Phase 1 | Pending |
| ALBU-06 | Phase 1 | Pending |
| SRCH-01 | Phase 1 | Pending |
| SRCH-02 | Phase 1 | Pending |
| SRCH-03 | Phase 1 | Pending |
| SRCH-04 | Phase 1 | Pending |
| STAT-01 | Phase 2 | Pending |
| STAT-02 | Phase 2 | Pending |
| STAT-03 | Phase 2 | Pending |
| DATA-01 | Phase 1 | Pending |
| DATA-02 | Phase 2 | Pending |
| DATA-03 | Phase 1 | Pending |
| COND-01 | Phase 1 | Pending |

**Coverage:**
- v1 requirements: 27 total
- Mapped to phases: 27
- Unmapped: 0 ✓

---
*Requirements defined: 2026-05-07*  
*Last updated: 2026-05-07 after research synthesis*
