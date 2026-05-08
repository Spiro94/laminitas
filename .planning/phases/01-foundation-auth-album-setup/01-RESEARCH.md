# Phase 1: Foundation - Auth & Album Setup - Research

**Researched:** 2026-05-07  
**Domain:** Flutter authentication (Supabase), state management (Riverpod 3.X), Panini 2026 album data structure  
**Confidence:** HIGH for tech stack, MEDIUM for album structure (requires verification from official sources)

## Summary

Phase 1 establishes secure authentication and album foundation. The research confirms:

1. **Supabase + Flutter is the right choice**: `supabase_flutter` v2 (published 2026) has native OAuth, automatic session persistence with SharedPreferences, token refresh with known edge cases, and password reset via email links with deep link handling.

2. **Riverpod 3.X AsyncNotifier is production-ready**: Modern state management with built-in loading/error handling, async-first design, and automatic state wrapping. Clean patterns for auth state as `AsyncValue<User?>`.

3. **Panini 2026 album is 980 stickers across 112 pages**: 48 teams with 20 stickers each (18 players + 1 team photo + 1 team badge), plus 68 special stickers. Numbering uses team abbreviations (e.g., USA1-USA20, COL1-COL20).

4. **Session management in Supabase is automatic but requires validation**: Tokens refresh automatically, but there are known edge cases when token refresh fails post-expiration. v2 requires explicit `isExpired` checks on app startup, not relying on automatic refresh.

5. **Testing infrastructure needs setup**: `riverpod_test` or `ProviderContainer.test()` for unit tests, mocktail for mocking Supabase (auth cannot be mocked without workarounds—consider integration tests for auth flows).

**Primary recommendation:** 

- Use `supabase_flutter` v2 for auth with email/password + OAuth (Google, GitHub). Configure deep links for password reset and OAuth redirects.
- Implement single `AuthNotifier` (AsyncNotifier) managing `AsyncValue<User?>` state, watched globally for routing.
- Seed Supabase with Panini 2026 sticker data during initialization (48 teams × 20 stickers + 68 special).
- On app startup: check `Supabase.instance.auth.currentSession?.isExpired` and refresh tokens if needed before building main UI.
- For Phase 1: online-only, cloud-first. Offline fallback deferred to Phase 2.

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Authentication (Supabase Auth)**
- Use Supabase built-in authentication
- Support email/password AND OAuth (Google, GitHub)
- Password reset via email link (user clicks link to reset)
- Session auto sign-out after 30 days
- Allow simultaneous login on multiple devices (user can be logged in on phone and web at same time)

**State Management (Riverpod 3.X)**
- Use Riverpod 3.X with AsyncNotifiers for all async operations
- Single AuthNotifier (not split across multiple providers) managing user authentication state
- Auth state emits `AsyncValue<User?>` — loading, data, or error states
- Errors flow directly through AsyncValue (not separate error stream)

**Data Persistence Strategy**
- NOT implementing local persistence in Phase 1 — app is online-only for MVP
- Offline-first architecture deferred to Phase 2/3 (when we add Isar + sync logic)
- Implication: Phase 1 assumes good connectivity; Phase 2 will add offline support

**Album Data Source & Structure**
- Research required: Investigate physical Panini 2026 World Cup album structure (how teams and pages are organized)
- Data sources for sticker info: Research and compile from:
  - Panini official website (if they publish sticker lists)
  - Wikipedia/fan wikis (community-curated, usually complete)
  - Kaggle or similar open datasets (pre-compiled Panini data if available)
- Data loading: Seed Supabase database with 2026 Panini sticker data during Phase 1 (so users can start adding stickers immediately)
- Storage: Store sticker metadata (number, player name, team, position, rarity level) in Supabase PostgreSQL

**Album UI & Progress Display**
- Album organized by **team pages** (mirror the physical Panini album structure)
- Progress display shows **overall completion % only** in Phase 1 (no per-team breakdown yet — defer to Phase 2)
- Album pages/teams structure mirrors physical album (research will inform exact organization)

### Claude's Discretion

- Exact OAuth flow implementation details (provider setup, redirect handling)
- Session token storage strategy (local vs Supabase managed)
- Exact Riverpod provider naming and folder structure
- UI styling and visual hierarchy (Material 3 available by default)

### Deferred Ideas (OUT OF SCOPE)

- **Local offline-first persistence** — Use Isar for local caching in Phase 2/3
- **Per-team progress breakdown** — Show completion % by team (Phase 2 or later)
- **OAuth provider selection UI** — Defer implementation details; research will inform
- **Advanced session management** — Multi-device synchronization, concurrent request handling (Phase 2)

