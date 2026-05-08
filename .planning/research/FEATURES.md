# Features Research: Laminitas

**Project:** Panini 2026 FIFA World Cup Album Tracker  
**Research Date:** 2026-05-07  
**Confidence Level:** MEDIUM (based on training knowledge of collector ecosystems; web search unavailable)

---

## Table Stakes Features

Users expect these to be present. Missing any creates a non-viable product.

### Collection Tracking
| Feature | Description | Complexity | Why Required |
|---------|-------------|-----------|--------------|
| **Sticker Inventory** | Manage owned stickers (count, condition, duplicates) | Medium | Core value prop - users need to track what they have |
| **Manual Entry** | Add stickers by name/number without camera | Low | Not all users can scan; fallback essential |
| **Sticker Search** | Find stickers by number, player name, team, position | Low | Large album (600+ stickers) requires fast lookup |
| **Album Progress View** | Show % complete, stickers needed, missing stickers | Low | Users need to see collection status at a glance |
| **Missing List** | Generate exportable/viewable list of needed stickers | Low | Critical for trading - users need to know what to request |
| **Duplicate Tracking** | Track how many duplicates of each sticker | Low | Essential for trading duplicate stickers |

### Album Management
| Feature | Description | Complexity | Why Required |
|---------|-------------|-----------|--------------|
| **Multiple Albums** | Support multiple Panini albums (2022, 2026, etc.) | Medium | Collectors often track multiple editions simultaneously |
| **Album Pages/Groups** | Organize stickers by album pages or teams | Medium | Visual organization matches physical album structure |
| **Completion Markers** | Mark pages as complete when all stickers acquired | Low | Satisfying feedback; helps gamify progress |
| **Condition Tracking** | Optional: track sticker condition (mint, good, fair) | Low | Collectors value condition; optional but expected |

### User Essentials
| Feature | Description | Complexity | Why Required |
|---------|-------------|-----------|--------------|
| **User Account** | Create account to save collection | Low | Cloud sync and multi-device support |
| **Data Persistence** | Cloud backup of collection data | Medium | Users don't tolerate data loss |
| **Authentication** | Secure login with password/OAuth | Low | Standard security expectation |

### Discovery & Exploration
| Feature | Description | Complexity | Why Required |
|---------|-------------|-----------|--------------|
| **Sticker Details** | View sticker info (player, team, position, rarity) | Low | Users want to learn about stickers they're collecting |
| **Player/Team Search** | Find all stickers for specific player or team | Low | Users collect by favorite teams/players |
| **Statistics Dashboard** | Teams represented, most/least complete, progress by team | Low | Collectors want insights into their collection |

---

## Differentiators (Competitive Advantage)

Features that set Laminitas apart and justify switching from alternatives.

### Social & Trading
| Feature | Value Proposition | Complexity | Competitive Advantage |
|---------|-------------------|-----------|----------------------|
| **Friend Connections** | Connect with other collectors in your region/country | Medium | Build community; essential for trading |
| **Swap Requests** | Request missing stickers from friends with duplicates | Medium | Streamlines trading negotiation |
| **Trade History** | Track past swaps to identify reliable traders | Low | Trust-building; encourages repeat trades |
| **Want List Sharing** | Share missing stickers publicly to find traders | Medium | Discovery mechanism for trading partners |
| **Swap Ratings** | Rate traders after successful swap | Low | Gamification; identifies trustworthy users |

### Smart Features
| Feature | Value Proposition | Complexity | Competitive Advantage |
|---------|-------------------|-----------|----------------------|
| **QR/Barcode Scanning** | Scan sticker pack barcodes or individual stickers | High | Dramatically faster data entry than manual; major UX win |
| **Image Recognition** | Take photo of sticker, auto-populate details | Very High | Premium feature; significant technical investment |
| **Smart Matching** | Suggest traders based on complementary collections | High | Algorithmic trading - unique value |
| **Sticker Valuation** | Show estimated market value based on rarity/condition | Medium | Collectors want to know collection worth |

### Community Features
| Feature | Value Proposition | Complexity | Competitive Advantage |
|---------|-------------------|-----------|----------------------|
| **Global Leaderboard** | Rank collectors by completion %, rarest stickers | Low | Gamification; engagement driver |
| **Collection Showcase** | Public profile showing collection progress | Low | Social validation; drives engagement |
| **Trading Forum** | In-app discussion for trades, swaps, questions | Medium | Keep users in app; reduce friction |
| **Recommendation Engine** | "Users who have X also want Y" for discovery | Medium | Helps users find valuable trading partners |

### Content & Information
| Feature | Value Proposition | Complexity | Competitive Advantage |
|---------|-------------------|-----------|----------------------|
| **Sticker Rarity Info** | Show rarity scores for each sticker (based on pull rates) | Medium | Helps users value trades fairly |
| **Player Stats** | Link to player performance data (goals, assists, rating) | Low | Collectors want to know the players |
| **Trading Guides** | Built-in tips on fair trading, common scams | Low | Builds trust; reduces friction |
| **News Feed** | Updates on Panini releases, new albums, community events | Low | Keep users engaged between collecting sessions |

---

## Anti-Features (Don't Build)

Explicit choices NOT to build - saves scope and maintains focus.

