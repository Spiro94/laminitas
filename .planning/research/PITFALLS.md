# Pitfalls Research: Laminitas (Panini 2026 FIFA World Cup Sticker Tracker)

**Domain:** Sticker collection & trading apps  
**Research date:** 2026-05-07  
**Project:** Panini 2026 FIFA World Cup album tracker  
**Confidence:** MEDIUM (domain knowledge + Supabase patterns, limited current verification)

---

## Critical Pitfalls

### Pitfall 1: Unidirectional Sync Leading to Data Loss

**Description:**
When syncing local sticker inventory with Supabase, a client makes a change offline (e.g., "I now have 5 Brazil stickers"), then the device goes online. Without proper conflict resolution, either:
- The local change overwrites a server-side trade that already consumed 3 of those stickers
- The server value overwrites the local increment, losing the count update

This happens because the app treats sync as a one-way write instead of a merge operation.

**Example Scenario:**
1. User is offline with 10 Brazil-#5 stickers
2. User marks they now have 5 (offline change, not synced)
3. Another user trades with them (server records -3 stickers)
4. Device comes online
5. Sync occurs: Does local (5) overwrite server (7)? Or vice versa?

**Warning Signs:**
- Users report sticker counts jumping unexpectedly after going online
- Discrepancies between "what I traded away" and current count
- Complaints of lost stickers after offline sessions

**Prevention:**
- Implement last-write-wins with vector clocks or operation-based sync (not state-based)
- Store sync timestamps and version numbers for each sticker record
- Use Supabase `updated_at` columns and compare against local `synced_at`
- For collections: sync individual sticker items, not aggregate counts
- Log all sync operations locally for debugging
- Consider CRDT approach for offline-first (Yjs, Automerge) if trading is central

**Phase to Address:** Phase 1 (Foundation) - sync strategy must be designed before data layer is built

**Severity:** CRITICAL

---

### Pitfall 2: Race Conditions in Trading/Transactions

**Description:**
Two trades happen nearly simultaneously with the same sticker:
1. User A trades away their last Brazil-#5 to User B
2. User C initiates a trade for that same sticker with User A (doesn't know it's gone)

Both requests hit the server within milliseconds. Without atomic transactions:
- Both trades complete (sticker double-sold)
- Neither trade completes (both blocked, users confused)
- Partial state: inventory updated but trade status not marked as completed

**Example Scenario:**
```
T1: User A has 1 Brazil-#5
T2ms: User B requests trade (I want Brazil-#5, I offer France-#2)
T3ms: User C requests trade (I want Brazil-#5, I offer Germany-#7)
T4ms: Both POST requests hit Supabase within 50ms
Result: ??? (depends on database implementation)
```

**Warning Signs:**
- Users complete identical trades multiple times
- Inventory goes negative (app shows -2 stickers)
- "Trade completed" notification but sticker still in inventory
- Support complaints about phantom trades

**Prevention:**
- Use Supabase RLS policies + row-level constraints (foreign keys, check constraints)
- Wrap trade logic in database transactions (Supabase functions or transactions)
- Implement optimistic locking: include `version` in trade request, abort if version changed
- Use `SELECT FOR UPDATE` equivalent (advisory locks in PostgreSQL via Supabase functions)
- Create a `trades` table with idempotent trade IDs (UUID), not just increments
- Test with concurrent trade simulations in QA
- Add database-level constraints: `UNIQUE` on trade ID, check inventory before insert

**Phase to Address:** Phase 2 (Trading) - must be baked into trade schema from the start

**Severity:** CRITICAL

---

### Pitfall 3: Missing Stickers Hard to Find / Impossible to Search

**Description:**
As the collection grows to 600+ stickers (typical for FIFA album), finding what's missing becomes:
- Manual counting ("Do I have #47 Brazil?")
- Slow filtering (app hangs when filtering 600 items)
- No way to see "I need these 47 stickers to complete"

Users eventually give up tracking and switch apps. This especially hurts if the app is supposed to help users complete albums.