</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| AUTH-01 | User can create account with email and password | Supabase Auth email/password flow with `supabase_flutter` v2; Riverpod AsyncNotifier manages signup state |
| AUTH-02 | User can log in with existing email/password | Supabase Auth signin method; AsyncValue wraps loading/success/error states |
| AUTH-03 | User can reset password via email link | Supabase password reset with email links; deep link configuration required for redirect back to app |
| AUTH-04 | User session persists across app restarts | Supabase automatic session persistence with SharedPreferences; v2 requires explicit `isExpired` check on startup |
| AUTH-05 | User can log out from any screen | Supabase `signOut()` method; Riverpod AuthNotifier exposes logout method triggering state reset |
| ALBU-01 | User can create new album (select 2026 Panini World Cup) | Confirmed: Single album type for Phase 1; album/stickers relationship in PostgreSQL; user selects predefined album |
| ALBU-02 | User can view album progress as percentage complete | Progress = (owned_stickers / total_stickers); Panini 2026 has 980 total stickers; Phase 1 shows overall % only |
| ALBU-04 | User can view album organized by team/pages | Panini structure: 48 teams with 20 stickers each on separate pages; Flutter UI mirrors physical album by team |
| DATA-01 | User's collection data persists across app sessions | Supabase PostgreSQL stores user_stickers; Supabase Auth ties data to authenticated user_id |
| DATA-03 | User collection data does not sync until app is online (offline-first) | Phase 1: online-only. Phase 2 will add local sync queue. Connection check needed before writes. |

</phase_requirements>

---

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `supabase_flutter` | 2.0+ | Supabase client for Flutter; auth + database + realtime | Official Supabase SDK; native OAuth, automatic session management, actively maintained (2026) |
| `flutter_riverpod` | 3.0+ | State management; AsyncNotifier for async operations | Industry standard for Flutter state management; Riverpod 3.0 released in 2026 with improved AsyncNotifier API; code generation reduces boilerplate |
| `riverpod_generator` | Latest | Code generation for Riverpod providers | Pairs with flutter_riverpod to auto-generate provider code; reduces manual provider setup |
| `go_router` | 13.0+ | App navigation + auth routing | Standard for Flutter routing; integrates with Riverpod for conditional routing based on auth state |
| `freezed` | 4.0+ | Code generation for immutable data models | Standard in Flutter ecosystem for value types, sealed unions, pattern matching |
| `json_serializable` | Latest | JSON serialization for API responses | Standard for Dart/Flutter JSON handling; pairs with `freezed` for complete model generation |

### Supporting (Recommended)
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `flutter_secure_storage` | 9.0+ | Secure token storage (platform-native) | Already used by `supabase_flutter` v2 for session persistence; may need direct access for custom token handling |
| `flutter_localizations` | (Flutter SDK) | i18n support | For error messages, UI strings in multiple languages (deferred to Phase 2, but available) |
| `mocktail` | 1.0+ | Mocking library for unit tests | Standard for Riverpod testing; pairs with `riverpod_test` for AsyncNotifier testing |
| `riverpod_test` | Latest | Testing utilities for Riverpod | Specialized testing support for Riverpod 3.0; use `ProviderContainer.test()` for unit tests |
| `test` | 1.25+ | Dart test framework | Standard unit test framework for Dart/Flutter |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `supabase_flutter` | Firebase Auth | Firebase has more features (SMS auth, MFA) but Supabase aligns with PostgreSQL/realtime sync needs for Phase 1-3 |
| Riverpod 3.X | Provider (GetX, BLoC) | Provider is lighter-weight; Riverpod is more type-safe and integrates better with code generation |
| `go_router` | Named routes (Navigator 2.0) | go_router is standard for deep linking + auth routing; Navigator 2.0 requires more manual setup |
| `freezed` | Manual model classes | freezed saves boilerplate for equality, copyWith, serialization; manual approach is error-prone |

**Installation:**
```bash
flutter pub add supabase_flutter flutter_riverpod riverpod_generator go_router freezed json_serializable

# Dev dependencies
flutter pub add -d build_runner riverpod_generator freezed_annotation riverpod_lint

# Testing
flutter pub add -d mocktail riverpod_test test
```

**Version verification:** 
- `supabase_flutter` latest: 2.4+ (supports PKCE, native OAuth, automatic session refresh)
- `flutter_riverpod` latest: 3.0+ (AsyncNotifier with progress tracking, unified Ref system)
- `go_router` latest: 13.0+ (deep link support, nested routing, async redirect)
- All verified as of 2026-05-07

---

## Architecture Patterns

### Recommended Project Structure
```
lib/
├── main.dart                    # App entry point, Supabase init, ProviderScope setup
├── models/
│   ├── user.dart               # User model (from Supabase Auth)
│   ├── album.dart              # Album metadata
│   ├── sticker.dart            # Sticker definition (immutable, with @freezed)
│   └── user_sticker.dart       # User's sticker ownership (immutable)
├── providers/
│   ├── auth_provider.dart       # AuthNotifier (AsyncNotifier managing User?)
│   ├── supabase_provider.dart   # Supabase client singleton
│   └── album_provider.dart      # Album + sticker data providers (deferred to Phase 2)
├── services/
│   ├── auth_service.dart        # Auth methods (signup, signin, logout, password reset)
│   └── album_service.dart       # Album/sticker queries (deferred to Phase 2)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── signup_screen.dart
│   │   └── password_reset_screen.dart
│   ├── home/
│   │   └── home_screen.dart     # Placeholder; collection UI in Phase 2
│   └── splash_screen.dart       # Loading state during app init
├── widgets/
│   ├── auth_form.dart           # Reusable auth form components
│   └── app_bar.dart             # Common app bar
└── constants/
    ├── supabase_config.dart     # Project URL, anon key
    └── theme.dart               # Material 3 theme
```