| Feature | Why Avoid | What to Do Instead |
|---------|-----------|-------------------|
| **Resale Marketplace** | Creates regulatory burden (payments, taxes, dispute resolution); diverts focus from collecting | Recommend external platforms (eBay, Mercado Libre) in forum |
| **In-App Cryptocurrency** | Adds complexity, regulatory risk, payment processing | Use traditional currency/Venmo for trades or gift cards |
| **Physical Inventory Management** | Scope creep; collectors want condition photos but not inventory control | Let user notes capture condition; optional photo gallery |
| **Augmented Reality Sticker Viewer** | High dev cost; doesn't solve core pain point; gimmicky | High-quality sticker images + player stats sufficient |
| **Sticker Production/Printing** | Out of scope; Panini owns production | Partner with print services if user demand exists later |
| **Premium Battle/Game Mode** | Distracts from core collecting; Panini owns IP rights | Keep focus on tracking & trading |

---

## Feature Dependencies

Understanding which features must come before others:

```
Core Foundation (MVP)
├── User Account & Authentication
│   └── Cloud Backup
│       └── Data Persistence
│
├── Manual Sticker Entry
│   ├── Sticker Inventory Tracking
│   │   ├── Missing List Generation
│   │   └── Duplicate Tracking
│   │
│   ├── Album Management (Multiple Albums)
│   │   └── Album Progress View
│   │       └── Completion Markers
│   │
│   └── Sticker Details & Search
│       └── Player/Team Search
│           └── Statistics Dashboard
│
└── Condition Tracking (Optional enhancement)

Social & Trading (Phase 2)
├── Friend Connections
│   ├── Swap Requests
│   │   └── Trade History
│   │       └── Swap Ratings
│   │
│   └── Want List Sharing
│       └── Smart Matching Algorithm
│
└── Community Features
    ├── Global Leaderboard
    └── Collection Showcase
        └── Trading Forum
            └── Recommendation Engine

Smart Features (Phase 3)
├── QR/Barcode Scanning (builds on: Sticker Inventory)
├── Sticker Rarity Info (builds on: Sticker Details)
└── Image Recognition (builds on: Manual Entry)
```

---

## MVP Recommendation

**Phase 1 - Core Collection Tracker (Table Stakes Only)**

Prioritize for launch:
1. **User Account & Cloud Backup** - Essential infrastructure
2. **Manual Sticker Entry** - No dependency on scanning tech
3. **Sticker Inventory & Missing List** - Core value prop
4. **Album Progress View** - Show user impact
5. **Sticker Search** (by number, team, player) - Usability essential for 600+ stickers
6. **Condition Tracking** (optional notes field) - Low effort, high user value

Defer:
- **QR Scanning**: Complex; manual entry is acceptable MVP
- **Social/Trading**: Phase 2 after user base established
- **Leaderboards**: Nice-to-have; focus on core tracking first
- **Image Recognition**: Very high effort; validate market first

**Phase 2 - Social & Trading (Differentiators)**

Once core tracking is solid:
1. **Friend Connections** - Build community
2. **Swap Requests** - Enable trading
3. **Want List Sharing** - Drive engagement
4. **Trade History & Ratings** - Build trust

**Phase 3 - Smart Features (Competition Killer)**

If resources allow and market validates:
1. **QR/Barcode Scanning** - Dramatic UX improvement
2. **Sticker Rarity Info** - Fair trading support
3. **Smart Matching Algorithm** - Differentiate from competitors

---

## User Pain Points Solved

| Pain Point | User Problem | Laminitas Solution |
|------------|--------------|-------------------|
| **Lost track of collection** | No way to remember which stickers owned; duplicate confusion | Inventory tracking + missing list generation |
| **Inefficient trading** | Hard to find who has duplicates of what I need | Friend connections + swap requests + smart matching |
| **Slow data entry** | Manually flipping through album to record stickers | Sticker search by number + QR scanning (later) |
| **No trading history** | Can't remember past trades; risk of unreliable traders | Trade history + swap ratings |
| **Fear of overpaying** | Don't know if trading fairly | Rarity info + sticker valuation |
| **Collection feels invisible** | Can't showcase collection to friends/community | Public profiles + leaderboards |
| **Data loss** | Lost collection if phone breaks | Cloud backup + multiple device sync |

---

## Complexity Estimates

| Complexity | Effort | Examples |
|-----------|--------|----------|
| **Low** | 1-2 weeks | Manual entry, search, basic stats, cloud backup |
| **Medium** | 2-4 weeks | QR scanning, friend connections, swap system, leaderboards |
| **High** | 4-8 weeks | Image recognition, smart matching algorithm, recommendation engine |
| **Very High** | 8+ weeks | ML-powered rarity prediction, marketplace, AR features |

---

## Competitive Context (Training Knowledge)

**Known Competitors/Alternatives:**
- **Official Panini App**: Exists but limited (mainly for official content, limited collection tracking)
- **Generic Trading Apps**: Exist but not collection-specific
- **Excel/Spreadsheet**: What many users currently do
- **Physical Album**: Still primary method; app must enhance, not replace

**Collector Community Patterns:**
- Users maintain multiple collections across different albums simultaneously
- Trading is social - happens with friends and online communities
- Condition matters but less than for vintage cards - modern stickers are commodities
- Gamification (completion %, leaderboards) highly motivating
- Community trust is essential - established traders are valuable

---

## Open Questions for Phase-Specific Research

- What QR format do Panini pack barcodes use? (Affects scanning complexity)
- Legal implications of showing sticker rarity/valuation info?
- Will Panini provide official API or data for stickers/players?
- Geographic considerations for trading (customs, shipping costs)?
- Monetization strategy? (Free, freemium, premium pass?)

