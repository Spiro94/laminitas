# Architecture Research: Laminitas

**Project:** Panini 2026 FIFA World Cup Album Tracker  
**Domain:** Flutter + Supabase sticker collection app  
**Research Date:** 2026-05-07  
**Confidence:** MEDIUM (based on Flutter/Supabase patterns, not ecosystem search)

---

## Executive Summary

A sticker collection tracker requires clean separation between:
1. **Authentication** (user identity, login state)
2. **Collection State** (which stickers user owns)
3. **Album Metadata** (sticker info, albums, sets)
4. **Trading Engine** (swap requests, transaction log)

Flutter's reactive state model pairs well with Supabase's real-time subscriptions. The recommended architecture uses Repository pattern for data access, with clear boundaries between UI, business logic, and persistence layers.

---

## Core Components

### 1. Authentication Layer
**Responsibility:** User identity, login/signup, session management  
**Depends on:** Supabase Auth  
**Communicates with:** Repository layer, State management

**Key concerns:**
- Session persistence across app restarts
- Refresh token management
- Logout should clear local cache

### 2. Repository Layer (Data Access)
**Responsibility:** Abstract data source (Supabase), provide clean API to state management  
**Depends on:** Supabase client, local cache (optional)  
**Communicates with:** State management, models

**Repositories needed:**
- `UserRepository` — User profiles, preferences
- `AlbumRepository` — Album definitions, sticker metadata
- `CollectionRepository` — User's owned stickers
- `TradeRepository` — Trade requests, transaction history

**Pattern:** Repository pattern shields UI from Supabase implementation details. Enables offline-first logic and caching.

### 3. State Management
**Recommendation:** Riverpod (provider-based) or Bloc pattern  
**Responsibility:** Expose reactive data streams to UI  
**Depends on:** Repositories  
**Communicates with:** UI widgets

**Why Riverpod over Bloc:**
- Simpler boilerplate for Flutter + Supabase
- Built-in async data handling (AsyncValue)
- Family modifiers for parameterized data (album ID, user ID)
- Easier to test

### 4. Models & Entities
**Responsibility:** Type-safe data structures  
**Depends on:** Nothing (pure Dart)  
**Key entities:**
- User (id, email, username, createdAt)
- Album (id, name, year, totalStickers, imageUrl)
- Sticker (id, albumId, number, name, rarity, imageUrl)
- CollectionItem (id, userId, stickerId, quantity, obtainedAt)
- Trade (id, initiatorId, targetUserId, offeredStickers[], requestedStickers[], status, createdAt)

**Pattern:** Use `freezed` for immutable model classes with copyWith(), equality, toString()

### 5. Local Cache Layer (Optional but Recommended)
**Responsibility:** Offline support, reduce network calls  
**Technology:** SQLite via `sqflite` or `drift`  
**Depends on:** Models  
**Communicates with:** Repository layer

**Use case:**
- Cache album metadata (rarely changes)
- Cache user's collection (sync on open/when online)
- Queue offline trades (sync when online)

**Strategy:** Cache-first for albums, server-first for collection & trades

### 6. UI Layer
**Responsibility:** Display data, handle user input  
**Depends on:** State management (providers)  
**Communicates with:** Nothing (reactive, not imperative)

**Key screens:**
- Authentication (login/signup)
- Album browser (see all stickers)
- My Collection (what I own)
- Trade screen (offer/request stickers)
- User profile (username, stats)

---

## Data Model

### Entity Relationships

```
User (1)
  ├── CollectionItem (many) → Sticker
  ├── Trade (many, as initiator)
  ├── Trade (many, as target)
  └── Profile (1)

Album (1)
  └── Sticker (many)
```

### Detailed Entities