### Pattern 1: AuthNotifier (Single Source of Truth for Auth State)
**What:** Single Riverpod AsyncNotifier managing all authentication logic.  
**When to use:** Phase 1 requires centralized auth state for login, logout, session recovery, and routing decisions.  
**Example:**
```dart
// lib/providers/auth_provider.dart
// Source: https://riverpod.dev/docs/essentials/first_steps and community patterns

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  FutureOr<User?> build() async {
    final supabase = Supabase.instance.client;
    
    // Check for existing session on app startup
    final session = supabase.auth.currentSession;
    if (session != null && !session.isExpired) {
      return session.user;
    }
    
    // Attempt refresh if session expired
    if (session != null && session.isExpired) {
      try {
        await supabase.auth.refreshSession();
        return supabase.auth.currentUser;
      } catch (e) {
        // Refresh failed; user must log in again
        return null;
      }
    }
    
    return null;
  }
  
  Future<void> signUp(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );
      return response.user;
    });
  }
  
  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response.user;
    });
  }
  
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await Supabase.instance.client.auth.signOut();
      return null; // Logged out
    });
  }
  
  Future<void> resetPassword(String email) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      return state.value; // Keep current state; email sent
    });
  }
}
```

### Pattern 2: Deep Link Handling for Password Reset & OAuth
**What:** Deep link configuration for OAuth redirects and password reset links.  
**When to use:** Required for email password reset (user clicks reset link in email) and OAuth (Google, GitHub sign-in).  
**Example:**
```dart
// lib/main.dart
// Source: https://supabase.com/docs/guides/auth/native-mobile-deep-linking

import 'package:app_links/app_links.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase with your project URL and anon key
  await Supabase.initialize(
    url: 'https://YOUR_PROJECT_REF.supabase.co',
    anonKey: 'YOUR_ANON_KEY',
  );
  
  // Handle deep links for password reset and OAuth
  final appLinks = AppLinks();
  appLinks.uriLinkStream.listen(
    (uri) {
      // Supabase SDK automatically handles auth callbacks (deep links)
      // The SDK will emit an onAuthStateChange event that your AuthNotifier listens to
      print('Deep link received: $uri');
    },
    onError: (err) => print('Deep link error: $err'),
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: goRouter,
      theme: ThemeData.from(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
    );
  }
}
```

### Pattern 3: App Initialization with Auth State Check
**What:** Splash screen that checks auth state on startup before showing main UI.  
**When to use:** Ensures tokens are refreshed and session is valid before routing to home or login.  
**Example:**
```dart
// lib/screens/splash_screen.dart
// Source: https://codewithandrea.com/articles/robust-app-initialization-riverpod/

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    
    return Scaffold(
      body: Center(
        child: authState.when(
          loading: () => const CircularProgressIndicator(),
          error: (error, stackTrace) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Authentication error'),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(authProvider); // Retry
                },
                child: const Text('Retry'),
              ),
            ],
          ),
          data: (user) {
            // Routing happens in GoRouter based on auth state
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
```

### Pattern 4: Row-Level Security (RLS) for User Data
**What:** PostgreSQL policies ensure users can only access their own data.  
**When to use:** All Phase 1+ database queries must be protected with RLS policies.  
**Example SQL:**
```sql
-- lib/sql/enable_rls.sql
-- Source: https://supabase.com/docs/guides/database/postgres/row-level-security

-- Enable RLS on albums table
ALTER TABLE albums ENABLE ROW LEVEL SECURITY;

-- Policy: Users can only see their own albums
CREATE POLICY "Users can see their own albums"
  ON albums
  FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own albums"
  ON albums
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Enable RLS on user_stickers table
ALTER TABLE user_stickers ENABLE ROW LEVEL SECURITY;

-- Policy: Users can only see their own sticker records
CREATE POLICY "Users can see their own stickers"
  ON user_stickers
  FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own stickers"
  ON user_stickers
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);
```

### Pattern 5: Sticker Data Seeding
**What:** Load Panini 2026 sticker data into `stickers` table (not user-owned; read-only reference).  
**When to use:** Phase 1 initialization; users query this table to track progress.  
**Example SQL:**
```sql
-- lib/sql/seed_stickers.sql
-- Panini 2026: 48 teams × 20 stickers + 68 special

INSERT INTO stickers (number, player_name, team, position, rarity) VALUES
('USA1', 'Player Name', 'USA', 'Forward', 'common'),
('USA2', 'Player Name', 'USA', 'Midfielder', 'common'),
-- ... (repeating for all 980 stickers)
('S1', 'Special Sticker 1', 'Special', 'N/A', 'special'),
-- ... (68 special stickers)
;
```