**Example Scenario:**
- Collection view shows all 600 stickers
- User scrolls to find what they're missing (no search, no filter)
- Takes 2+ minutes
- User trades anyway without knowing they already have it
- Gets frustrated, uninstalls

**Warning Signs:**
- Users report "I can't find what I'm missing"
- Collection view scrolls slowly on older devices
- Users duplicate trades (trading for stickers they already own)
- Low engagement in trading feature

**Prevention:**
- Implement fast search from launch (SQLite full-text search locally, Supabase fuzzy search for API)
- Add filter toggles: "Missing Only", "Duplicates", "Need for Trades"
- Compute and cache "missing count" in UI, not real-time calculation
- For large collections, paginate or virtualize list (only render visible items)
- Add visual indicators: color-code missing stickers, show completion % by team
- Local SQLite index on (player_number, team_id) for instant lookups
- Consider album view (grid showing completion per team) as primary UI, not linear list

**Phase to Address:** Phase 1 (Foundation) + Phase 2 (UI) - search indexing must support this from schema design

**Severity:** HIGH

---

### Pitfall 4: Image Loading Bottleneck

**Description:**
Each sticker typically has an image (player photo). Loading 600 images:
- Network: 600 small requests = network congestion
- Storage: 600 images (even compressed) = 50-200MB disk usage
- Memory: Loading all 600 at once = RAM spike = crashes on low-end devices
- Sync: Re-downloading images on every app restart wastes bandwidth and data

**Example Scenario:**
- User opens "My Collection" view (600 stickers)
- App starts loading all 600 sticker images in parallel
- After 10 seconds, 400 images loaded, UI scrolls fine
- User scrolls to bottom
- App tries to load remaining 200 images + scroll = stutter, battery drain
- On 2-year-old Android: app crashes

**Warning Signs:**
- App crashes when opening collection view with many stickers
- "Loading..." spinner persists for 20+ seconds
- High data usage (users report consuming 100MB+ per session)
- Battery drains quickly during app use
- Images don't load on slow networks (3G)

**Prevention:**
- Use lazy loading + image caching (CachedNetworkImage in Flutter)
- Cache images locally with SQLite blob storage or filesystem (only re-download on manual refresh)
- Implement progressive image loading: low-res placeholder → high-res in background
- Set image size limits: max 100KB per sticker (compress server-side)
- Use WebP format instead of PNG/JPG (smaller, better quality)
- Batch image requests: not 600 parallel, but 5-10 concurrent max
- For trading view, show thumbnail (50x50) not full res, load full only on tap
- Consider sticker pack CDN with smart compression (Cloudflare, AWS CloudFront)

**Phase to Address:** Phase 1 (Foundation) - image strategy before building collection UI

**Severity:** HIGH

---

### Pitfall 5: Uncontrolled Supabase Real-Time Subscriptions

**Description:**
If the app subscribes to real-time updates for all stickers (`ON UPDATE TO stickers *`), or subscribes too broadly:
- Every other user's sticker update triggers a message to this client
- With 1000 concurrent users, each might get 10+ messages/second
- Supabase connection is flooded, CPU/battery drain on device
- App becomes unusable or crashes

**Example Scenario:**
```dart
// BAD: Listen to ALL sticker updates
final subscription = supabase
  .from('stickers')
  .on(RealtimeEventType.update, (_) => setState(() => _refreshCollection()))
  .subscribe();
// Now 500 other users' sticker updates are streamed to this device
```

**Warning Signs:**
- WebSocket connection continuously active (battery drain)
- "Connection timeout" or "Too many messages" errors
- Real-time features lag or disconnect frequently
- CPU spike when other users trade