#### User
```dart
class User {
  final String id;           // UUID from Supabase auth
  final String email;        // From auth provider
  final String username;     // Display name
  final String? avatarUrl;   // Profile picture
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

#### Album
```dart
class Album {
  final String id;           // UUID
  final String name;         // "Panini 2026 World Cup"
  final int year;            // 2026
  final String country?;     // For regional variants
  final int totalStickers;   // Total in set
  final String? imageUrl;    // Album cover
  final DateTime createdAt;
}
```

#### Sticker
```dart
class Sticker {
  final String id;           // UUID
  final String albumId;      // Foreign key
  final int number;          // Position in album (1-682)
  final String name;         // Player name
  final String? team;        // Team (if applicable)
  final String rarity;       // "common" | "silver" | "gold"
  final String? imageUrl;    // Card image
  final DateTime createdAt;
}
```

#### CollectionItem
```dart
class CollectionItem {
  final String id;           // UUID
  final String userId;       // Foreign key
  final String stickerId;    // Foreign key
  final int quantity;        // Duplicates owned (usually 1-3)
  final bool isDuplicate;    // Flag for trading
  final DateTime obtainedAt;
}
```

#### Trade
```dart
class Trade {
  final String id;           // UUID
  final String initiatorId;  // Who started (foreign key)
  final String targetId;     // Who they're trading with
  final List<String> offeredStickerIds;    // What initiator offers
  final List<String> requestedStickerIds;  // What initiator wants
  final String status;       // "pending" | "accepted" | "rejected" | "completed"
  final DateTime createdAt;
  final DateTime? completedAt;
}
```

---

## Data Flow

### Normal User Flow

```
User opens app
  ↓
AuthStateProvider checks Supabase session
  ├─ No session → AuthScreen (login/signup)
  │   ↓
  │   AuthRepository.signUp/signIn
  │   ↓
  │   Create User record in Supabase
  │   ↓
  │   → HomeScreen
  │
  └─ Session exists → HomeScreen
      ↓
      AppProvider loads:
        • CurrentUser (from auth)
        • MyCollection (from CollectionRepository)
        • AllAlbums (from AlbumRepository)
        • MyTrades (from TradeRepository)
      ↓
      Each provider has real-time subscription to Supabase
      ↓
      UI rebuilds when data changes
```

### Collection Update Flow (Sticker Obtained)

```
User scans barcode / enters sticker number
  ↓
CollectionScreen.addSticker(stickerId)
  ↓
CollectionRepository.addToCollection(userId, stickerId)
  ↓
INSERT INTO collection_items (userId, stickerId, quantity: 1)
  ↓
Supabase broadcasts to all subscribers
  ↓
MyCollectionProvider notifies UI
  ↓
CollectionScreen rebuilds (new sticker appears, progress updates)
```

### Trade Flow

```
User initiates trade
  ↓
TradeScreen.createTrade(targetUserId, offeredIds[], requestedIds[])
  ↓
TradeRepository.createTrade()
  ↓
INSERT INTO trades (initiatorId, targetId, offered[], requested[], status: "pending")
  ↓
Supabase broadcasts:
  • Update initiator's trades list
  • Update target user's "pending trades" notification
  ↓
Target user receives notification (if online)
  ↓
Target accepts/rejects
  ↓
UPDATE trades SET status: "accepted"
  ↓
If accepted:
  • CollectionRepository moves stickers atomically
  • Creates transaction record
  • Updates both users' collections
```

### Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                        UI Layer                               │
│  (AuthScreen, HomeScreen, CollectionScreen, TradeScreen)    │
└────────────────────────┬────────────────────────────────────┘
                         │ watches/calls
                         ↓
┌─────────────────────────────────────────────────────────────┐
│               State Management (Riverpod)                     │
│  authStateProvider, currentUserProvider, myCollectionProvider│
│  allAlbumsProvider, myTradesProvider                          │
└────────────────────────┬────────────────────────────────────┘
                         │ depends on
                         ↓
┌─────────────────────────────────────────────────────────────┐
│              Repository Layer                                 │
│  • AuthRepository (login, signup, logout)                    │
│  • UserRepository (profile, stats)                           │
│  • AlbumRepository (fetch album & sticker metadata)          │
│  • CollectionRepository (user's collection CRUD)            │
│  • TradeRepository (trade requests, accept/reject)          │
└────────────────────────┬────────────────────────────────────┘
                         │ reads/writes
                         ↓
┌─────────────────────────────────────────────────────────────┐
│          Supabase Client + Real-time Subscriptions           │
│  (PostgreSQL with Row-Level Security policies)              │
└─────────────────────────────────────────────────────────────┘
                         │
                         ↓ (optional)
┌─────────────────────────────────────────────────────────────┐
│         Local Cache (SQLite) for Offline Support             │
│  (Albums, collection snapshot, pending trades queue)        │
└─────────────────────────────────────────────────────────────┘
```

---

## Data Flow Rules (Critical Constraints)