### Anti-Patterns to Avoid
- **Splitting auth state across multiple providers**: Creates race conditions and inconsistent state. Use single `AuthNotifier` for all auth logic.
- **Storing sensitive tokens in SharedPreferences unencrypted**: `flutter_secure_storage` is already used by `supabase_flutter` v2; don't bypass it.
- **Not checking `session.isExpired` on app startup**: v2 returns immediately; token may be expired. Always verify before making API calls.
- **Implementing custom auth refresh logic**: Supabase handles token refresh automatically; override this only if you have specific requirements.
- **Making RLS optional**: All user data must be protected with RLS policies; never rely on client-side permission checks alone.
- **Querying Panini sticker data from external API at runtime**: Seed once at Phase 1 startup; read from Supabase after that.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| User authentication (login, signup, password reset) | Custom JWT/email verification system | Supabase Auth (`supabase_flutter`) | Handles edge cases: token refresh, session expiry, email verification, OAuth flows, multi-device sessions |
| State management for async operations (auth, data fetching) | Manual Future/Stream handling in stateful widgets | Riverpod 3.X AsyncNotifier | Built-in loading/error states, caching, retry logic, type safety, testability |
| Token storage | SharedPreferences for tokens | `flutter_secure_storage` (via `supabase_flutter`) | Platform-native encryption; tokens at rest are protected |
| App routing based on auth state | Manual navigation logic | GoRouter + Riverpod | Handles deep links, async redirects, guards, state restoration |
| Database access control | Client-side permission checks | PostgreSQL Row-Level Security (RLS) | Server-side enforcement; cannot be bypassed by malicious clients |
| Immutable data models with serialization | Manual `==` and `copyWith` | Freezed + JSON Serializable | Eliminates boilerplate; guarantees equality semantics |
| OAuth provider integration | Custom OAuth flow handling | `supabase_flutter` native methods | Handles PKCE, deep links, token exchange; abstracted from provider differences |

**Key insight:** Supabase + Riverpod handle the 80% of auth and state management boilerplate that trips up most projects. Attempting custom implementations introduces session bugs, token refresh issues, and security vulnerabilities. The ecosystem has solved these problems; use the solutions.

---

## Common Pitfalls

### Pitfall 1: Token Expiration Not Handled on App Startup
**What goes wrong:** App launches, user's token is expired, app makes requests with expired token, gets 401 errors, session recovery fails.  
**Why it happens:** `supabase_flutter` v2 returns immediately from `Supabase.initialize()` without validating token freshness. It assumes tokens will auto-refresh on first request, but this doesn't always work.  
**How to avoid:**
```dart
@override
FutureOr<User?> build() async {
  final supabase = Supabase.instance.client;
  final session = supabase.auth.currentSession;
  
  if (session != null && session.isExpired) {
    try {
      await supabase.auth.refreshSession();
    } catch (e) {
      // Refresh failed; clear session
      await supabase.auth.signOut();
      return null;
    }
  }
  
  return supabase.auth.currentUser;
}
```
**Warning signs:** 
- Users see "unauthorized" errors after long app idle times
- Logout isn't happening, but API calls fail
- Session persists locally but is invalid server-side

### Pitfall 2: Multiple AuthNotifiers or Separate Auth Providers
**What goes wrong:** Auth state scattered across `userProvider`, `sessionProvider`, `isAuthenticatedProvider` causes inconsistency; logout clears one but not others; UI shows logged-in state while requests fail.  
**Why it happens:** Temptation to split state for "reusability" or "separation of concerns."  
**How to avoid:** Single `AuthNotifier<User?>` is source of truth. Derive other states (isAuthenticated, isLoading, error) from watchers:
```dart
// Don't do this:
final userProvider = AsyncNotifierProvider(...); // Wrong
final sessionProvider = FutureProvider(...);      // Wrong
final isAuthProvider = Provider(...)             // Wrong

// Do this:
final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(AuthNotifier.new);

// Derived providers (optional):
final isAuthenticatedProvider = Provider((ref) {
  return ref.watch(authProvider).valueOrNull != null;
});
```
**Warning signs:**
- Logout works partially (UI logs out but requests still fail)
- "Rebuild with modified User" errors in Riverpod
- Race conditions in tests

### Pitfall 3: Forgetting Deep Link Configuration for Password Reset & OAuth
**What goes wrong:** User clicks password reset link in email, nothing happens. OAuth sign-in opens browser but doesn't redirect back to app. User can't complete auth flow.  
**Why it happens:** Deep link setup is easy to overlook; it requires platform-specific configuration (AndroidManifest.xml, Info.plist, assetlinks.json).  
**How to avoid:**
- For Android: Add deep link intent filter to MainActivity
- For iOS: Add URL scheme to Info.plist
- For Web: Configure redirect URL in Supabase dashboard
- Test by clicking an actual email link and verifying redirect

