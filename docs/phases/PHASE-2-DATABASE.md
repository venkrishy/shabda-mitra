# Phase 2: Database Integration (Still No Auth, Still Solo)

**Goal:** Add Supabase database backend while keeping the game playable without authentication using anonymous sessions.

**Timeline:** 1-2 weeks
**Priority:** P1 - High
**Dependencies:** Phase 1 complete

---

## Overview

Phase 2 integrates Supabase PostgreSQL database to store game data server-side while maintaining the solo gameplay experience. Users can still play without signing up, but their progress is now stored in the database using anonymous sessions.

## Scope

### In Scope
- Supabase PostgreSQL database setup
- Database schema implementation (sm_ prefixed tables)
- Drizzle ORM integration
- Anonymous user sessions
- Server-side game state storage
- Word lists in database
- User statistics in database
- Data migration from localStorage
- Row Level Security (RLS) policies for anonymous users

### Out of Scope
- User authentication (still Phase 3)
- Multiplayer features
- User profiles
- Social features

---

## Technical Architecture

```
┌─────────────────────────────────────────┐
│         User Browser                     │
│                                          │
│  ┌──────────────────────────────────┐   │
│  │       React Application          │   │
│  │                                  │   │
│  │  ┌────────────┐  ┌────────────┐ │   │
│  │  │  Game UI   │  │  Supabase  │ │   │
│  │  │ Components │  │   Client   │ │   │
│  │  └────────────┘  └──────┬─────┘ │   │
│  │                          │        │   │
│  │  ┌──────────────────────┘        │   │
│  │  │                               │   │
│  │  │  Drizzle ORM Layer            │   │
│  │  └───────────────────────────────┘   │
└──────────────────┼────────────────────────┘
                   │
                   │ HTTPS/REST
                   │
┌──────────────────▼────────────────────────┐
│         Supabase Cloud                    │
│                                           │
│  ┌────────────────────────────────────┐  │
│  │  PostgreSQL Database               │  │
│  │                                    │  │
│  │  - sm_game_sessions                │  │
│  │  - sm_game_states                  │  │
│  │  - sm_game_moves                   │  │
│  │  - sm_rupaksham_word_lists         │  │
│  │  - sm_user_stats                   │  │
│  │                                    │  │
│  │  RLS Policies (anonymous allowed)  │  │
│  └────────────────────────────────────┘  │
└───────────────────────────────────────────┘
```

---

## Database Tables (Phase 2 Subset)

### Tables Used in Phase 2

```sql
-- Anonymous session tracking
CREATE TABLE sm_game_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  game_type TEXT NOT NULL CHECK (game_type = 'rupaksham'),
  session_token TEXT UNIQUE, -- for anonymous users
  status TEXT NOT NULL CHECK (status IN ('active', 'completed')),
  settings JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

-- Game state
CREATE TABLE sm_game_states (
  session_id UUID PRIMARY KEY REFERENCES sm_game_sessions(id) ON DELETE CASCADE,
  state JSONB NOT NULL DEFAULT '{}',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Move history
CREATE TABLE sm_game_moves (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sm_game_sessions(id) ON DELETE CASCADE,
  move_type TEXT NOT NULL,
  move_data JSONB NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Word lists
CREATE TABLE sm_rupaksham_word_lists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  difficulty INTEGER DEFAULT 1,
  words JSONB NOT NULL,
  is_public BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Anonymous user stats
CREATE TABLE sm_user_stats (
  session_token TEXT PRIMARY KEY,
  games_played INTEGER DEFAULT 0,
  games_won INTEGER DEFAULT 0,
  words_learned INTEGER DEFAULT 0,
  current_streak INTEGER DEFAULT 0,
  best_streak INTEGER DEFAULT 0,
  total_hints_used INTEGER DEFAULT 0,
  stats_by_game JSONB DEFAULT '{}',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### RLS Policies for Anonymous Access

```sql
-- Allow anonymous users to create sessions
CREATE POLICY "Anyone can create sessions"
  ON sm_game_sessions FOR INSERT
  WITH CHECK (true);

-- Allow session token owners to read their session
CREATE POLICY "Session token owners can read"
  ON sm_game_sessions FOR SELECT
  USING (session_token = current_setting('app.session_token', true));

-- Allow public word lists to be read by anyone
CREATE POLICY "Public word lists readable"
  ON sm_rupaksham_word_lists FOR SELECT
  USING (is_public = true);

-- Anonymous users can read/write their own stats
CREATE POLICY "Session token owners can manage stats"
  ON sm_user_stats FOR ALL
  USING (session_token = current_setting('app.session_token', true));
```

---

## Data Migration Strategy

### LocalStorage to Database Migration

```typescript
// Migration utility
async function migrateLocalStorageToDatabase() {
  const localState = localStorage.getItem('shabda-mitra:game-state');
  const localStats = localStorage.getItem('shabda-mitra:stats');

  if (localState || localStats) {
    // Create new anonymous session
    const sessionToken = generateSessionToken();

    // Migrate game state
    if (localState) {
      const state = JSON.parse(localState);
      await createGameSession(sessionToken, state);
    }

    // Migrate stats
    if (localStats) {
      const stats = JSON.parse(localStats);
      await createUserStats(sessionToken, stats);
    }

    // Clear localStorage after successful migration
    localStorage.removeItem('shabda-mitra:game-state');
    localStorage.removeItem('shabda-mitra:stats');

    // Store session token
    localStorage.setItem('shabda-mitra:session-token', sessionToken);
  }
}
```

---

## Implementation Tasks

### 1. Supabase Setup
- Create Supabase project
- Run database migrations
- Configure environment variables
- Set up Drizzle ORM
- Seed initial word lists

### 2. Anonymous Session Management
- Generate and store session tokens
- Session token validation
- Automatic session creation on first visit
- Session token storage in localStorage

### 3. Database Integration
- Replace localStorage calls with Supabase queries
- Implement Drizzle ORM models
- Create database utilities
- Add error handling and retries

### 4. Data Migration
- Build migration utility
- Add migration prompt on first database connection
- Validate migrated data
- Clear old localStorage data

### 5. Word Lists Migration
- Move JSON word lists to database
- Create seeding script
- Add word list management utilities

---

## Environment Configuration

```bash
# .env.local
VITE_SUPABASE_URL=https://xxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJxxx...
VITE_PHASE=2
VITE_ENABLE_AUTH=false
VITE_ENABLE_DB=true
```

---

## Testing Strategy

### Database Tests
- Session creation and retrieval
- Game state persistence
- Move logging
- Stats updates
- Word list queries

### Integration Tests
- Complete game flow with database
- Migration from localStorage
- Session token management
- RLS policy validation

### Performance Tests
- Database query response times
- Concurrent session handling
- Large word list loading

---

## Success Criteria

- [ ] Anonymous users can play without authentication
- [ ] Game state persists in database
- [ ] Stats are tracked server-side
- [ ] LocalStorage data successfully migrates
- [ ] Word lists loaded from database
- [ ] RLS policies prevent unauthorized access
- [ ] Database queries complete in < 200ms
- [ ] Graceful fallback if database unavailable
- [ ] Session tokens properly generated and validated

---

## Migration Path to Phase 3

When moving to Phase 3 (authentication):
1. Add user_id column to tables (nullable)
2. Associate existing anonymous sessions with authenticated users
3. Merge anonymous stats with user accounts
4. Implement account linking flow