### Authentication-First
- **No unauthenticated requests to Supabase** except for signup
- AuthStateProvider must resolve before any other provider initializes
- Logout must clear all cached data immediately

### Collection Ownership
- **Only authenticated user can see their own collection**
- Supabase RLS policies: `WHERE user_id = auth.uid()`
- Other users can see aggregate stats (total count) but not specific stickers

### Trade Safety
- **Atomic operations:** Check both users have offered stickers before updating
- Use Supabase transactions or functions for multi-table updates
- Never trust client-side validation for sticker ownership

### Notification Channel
- **Real-time vs poll:**
  - Use Supabase subscriptions for trades (user needs to accept/reject)
  - Poll for collection updates (less critical, can be manual refresh)
  - Consider push notifications for trade requests (Firebase Cloud Messaging)

---

## Sync Strategy

### Recommendation: Hybrid (Server-first with optional offline cache)

| Data Type | Strategy | Rationale |
|-----------|----------|-----------|
| **Authentication** | Server-first, cache token | Must be verified by server; token cached locally |
| **Album Metadata** | Cache-first, hourly refresh | Rarely changes; safe to cache for offline |
| **My Collection** | Server-first, sync on app open | Critical data; must reflect reality; cache for offline |
| **Trade Requests** | Real-time subscriptions | Time-sensitive; users need instant updates |
| **Trade History** | Cache-first, sync on demand | Historical data; not time-critical |

### Implementation Details

#### Supabase Subscriptions (Real-time)
Use for:
- My collection items (when trading)
- Incoming trade requests
- Accepted/rejected trades

```dart
// Subscribe to trades
supabase
  .from('trades')
  .on(RealtimeListenTypes.all, =(payload) {
    // Update trades provider
  })
  .subscribe();
```

#### Polling (Manual Refresh)
Use for:
- Album browser (user-initiated)
- Collection progress (on screen focus)

```dart
// User pulls down to refresh
Future<void> refreshCollection() async {
  await collectionRepository.fetchUserCollection(userId);
}
```

#### Local Cache (SQLite)
Use for:
- Album metadata (sync once per app session)
- Collection snapshot (sync on app open)
- Queued trades (offline creation, sync when online)

```dart
// On app startup
Future<void> initializeCache() async {
  await cacheService.syncAlbums();
  await cacheService.syncMyCollection();
}
```

### Offline Scenario
1. User offline, no internet
2. Can view cached albums, cached collection
3. Cannot perform trades (requires server verification)
4. Can queue trades locally (stored in SQLite)
5. When online, queue syncs to Supabase

---

## Suggested Build Order

### Phase 1: Foundation (Weeks 1-2)
**Goal:** Get authentication and basic data loading working

1. **Project Setup & Auth**
   - Initialize Flutter with Supabase
   - Create authentication layer (AuthRepository)
   - Implement AuthStateProvider (Riverpod)
   - Build LoginScreen, SignupScreen
   - **Why first:** No other feature works without auth

2. **Data Models**
   - Define User, Album, Sticker entities (freezed classes)
   - Create type-safe Supabase client
   - **Why next:** Unblocks repository layer

3. **Album Repository & Supabase Schema**
   - Create `albums` and `stickers` tables in Supabase
   - Seed data (2026 World Cup stickers)
   - Build AlbumRepository
   - Implement AllAlbumsProvider
   - **Why here:** Albums are read-only reference data; safe to implement early

### Phase 2: Collection Tracking (Weeks 3-4)
**Goal:** User can add/view their stickers

4. **Collection Schema & Repository**
   - Create `collection_items` table
   - Build CollectionRepository (CRUD for stickers)
   - Implement MyCollectionProvider (real-time subscription)
   - **Why:** Core feature; depends on auth and models