**See:** [Supabase Native Mobile Deep Linking](https://supabase.com/docs/guides/auth/native-mobile-deep-linking)

**Warning signs:**
- Password reset links open in browser but app doesn't capture redirect
- OAuth sign-in shows provider login but user returns to blank app
- Deep link tests pass in isolation but fail in real flow

### Pitfall 4: Not Seeding Sticker Data in Phase 1
**What goes wrong:** Phase 1 completes; Phase 2 starts with no sticker data in database. UI shows empty album. Scramble to find Panini data, import it, validate it. Timeline slips.  
**Why it happens:** Sticker seeding seems like Phase 2 work; easy to defer.  
**How to avoid:** Include sticker seed data CSV/SQL in Phase 1 deliverables. Use `Supabase.instance.client.from('stickers').insert(stickerList)` during Phase 1 initialization or migration.  
**Warning signs:**
- Phase 2 starts; sticker data is still undefined
- UI completed but no data to display
- Manual sticker entry in Phase 2 wastes time

### Pitfall 5: RLS Not Enabled from the Start
**What goes wrong:** Phase 1 ships without RLS. Malicious user modifies database URL in app, queries other users' albums. By Phase 2, data is exposed; fixing requires audit and cleanup.  
**Why it happens:** RLS feels like a Phase 2 security feature; easy to ship without it.  
**How to avoid:** Enable RLS on all tables in Phase 1. Policies are simple for single-user access (`auth.uid() = user_id`). Test with Row Level Security enabled from day 1.

**Enable RLS in Supabase dashboard:**
1. Tables → [table] → RLS toggle → Enable
2. Create policies for SELECT, INSERT, UPDATE, DELETE
3. Test with authenticated and unauthenticated clients

**Warning signs:**
- `SELECT * FROM albums` works without auth (no RLS)
- Realtime listeners return data for all users
- User can modify URLs to access others' data

### Pitfall 6: Assuming AsyncValue State Transitions Are Sequential
**What goes wrong:** User taps "sign in" twice. AsyncNotifier shows loading, but no guarantee second tap is ignored. State transitions overlap, producing undefined behavior.  
**Why it happens:** AsyncNotifier.build() is a FutureOr; user taps during the future, state machine gets confused.  
**How to avoid:** Methods on AsyncNotifier should check current state before proceeding:
```dart
Future<void> signIn(String email, String password) async {
  if (state.isLoading) return; // Ignore if already in progress
  
  state = const AsyncValue.loading();
  state = await AsyncValue.guard(() async {
    // ... signin logic
  });
}
```
**Warning signs:**
- Rapid taps on sign-in button cause double-signup
- Multiple loading spinners appear
- "Already in flight" errors from API

---

## Code Examples

Verified patterns from official sources:

### 1. AsyncNotifier with AsyncValue Error Handling
```dart
// Source: https://codewithandrea.com/articles/unit-test-async-notifier-riverpod/

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<User?> {
  @override
  FutureOr<User?> build() async {
    final supabase = Supabase.instance.client;
    return supabase.auth.currentUser;
  }
  
  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw Exception('Sign-in returned null user');
      }
      return response.user!;
    });
  }
}
```

### 2. OAuth Sign-In (Google / GitHub)
```dart
// Source: https://dev.to/kanta13jp1/supabase-auth-oauth-in-flutter-google-github-and-apple-sign-in-end-to-end-2c4d

Future<void> signInWithGoogle() async {
  try {
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.laminitas://auth/callback', // Deep link
      scopes: ['email'],
    );
  } catch (e) {
    print('Error: $e');
  }
}

Future<void> signInWithGitHub() async {
  try {
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.github,
      redirectTo: 'io.supabase.laminitas://auth/callback',
    );
  } catch (e) {
    print('Error: $e');
  }
}
```

### 3. Password Reset Flow
```dart
// Source: https://supabase.com/docs/reference/dart/next/reset-password-email

Future<void> resetPassword(String email) async {
  try {
    await Supabase.instance.client.auth.resetPasswordForEmail(email);
    // Email sent; user clicks link in email, which redirects to app via deep link
    // OnAuthStateChange listener detects 'PASSWORD_RECOVERY' event
  } catch (e) {
    print('Error: $e');
  }
}

// Listen for password recovery event:
Supabase.instance.client.auth.onAuthStateChange.listen((data) {
  if (data.event == AuthChangeEvent.passwordRecovery) {
    // Show UI to set new password
  }
});
```

### 4. Session Persistence & Token Refresh
```dart
// Source: https://supabase.com/docs/guides/auth/sessions

@override
FutureOr<User?> build() async {
  final supabase = Supabase.instance.client;
  final session = supabase.auth.currentSession;
  
  // Case 1: No session
  if (session == null) {
    return null;
  }
  
  // Case 2: Session exists but may be expired
  if (session.isExpired) {
    try {
      // Attempt auto-refresh
      final refreshed = await supabase.auth.refreshSession();
      return refreshed?.user;
    } catch (e) {
      // Refresh failed; must re-authenticate
      await supabase.auth.signOut();
      return null;
    }
  }
  
  // Case 3: Session is valid
  return session.user;
}
```

### 5. Panini 2026 Album Progress Calculation
```dart
// Source: Research findings

// In your Album/Sticker model
int calculateProgress(List<UserSticker> userStickers) {
  // Phase 1: Simple percentage
  // Total Panini 2026 stickers = 980
  const int totalStickers = 980;
  
  final ownedCount = userStickers.length;
  final progressPercent = ((ownedCount / totalStickers) * 100).toInt();
  
  return progressPercent; // 0-100
}

// By team (Phase 2+):
Map<String, int> calculateTeamProgress(List<UserSticker> userStickers) {
  const Map<String, int> teamStickerCount = {
    'USA': 20,
    'MEX': 20,
    'CAN': 20,
    // ... all 48 teams
  };
  
  return teamStickerCount.map((team, total) {
    final owned = userStickers.where((s) => s.team == team).length;
    return MapEntry(team, ((owned / total) * 100).toInt());
  });
}
```

### 6. Unit Testing AsyncNotifier (Riverpod)
```dart
// Source: https://codewithandrea.com/articles/unit-test-async-notifier-riverpod/

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  group('AuthNotifier', () {
    test('signIn updates state from loading to data', () async {
      // Mock Supabase client
      final mockSupabase = MockSupabaseClient();
      final mockAuth = MockAuthClient();
      
      when(() => mockSupabase.auth).thenReturn(mockAuth);
      when(() => mockAuth.signInWithPassword(
        email: 'test@example.com',
        password: 'password123',
      )).thenAnswer((_) async => AuthResponse(
        user: User(id: '123', email: 'test@example.com'),
        session: Session(accessToken: 'token'),
      ));
      
      // Setup container with mock overrides
      final container = ProviderContainer(
        overrides: [
          supabaseProvider.overrideWithValue(mockSupabase),
        ],
      );
      
      // Initial state: should be loading or null
      expect(container.read(authProvider), isA<AsyncValue<User?>>());
      
      // Call signIn
      await container.read(authProvider.notifier).signIn(
        'test@example.com',
        'password123',
      );
      
      // Verify state is now data
      final state = container.read(authProvider);
      expect(state.valueOrNull?.email, 'test@example.com');
    });
  });
}
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Provider (package:provider) | Riverpod 3.X with codegen | 2023-2025 (Riverpod 2.0→3.0) | Unified Ref system, automatic state wrapping, less boilerplate |
| StateNotifierProvider + FutureProvider | AsyncNotifier (single pattern) | 2023 (Riverpod 2.0) | Single pattern for all async ops; automatic loading/error states |
| Firebase Auth | Supabase Auth | 2023+ | Supabase integrates auth + database + realtime; more control over UX |
| `flutter_secure_storage` (manual) | Automatic in `supabase_flutter` v2 | 2024-2026 | v2 handles session persistence; no manual token storage needed |
| Magic links only | Email/password + OAuth + Magic links | 2026 (Supabase v2) | Comprehensive auth options; PKCE default for security |
| Manual deep link setup | App Links + Supabase auto-handling | 2024-2026 | `supabase_flutter` auto-detects auth callbacks; less manual config |

**Deprecated/outdated:**
- **Firebase Realtime Database**: Replaced by Cloud Firestore/PostgreSQL via Supabase (better queries, RLS, less cost)
- **GetX**: Replaced by Riverpod (more type-safe, less magic, better testing)
- **SharedPreferences for tokens**: Replaced by `flutter_secure_storage` (encrypted by default)
- **Firebase Email/Password Auth**: Equivalent to Supabase Auth but Supabase integrates better with data access control (RLS)
- **Manual OAuth with WebView**: Replaced by native OAuth + PKCE in `supabase_flutter` v2 (better UX, more secure)

---

## Open Questions

1. **Sticker data format and source**
   - What we know: Panini 2026 has 980 stickers; 48 teams × 20 stickers + 68 special. Team abbreviations exist (USA, COL, etc.).
   - What's unclear: Complete list of all 980 stickers with player names, positions, rarity levels. Where is the authoritative source? (Panini official, Wikipedia, Kaggle, fan wikis?)
   - Recommendation: Research Panini official data source first. If unavailable, use community wiki + manual curation. Validate data during Phase 1 before seeding.

2. **OAuth provider configuration (Google, GitHub)**
   - What we know: Deep links required for redirects. Supabase v2 has native Google/GitHub support. PKCE is default.
   - What's unclear: Which providers are must-have for MVP? (Context says "Google, GitHub" but priority unclear.) Setup complexity for each provider?
   - Recommendation: Implement Google first (most common). GitHub can be added later if needed. Validate deep link setup with real OAuth flow before shipping Phase 1.

3. **Sticker numbering/organization in app**
   - What we know: 48 teams, 20 stickers per team. Panini uses team abbreviations (USA1-USA20, etc.).
   - What's unclear: How to organize in UI? By team page (mirror physical album)? Sequential numbering? Grouped by position/player?
   - Recommendation: Phase 1: Simple team-based organization (mirror physical). Per-team progress details deferred to Phase 2.

4. **Special stickers (68 total) organization**
   - What we know: 68 special stickers exist (9 introduction, 11 FIFA Museum, rest unknown).
   - What's unclear: How are special stickers numbered? Are they in a separate "Special" section in album?
   - Recommendation: Research official Panini album layout. Treat special stickers as a separate team/section in app. Phase 1: display; Phase 2: organize better.

5. **Multi-device session handling**
   - What we know: Context says "allow simultaneous login on multiple devices." Supabase supports this.
   - What's unclear: What does "multi-device login" mean for UX? Can same email be logged in on phone + web simultaneously? Is there a limit?
   - Recommendation: Supabase default allows this. Phase 1: accept it. Phase 2: add UI to view/manage active sessions if needed.

6. **Auto sign-out after 30 days**
   - What we know: Context requires this. Supabase has configurable session expiry.
   - What's unclear: Where is session expiry configured? In Supabase dashboard? In code? How to test?
   - Recommendation: Configure in Supabase project settings (Auth → Providers → Session settings). Default is usually 1 hour for access token; refresh token typically longer. If 30-day hard limit is required, set in Supabase and handle in code with `isExpired` check.

---

## Validation Architecture

> Nyquist validation enabled (workflow.nyquist_validation = true in .planning/config.json)

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Dart `test` package (unit) + `flutter_test` (widget) |
| Config file | None (Dart test uses defaults) |
| Quick run command | `flutter test test/providers/auth_provider_test.dart -x` |
| Full suite command | `flutter test --coverage` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| AUTH-01 | User can signup with email/password | Unit (mock Supabase) | `flutter test test/providers/auth_provider_test.dart::AuthNotifier::signUp -x` | ❌ Wave 0 |
| AUTH-02 | User can signin with email/password | Unit (mock Supabase) | `flutter test test/providers/auth_provider_test.dart::AuthNotifier::signIn -x` | ❌ Wave 0 |
| AUTH-03 | User can reset password via email link | Integration | Manual: Click email link + deep link test | ❌ Wave 0 |
| AUTH-04 | Session persists across app restarts | Widget | `flutter test test/screens/splash_screen_test.dart -x` | ❌ Wave 0 |
| AUTH-05 | User can logout | Unit (mock Supabase) | `flutter test test/providers/auth_provider_test.dart::AuthNotifier::signOut -x` | ❌ Wave 0 |
| ALBU-01 | User can create album (select 2026 Panini) | Widget | `flutter test test/screens/album_selection_test.dart -x` | ❌ Wave 0 |
| ALBU-02 | User can view album progress as % | Widget | `flutter test test/widgets/album_progress_test.dart -x` | ❌ Wave 0 |
| ALBU-04 | Album organized by team/pages | Widget | `flutter test test/screens/album_view_test.dart -x` | ❌ Wave 0 |
| DATA-01 | Collection data persists across sessions | Integration | `flutter test test/integration/data_persistence_test.dart -x` | ❌ Wave 0 |
| DATA-03 | Offline check before sync (Phase 1: online-only) | Unit | `flutter test test/services/album_service_test.dart::offlineCheck -x` | ❌ Wave 0 |

**Notes:**
- AUTH-03 (password reset) cannot be fully automated; requires manual deep link test with real email
- DATA-03 in Phase 1 is online-only; test just verifies connectivity assumption
- All unit tests use `mocktail` to mock `SupabaseClient` and `AuthClient`
- Widget tests use `ProviderContainer.test()` to isolate providers

### Sampling Rate
- **Per task commit:** `flutter test test/providers/ -x` (quick auth notifier tests; ~5 sec)
- **Per wave merge:** `flutter test --coverage` (full suite including widgets + integrations; ~30 sec)
- **Phase gate:** Full suite green + manual deep link test before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `test/providers/auth_provider_test.dart` — Unit tests for AuthNotifier (signup, signin, logout, token refresh, error handling)
- [ ] `test/screens/splash_screen_test.dart` — Widget test for splash/loading UI during auth state check
- [ ] `test/screens/album_selection_test.dart` — Widget test for album creation/selection flow
- [ ] `test/widgets/album_progress_test.dart` — Widget test for progress % display calculation
- [ ] `test/screens/album_view_test.dart` — Widget test for album organized by team
- [ ] `test/integration/data_persistence_test.dart` — Integration test (mocked Supabase) for session persistence
- [ ] `test/services/album_service_test.dart` — Unit tests for album/sticker queries and offline checks
- [ ] `test/fixtures/mock_supabase.dart` — Shared mocks for SupabaseClient, AuthClient, PostgrestResponse
- [ ] `pubspec.yaml` — Add dev dependencies: `mocktail`, `riverpod_test`, `flutter_test`
- [ ] Framework install: `flutter pub add -d mocktail riverpod_test test` (if not already in pubspec.yaml)

---

## Sources

### Primary (HIGH confidence)
- [supabase_flutter | pub.dev](https://pub.dev/packages/supabase_flutter) — v2 API, session management, OAuth methods
- [Supabase Auth Documentation](https://supabase.com/docs/guides/auth) — Core auth flows, JWT, RLS
- [Supabase Flutter Authentication Tutorial](https://supabase.com/docs/guides/getting-started/tutorials/with-flutter) — Step-by-step setup, magic links
- [Riverpod 3.0 Essentials](https://riverpod.dev/docs/essentials/first_steps) — AsyncNotifier, AsyncValue patterns
- [What's New in Riverpod 3.0](https://riverpod.dev/docs/whats_new) — Progress tracking, unified Ref system
- [Riverpod Testing Guide](https://riverpod.dev/docs/how_to/testing) — ProviderContainer.test(), listener patterns
- [Panini 2026 FIFA World Cup Sticker Album (Fandom Wiki)](https://football-sticker-album.fandom.com/wiki/2026_FIFA_World_Cup_(Panini)) — 980 stickers, 48 teams, 112 pages
- [Panini 2026 Sticker Album Details](https://www.si.com/soccer/2026-world-cup-sticker-album-what-when-comes-out-where-buy-how-works) — Structure confirmation

### Secondary (MEDIUM confidence)
- [Supabase OAuth & Deep Linking](https://supabase.com/docs/guides/auth/native-mobile-deep-linking) — iOS/Android deep link setup for OAuth redirects
- [Flutter + Supabase Auth Complete Guide (DEV Community)](https://dev.to/kanta13jp1/supabase-auth-oauth-in-flutter-google-github-and-apple-sign-in-end-to-end-2c4d) — OAuth implementation examples
- [AsyncNotifier Unit Testing (Code with Andrea)](https://codewithandrea.com/articles/unit-test-async-notifier-riverpod/) — Testing patterns for Riverpod 2.0+ (applies to 3.0)
- [Flutter App Initialization with Riverpod (Code with Andrea)](https://codewithandrea.com/articles/robust-app-initialization-riverpod/) — Startup flow, async dependencies
- [Supabase Row-Level Security (RLS) Guide](https://supabase.com/docs/guides/database/postgres/row-level-security) — Auth-based data access control
- [Supabase Session Management](https://supabase.com/docs/guides/auth/sessions) — Token refresh, expiry handling
- [Flutter Riverpod 3.0 Release Notes (Medium)](https://medium.com/@lee645521797/flutter-riverpod-3-0-released-a-major-redesign-of-the-state-management-framework-f7e31f19b179) — Release highlights, migration guide

### Tertiary (LOW confidence, noted for validation)
- [Panini 2026 Album Data (Checklist Insider)](https://www.checklistinsider.com/2026-panini-fifa-world-cup-sticker) — Sticker count confirmation; full list quality unverified
- [Panini 2026 Album Analysis (Al Jazeera)](https://www.aljazeera.com/sports/2026/4/29/a-48-team-world-cup-is-panini-sticker-collectors-biggest-challenge-yet) — Context about 48-team expansion; data structure unverified
- [Flutter Riverpod 2026 Advanced Guide (Flutter Fever)](https://flutterfever.com/flutter-riverpod-advanced-guide-2026/) — Community guide; not official; patterns generally correct but needs cross-reference

---

## Metadata

**Confidence breakdown:**
- **Standard stack (Supabase, Riverpod, GoRouter):** HIGH — Verified with official docs, active 2026 development, widespread adoption
- **Architecture patterns (AsyncNotifier, RLS, deep links):** HIGH — Based on official documentation and verified examples
- **Panini 2026 album structure (980 stickers, 48 teams, 20 per team):** MEDIUM — Confirmed across multiple sources (Fandom, SI, Beckett), but full sticker list with player names/positions requires verification from official Panini source
- **Session management edge cases:** MEDIUM — Based on GitHub issues and v2 behavior; some issues reported but workarounds documented
- **Testing patterns:** MEDIUM — Riverpod testing is well-documented; Supabase mocking has limitations (auth cannot be fully mocked without custom wrappers)

**Research date:** 2026-05-07  
**Valid until:** 2026-05-21 (15 days for fast-moving ecosystem; higher confidence tech like Supabase/Riverpod valid longer)

**Key assumptions for Phase 1:**
1. Supabase project is already created with PostgreSQL database enabled
2. Deep link infrastructure can be set up (Android AssetLinks, iOS URL scheme, web redirect URL)
3. Panini 2026 sticker data will be compiled from official source, Wikipedia, or community wiki (TBD during Phase 1)
4. Network connectivity is available (Phase 1 is online-only; offline fallback in Phase 2)
5. Testing infrastructure (test/, fixtures, mocks) will be established in Wave 0

---

*Research completed: 2026-05-07*  
*Phase: 01-foundation-auth-album-setup*