**Prevention:**
- Subscribe only to changes relevant to this user: filter by user_id or collection_id
- Use RLS policies to prevent broadcasting irrelevant data to all clients
- Debounce real-time updates: collect changes over 2 seconds, batch update UI once
- Unsubscribe when view closes (don't leave subscriptions hanging)
- Monitor WebSocket message count; alert if >10/sec
- Use targeted subscriptions (e.g., only my trades, only my collection)
- Consider polling for most features (less battery drain than real-time for infrequent changes)

**Phase to Address:** Phase 2 (Trading/Sync) - subscription strategy before adding real-time features

**Severity:** HIGH

---

### Pitfall 6: Insufficient Permission/RLS Design

**Description:**
Without proper Row-Level Security (RLS), users can:
- View other users' collections (privacy issue)
- See how many stickers others are trading away (market manipulation)
- Edit trades they're not part of
- Delete other users' data
- See deleted/archived trades

**Example Scenario:**
```sql
-- WRONG: No RLS policy
CREATE TABLE stickers (id, user_id, count, ...);
-- Any authenticated user can SELECT * FROM stickers
-- User A can see that User B has 100 Brazil stickers
-- User A knows User B's inventory and can avoid trades
```

**Warning Signs:**
- Users report seeing data they shouldn't
- Support tickets about "Someone deleted my collection"
- Users gaming trades based on seeing opponent inventory
- Data leakage (sensitive user info visible in API responses)

**Prevention:**
- Enable RLS on all tables from schema creation
- Write strict RLS policies:
  - `stickers`: User can SELECT/INSERT/UPDATE only their own stickers
  - `trades`: User can SELECT/UPDATE only trades they initiated or received
  - `users`: Users can SELECT public profile info only
- Test RLS by querying as different users (use Supabase test harness)
- Audit API endpoints for `WHERE user_id = auth.uid()` on all queries
- Use Supabase's RLS policy test feature before deploying
- Document which data is public vs private by design

**Phase to Address:** Phase 1 (Foundation) - RLS must be built into schema, not retrofitted

**Severity:** CRITICAL

---

### Pitfall 7: No Offline Inventory State / Optimistic Updates

**Description:**
User is offline and tries to mark a sticker as owned. The app makes a request that fails silently:
- Request is queued but never retried
- User thinks they updated their count
- They come online, but the change never syncs
- User's local state diverges from server

Alternatively: optimistic updates are applied to UI before confirmation, but never roll back on failure:
- User trades away sticker
- UI immediately shows sticker gone (looks successful)
- Network fails
- Trade never actually occurred on server
- User thinks they traded but didn't

**Example Scenario:**
1. User offline, marks they have 5 Brazil-#5
2. Taps "Save" - request queues (no indication)
3. User closes app
4. Later, comes online
5. Collection still shows old count because request was never retried

**Warning Signs:**
- Users report changes not syncing after going offline
- Discrepancies between what user thinks they have vs server
- "Saved" notification is shown but data never reaches server
- Users confused about whether they actually traded

**Prevention:**
- Implement request queue with SQLite persistence (store failed requests locally)
- Retry failed requests when network returns (exponential backoff)
- Add visual indicators: "Pending sync" badge next to unsaved changes
- Rollback optimistic updates if request fails (show original state, error message)
- Log all pending changes locally, sync on next online event
- Use Supabase `auth.onAuthStateChange()` + `InternetConnection` listener to detect online/offline
- Persist optimistic changes to local SQLite, mark with sync status
- For trades: don't show as confirmed until server ACK is received

**Phase to Address:** Phase 1 (Foundation) - sync queue architecture from start

**Severity:** HIGH

---

### Pitfall 8: N+1 Query Problem / Inefficient Data Fetching

**Description:**
When fetching collections with related data (player info, team names, trade history), the app:
- Fetches all stickers (1 query)
- For each sticker, fetches player details (600 queries)
- For each player, fetches team info (could be 1 query, but if done individually = 600 queries)

Total: 1201 queries instead of 3. This causes:
- Slow app startup
- Battery drain
- Network congestion
- Sync delays

**Example Scenario:**
```dart
// BAD: N+1 query
List<Sticker> stickers = await supabase.from('stickers').select('*').eq('user_id', userId);
for (var sticker in stickers) {
  final player = await supabase.from('players').select('*').eq('id', sticker.player_id);
  // Now we're doing 600+ queries
}
```

**Warning Signs:**
- "My Collection" takes 15+ seconds to load 600 stickers
- Network activity shows hundreds of small requests
- App freeze/jank during initial load
- Battery drains during sync

**Prevention:**
- Use joins in SQL queries: `SELECT stickers.*, players.*, teams.* FROM stickers JOIN players JOIN teams`
- Fetch all data in 1-2 queries, then hydrate locally
- Cache player/team data (rarely changes), don't refetch every app start
- Prefetch related data on demand, not one-by-one
- In Supabase, use `select('*, players(name, image), teams(name)')` syntax
- Batch queries: fetch 50 stickers at once with joins, repeat, not all-at-once
- Monitor API request count in logs; alert if >50 requests per collection load

**Phase to Address:** Phase 1 (Foundation) - query design before implementing data layer

**Severity:** HIGH

---

## Common Pitfalls

### Pitfall 9: No Offline Collection View

**Description:**
User has downloaded their collection but loses network. They can't view it because the app requires a Supabase query to display stickers.

**Prevention:**
- Cache full collection to SQLite on first load
- Implement offline mode that uses local SQLite as source of truth
- Show "Offline" indicator, prevent trading but allow browsing
- Sync changes when connection returns

---

### Pitfall 10: Trades Without Confirmation or Cancellation Window

**Description:**
User initiates a trade and it completes immediately. They immediately realize they made a mistake but can't undo it. This leads to support requests and manual fixes.

**Prevention:**
- Implement trade status flow: "Pending" → "Accepted by other user" → "Completed"
- Allow either party to cancel before both confirm
- Add review screen before submitting trade
- Require explicit confirmation from both parties
- Store cancellation reason for analytics

---

### Pitfall 11: No Duplicate Sticker Management

**Description:**
User has 5 copies of Brazil-#5. The app shows only "1x Brazil-#5" or gets confused about which copy was traded.

**Prevention:**
- Store individual sticker instances, not just counts
- Each instance gets a unique ID (even if it's the same player)
- When trading, specify which instance is being traded
- Show quantity badge in UI, but manage as individual records in DB

---

### Pitfall 12: Missing Pagination / Cursor Limits

**Description:**
Querying 1000+ stickers at once from Supabase causes:
- Memory spike
- API timeout
- Slow UI rendering

**Prevention:**
- Implement pagination: fetch 50-100 stickers per request
- Use cursor-based pagination (not offset/limit which gets slow at high offsets)
- Implement infinite scroll with automatic pagination
- Cache pages locally to reduce API calls

---

### Pitfall 13: No Validation on Client Before Submission

**Description:**
User attempts to trade for a sticker they don't have, or trade away more than they own. The app doesn't validate locally, so:
- Bad request hits server
- User sees error message, frustration
- No guidance on what's wrong

**Prevention:**
- Validate before allowing trade submission:
  - Do I have the stickers I'm offering? (count >= trade amount)
  - Am I not already trading these stickers? (no double-commit)
- Show real-time validation errors during trade setup
- Disable "Submit Trade" button if invalid
- Provide clear error messages: "You only have 2 of this sticker"

---

### Pitfall 14: No Timestamp / Audit Trail

**Description:**
User reports a trade never happened, but you have no record of when it was initiated, modified, or completed. Support can't help.

**Prevention:**
- Add `created_at`, `updated_at`, `synced_at` timestamps to all tables
- For trades, add `initiated_at`, `accepted_at`, `completed_at`
- Log user actions locally (client-side logging)
- Store API response timestamps to detect clock skew
- Consider audit table for sensitive operations (trades, inventory changes)

---

### Pitfall 15: Image URLs Without Fallback

**Description:**
Sticker image URL changes or is deleted on server. Collection view breaks with broken image placeholders.

**Prevention:**
- Cache images locally (filesystem, not just memory)
- Show placeholder/default image if load fails
- Don't rely on external URLs; consider storing images in Supabase Storage
- Version image URLs or use hash-based naming
- Test image URL handling on slow/unreliable networks

---

### Pitfall 16: No Rate Limiting on Trades

**Description:**
Malicious user creates 1000 trades per minute, flooding the system or trading bots spam the feed.

**Prevention:**
- Implement server-side rate limits: max N trades per user per minute
- Add Supabase function that enforces limits
- RLS policy should block excessive queries
- Alert on unusual trading activity (user A trades 100x in 5 minutes)

---

### Pitfall 17: Floating-Point Calculations on Inventory

**Description:**
If inventory counts are stored as floats or calculated with floating-point math, rounding errors accumulate (user has 2.9999999 stickers instead of 3).

**Prevention:**
- Store counts as INTEGER, never float
- Do all math with integers
- Test edge cases: max int overflow, negative numbers

---

### Pitfall 18: No User Feedback for Slow Operations

**Description:**
User initiates a large sync (hundreds of stickers) and the app goes silent. User thinks it crashed, forces quit, and corrupts data.

**Prevention:**
- Show progress bar for long operations (syncing N of 600 stickers)
- Use async/await patterns, don't block UI thread
- Provide estimated time to completion
- Allow cancellation
- Log detailed sync status for debugging

---

## Phase-Specific Warnings

| Phase | Topic | Likely Pitfall | Mitigation |
|-------|-------|----------------|-----------|
| **Phase 1: Foundation** | Schema Design | Missing timestamps, weak RLS, N+1 query patterns | Design with sync/permissions/queries in mind from day 1 |
| **Phase 1: Foundation** | Local Sync | Unidirectional sync, lost updates | Implement CRDT or operational transforms early |
| **Phase 1: Foundation** | Image Strategy | No caching, all images in memory | Cache to SQLite/filesystem, lazy load |
| **Phase 2: Trading** | Transaction Design | Race conditions, double-spending | Use database transactions + optimistic locking |
| **Phase 2: Trading** | Confirmation Flow | No undo, instant commits | Implement confirmation workflow (Pending → Accepted → Completed) |
| **Phase 2: Real-time** | Subscriptions | Flooded with irrelevant updates | Use RLS + targeted subscriptions, not broadcast to all |
| **Phase 3: Offline** | Sync Strategy | Silent failures, no retry queue | Persistent request queue, retry on online event |
| **Phase 3: Offline** | Data Consistency | Stale cache, conflicts | Version numbers, conflict resolution strategy |

---

## Severity & Phase Summary

| Severity | Pitfall | Phase to Address | Impact |
|----------|---------|------------------|--------|
| CRITICAL | Unidirectional Sync | Phase 1 | Data loss, user distrust |
| CRITICAL | Race Conditions | Phase 2 | Double-spending, inventory corruption |
| CRITICAL | Insufficient RLS | Phase 1 | Privacy breach, data leakage |
| HIGH | Missing/Unsearchable | Phase 1 + 2 | Poor UX, user abandonment |
| HIGH | Image Loading | Phase 1 | Crashes, battery drain, data waste |
| HIGH | Uncontrolled Subscriptions | Phase 2 | Battery drain, connection issues |
| HIGH | No Offline State | Phase 1 | Lost changes, user frustration |
| HIGH | N+1 Queries | Phase 1 | Slow startup, network waste |
| MEDIUM | No Offline View | Phase 3 | Limited offline experience |
| MEDIUM | Unvalidated Trades | Phase 2 | Poor UX, server errors |
| MEDIUM | No Audit Trail | Phase 1 | Support nightmare |
| MEDIUM | Image Fallback | Phase 1 | Broken UI |
| MEDIUM | No Rate Limiting | Phase 2 | Spam, system abuse |
| MEDIUM | Integer Storage | Phase 1 | Rounding errors |
| MEDIUM | No Progress Feedback | Phase 3 | Perceived crashes, data corruption |

---

**Research Confidence:** MEDIUM

Recommendations based on:
- Standard mobile app architecture patterns
- Well-documented Supabase integration issues
- Common pitfalls in offline-first and real-time sync systems
- Industry practices for collection/trading apps

**Note:** These findings should be validated through:
1. Community feedback (Flutter/Supabase forums, GitHub issues)
2. Phase-specific research during implementation
3. QA testing, especially concurrent trade scenarios
4. User testing with the offline experience