5. **Collection UI**
   - Build HomeScreen (shows progress, album selection)
   - Build CollectionScreen (list of owned stickers)
   - Build AlbumDetailScreen (add stickers, see which you're missing)
   - **Why:** Now that data layer exists, build UI

6. **Barcode/Manual Entry**
   - Add `barcode` scanning library (ML Kit)
   - Build ScannerScreen or input dialog
   - **Why:** UX enhancement for adding stickers

### Phase 3: Trading Engine (Weeks 5-6)
**Goal:** Users can trade stickers with each other

7. **Trade Schema & Repository**
   - Create `trades` table (see data model above)
   - Build TradeRepository
   - Implement MyTradesProvider
   - Implement PendingTradesProvider
   - **Why:** All prerequisites in place

8. **Trade UI & Logic**
   - Build TradeScreen (search other users, select stickers)
   - Build TradeRequestDialog
   - Build PendingTradesScreen (accept/reject)
   - Build TradeHistoryScreen
   - **Why:** Now that trade data layer exists

9. **User Search & Discovery**
   - Build user search (fuzzy match on username)
   - Show user profile (sticker count, want list, have list)
   - **Why:** Needed to initiate trades

### Phase 4: Polish & Offline (Weeks 7-8)
**Goal:** Smooth UX, offline support

10. **Local Cache (SQLite)**
    - Implement cache service (sqflite)
    - Cache albums on startup
    - Cache collection on app open
    - Queue trades offline
    - **Why:** Offline support; improves perceived performance
    - **Note:** Non-blocking; can defer if running behind

11. **Notifications & Sync**
    - Real-time subscription to trade requests
    - Push notifications (Firebase Cloud Messaging)
    - Background sync for trades
    - **Why:** Improves UX but not blocking

12. **Statistics & Achievements** (Nice-to-have)
    - User dashboard (completion %, trading stats)
    - Achievements (first trade, 10% complete, etc.)
    - **Why:** Gamification; can be deferred

---

## Component Dependencies

```
Phase 1:
  AuthRepository (no deps)
    ↓
  AuthStateProvider (depends on AuthRepository)
  AllAlbumsProvider (depends on AlbumRepository)
    ↓
  LoginScreen, SignupScreen, HomeScreen (depend on providers)

Phase 2:
  CollectionRepository (depends on AlbumRepository, models)
    ↓
  MyCollectionProvider (depends on CollectionRepository)
    ↓
  CollectionScreen (depends on providers)

Phase 3:
  TradeRepository (depends on CollectionRepository, models)
    ↓
  MyTradesProvider, PendingTradesProvider
    ↓
  TradeScreen, PendingTradesScreen (depend on providers)

Phase 4:
  CacheService (depends on models)
    ↓
  Repositories use CacheService
    ↓
  Providers sync with cache
```

---

## Architecture Patterns to Follow

### 1. Repository Pattern
Abstracts data source (Supabase) from business logic.

```dart
// Good
class CollectionRepository {
  Future<void> addSticker(String userId, String stickerId) async {
    return supabase
      .from('collection_items')
      .insert({'user_id': userId, 'sticker_id': stickerId});
  }
}

// UI calls repository, not Supabase directly
```

### 2. Provider Pattern (Riverpod)
Exposes reactive data streams.

```dart
final myCollectionProvider = StreamProvider<List<CollectionItem>>((ref) {
  return ref.watch(collectionRepositoryProvider)
    .watchUserCollection(ref.watch(authProvider).uid!);
});
```

### 3. Immutable Models (freezed)
Type-safe, easy equality checks.

```dart
@freezed
class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String username,
  }) = _User;
  
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
```

### 4. Row-Level Security (RLS) in Supabase
Enforce data ownership at database layer, not in code.

```sql
-- Only user can see their own collection
CREATE POLICY "Users can view their own collection"
  ON collection_items FOR SELECT
  USING (user_id = auth.uid());

-- Only user can edit their own collection
CREATE POLICY "Users can edit their own collection"
  ON collection_items FOR UPDATE
  USING (user_id = auth.uid());
```

### 5. Real-time Subscriptions
Listen to specific tables for live updates.

```dart
final myTradesStreamProvider = StreamProvider<List<Trade>>((ref) async* {
  final uid = ref.watch(authProvider).uid!;
  yield* supabase
    .from('trades')
    .stream(primaryKey: ['id'])
    .eq('target_id', uid)  // Trades sent to me
    .order('created_at', ascending: false);
});
```

---

## Anti-Patterns to Avoid

### 1. ❌ Supabase Queries in UI Widgets
**Bad:**
```dart
// Don't do this
build(BuildContext context) {
  supabase.from('stickers').select();  // In widget tree!
  return Text('...');
}
```

**Good:**
```dart
// Use providers
final stickersProvider = FutureProvider(...);
// Widget watches provider
```

### 2. ❌ Client-Side Ownership Validation
**Bad:**
```dart
// Never trust this
if (myCollection.contains(stickerId)) {
  // Propose trade
}
```

**Good:**
```dart
// Let server verify via RLS
// If user can't read the sticker, RLS blocks it
```

### 3. ❌ Fetching All Data Without Filtering
**Bad:**
```dart
// This loads entire database
supabase.from('collection_items').select();
```

**Good:**
```dart
// Filter by user
supabase.from('collection_items')
  .select()
  .eq('user_id', currentUserId);
```

### 4. ❌ Storing Sensitive Data Locally
**Bad:**
```dart
// Never cache auth tokens in SharedPreferences
prefs.setString('token', supabaseToken);
```

**Good:**
```dart
// Supabase handles token storage
// Use Supabase's built-in session management
```

### 5. ❌ Synchronous Network Calls
**Bad:**
```dart
// Blocks UI
final collection = await fetchCollection();
setState(() { this.collection = collection; });
```

**Good:**
```dart
// Async via provider (non-blocking, shows loading state)
final collection = ref.watch(myCollectionProvider);
if (collection.isLoading) return CircularProgressIndicator();
```

---

## Deployment Considerations

### Database Schema (Supabase PostgreSQL)

Key tables to create:

```sql
-- Users (extends Supabase auth)
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  email TEXT UNIQUE NOT NULL,
  username TEXT UNIQUE NOT NULL,
  avatar_url TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Albums
CREATE TABLE albums (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  year INTEGER NOT NULL,
  country TEXT,
  total_stickers INTEGER NOT NULL,
  image_url TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Stickers
CREATE TABLE stickers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  album_id UUID NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
  number INTEGER NOT NULL,
  name TEXT NOT NULL,
  team TEXT,
  rarity TEXT,  -- 'common', 'silver', 'gold'
  image_url TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(album_id, number)
);

-- User's Collection
CREATE TABLE collection_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  sticker_id UUID NOT NULL REFERENCES stickers(id) ON DELETE CASCADE,
  quantity INTEGER DEFAULT 1,
  is_duplicate BOOLEAN DEFAULT FALSE,
  obtained_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, sticker_id)
);

-- Trades
CREATE TABLE trades (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  initiator_id UUID NOT NULL REFERENCES users(id),
  target_id UUID NOT NULL REFERENCES users(id),
  offered_sticker_ids UUID[] NOT NULL,  -- Array of sticker IDs
  requested_sticker_ids UUID[] NOT NULL,
  status TEXT DEFAULT 'pending',  -- 'pending', 'accepted', 'rejected', 'completed'
  created_at TIMESTAMP DEFAULT NOW(),
  completed_at TIMESTAMP,
  CHECK (initiator_id != target_id)
);

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE collection_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE trades ENABLE ROW LEVEL SECURITY;
```

### Environment Configuration

```dart
// lib/config/supabase_config.dart
class SupabaseConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xxx.supabase.co',
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
}
```

---

## Scalability Notes

### At 100 Users
- No optimization needed
- All data fits in memory
- Single Supabase project sufficient

### At 10K Users
- Add indexing to frequently queried columns:
  ```sql
  CREATE INDEX idx_collection_user_id ON collection_items(user_id);
  CREATE INDEX idx_trades_target_id ON trades(target_id);
  ```
- Consider pagination for collection lists
- Implement caching strategy

### At 100K+ Users
- Archive old trades (partition by month)
- Add connection pooling
- Consider read replicas for album/sticker queries
- Implement search indexing (PostgreSQL FTS or Algolia)

---

## Summary for Roadmap

**Recommended Phase Order:**
1. **Auth Foundation** — Make it work for a single user
2. **Album Metadata** — Reference data (read-only)
3. **Collection Tracking** — User's owned stickers
4. **Trading Engine** — Multi-user interaction
5. **Polish & Offline** — UX and offline support

**Critical Build Dependency:**
- Auth must work before anything else
- Models & repositories must be solid before UI
- Collection tracker before trading (trading depends on knowing user's inventory)

**Data Flow Philosophy:**
- UI is reactive (watches providers, never calls Supabase directly)
- Repositories are the data access layer
- RLS policies enforce security at database (not in code)
- Real-time subscriptions for time-sensitive data (trades)
- Polling/caching for reference data (albums)

---

*Architecture researched 2026-05-07. Confidence: MEDIUM (Flutter/Supabase patterns from training, not current ecosystem validation)*
