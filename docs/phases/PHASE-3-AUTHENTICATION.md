# Phase 3: User Authentication (Still Solo Rupaksham)

**Goal:** Add Google OAuth authentication via Supabase Auth, user profiles, and persistent cross-device progress.

**Timeline:** 1-2 weeks
**Priority:** P1 - High
**Dependencies:** Phase 2 complete

---

## Overview

Phase 3 introduces user authentication while maintaining the same solo Rupaksham gameplay. Users can now sign in with Google, create profiles, and sync their progress across devices.

## Scope

### In Scope
- Google OAuth integration via Supabase Auth
- User profile management
- Associate existing anonymous sessions with authenticated users
- Cross-device progress sync
- User avatars and display names
- Protected routes
- Auth state management
- Account linking (merge anonymous data)

### Out of Scope
- Multiplayer features
- Other games (Antyakshari, Riddle, Verse)
- Social features
- Friends lists

---

## Technical Architecture

```
┌─────────────────────────────────────────┐
│         User Browser                     │
│                                          │
│  ┌──────────────────────────────────┐   │
│  │       React Application          │   │
│  │                                  │   │
│  │  ┌──────────┐  ┌──────────────┐ │   │
│  │  │ Auth UI  │  │  Supabase    │ │   │
│  │  │ Profile  │  │  Auth Client │ │   │
│  │  └──────────┘  └──────┬───────┘ │   │
│  │                       │          │   │
│  │  ┌───────────────────┴────────┐ │   │
│  │  │   Protected Routes         │ │   │
│  │  │   - Game Dashboard         │ │   │
│  │  │   - Profile Settings       │ │   │
│  │  │   - Stats History          │ │   │
│  │  └────────────────────────────┘ │   │
└──────────────────┼────────────────────────┘
                   │
        ┌──────────┴──────────┐
        │                     │
        │ OAuth 2.0           │ Supabase API
        │                     │
┌───────▼─────────┐   ┌───────▼──────────────┐
│  Google OAuth   │   │  Supabase Cloud      │
│  Service        │   │                      │
└─────────────────┘   │  - Auth Service      │
                      │  - PostgreSQL + RLS  │
                      │  - User Profiles     │
                      └──────────────────────┘
```

---

## Database Changes

### New Tables

```sql
-- User profiles (extends auth.users)
CREATE TABLE sm_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Updated Tables

```sql
-- Add user_id to existing tables
ALTER TABLE sm_game_sessions
  ADD COLUMN created_by UUID REFERENCES auth.users(id);

ALTER TABLE sm_user_stats
  ADD COLUMN user_id UUID REFERENCES auth.users(id),
  ALTER COLUMN session_token DROP NOT NULL; -- Allow null for authenticated users
```

### Updated RLS Policies

```sql
-- Sessions owned by user
CREATE POLICY "Users can manage own sessions"
  ON sm_game_sessions FOR ALL
  USING (created_by = auth.uid() OR session_token = current_setting('app.session_token', true));

-- Stats owned by user
CREATE POLICY "Users can manage own stats"
  ON sm_user_stats FOR ALL
  USING (user_id = auth.uid() OR session_token = current_setting('app.session_token', true));

-- Profile policies
CREATE POLICY "Public profiles are viewable"
  ON sm_profiles FOR SELECT
  USING (true);

CREATE POLICY "Users can update own profile"
  ON sm_profiles FOR UPDATE
  USING (auth.uid() = id);
```

---

## Authentication Flow

### Sign In Flow

```typescript
// Google OAuth sign in
async function signInWithGoogle() {
  const { data, error } = await supabase.auth.signInWithOAuth({
    provider: 'google',
    options: {
      redirectTo: `${window.location.origin}/auth/callback`,
      queryParams: {
        access_type: 'offline',
        prompt: 'consent',
      },
    },
  });

  if (error) throw error;
  return data;
}

// Handle OAuth callback
async function handleAuthCallback() {
  const { data: { session }, error } = await supabase.auth.getSession();

  if (error) throw error;

  if (session) {
    // Create profile if doesn't exist
    await createProfileIfNeeded(session.user);

    // Link anonymous session data
    await linkAnonymousSession(session.user.id);

    // Redirect to dashboard
    router.push('/dashboard');
  }
}
```

### Account Linking Flow

```typescript
// Link anonymous session data to authenticated user
async function linkAnonymousSession(userId: string) {
  const sessionToken = localStorage.getItem('shabda-mitra:session-token');

  if (sessionToken) {
    // Find anonymous sessions
    const { data: sessions } = await supabase
      .from('sm_game_sessions')
      .select('*')
      .eq('session_token', sessionToken);

    // Associate with user
    for (const session of sessions) {
      await supabase
        .from('sm_game_sessions')
        .update({ created_by: userId, session_token: null })
        .eq('id', session.id);
    }

    // Merge anonymous stats
    const { data: anonStats } = await supabase
      .from('sm_user_stats')
      .select('*')
      .eq('session_token', sessionToken)
      .single();

    if (anonStats) {
      await mergeStats(userId, anonStats);
      await supabase
        .from('sm_user_stats')
        .delete()
        .eq('session_token', sessionToken);
    }

    // Clear session token
    localStorage.removeItem('shabda-mitra:session-token');
  }
}
```

---

## UI Components

### Auth Components

```typescript
// Login page
<LoginPage>
  <GoogleLoginButton />
  <ContinueAsGuestButton />
</LoginPage>

// Profile page
<ProfilePage>
  <Avatar />
  <UsernameInput />
  <DisplayNameInput />
  <LogoutButton />
</ProfilePage>

// Header
<Header>
  {user ? (
    <>
      <Avatar user={user} />
      <ProfileDropdown />
    </>
  ) : (
    <SignInButton />
  )}
</Header>
```

### Protected Routes

```typescript
// Route protection
<Route path="/dashboard" element={
  <ProtectedRoute>
    <Dashboard />
  </ProtectedRoute>
} />

// ProtectedRoute component
function ProtectedRoute({ children }) {
  const { user, loading } = useAuth();

  if (loading) return <Spinner />;
  if (!user) return <Navigate to="/login" />;

  return children;
}
```

---

## State Management

```typescript
// Auth context
interface AuthContext {
  user: User | null;
  profile: Profile | null;
  loading: boolean;
  signIn: () => Promise<void>;
  signOut: () => Promise<void>;
  updateProfile: (data: Partial<Profile>) => Promise<void>;
}

// Usage
const { user, signIn, signOut } = useAuth();
```

---

## Implementation Tasks

### 1. Supabase Auth Setup
- Enable Google OAuth in Supabase dashboard
- Configure OAuth redirect URLs
- Set up auth callback route
- Test auth flow

### 2. Profile Management
- Create profile table migration
- Build profile creation flow
- Implement profile update
- Add avatar upload (future)

### 3. Account Linking
- Implement session linking logic
- Build stats merging function
- Create onboarding flow for new users
- Add migration prompt for anonymous users

### 4. UI Development
- Login page with Google button
- Profile settings page
- Auth state indicators
- Protected route wrapper
- Sign out flow

### 5. RLS Updates
- Update all RLS policies for authenticated users
- Test policy enforcement
- Ensure backward compatibility with anonymous users

---

## Environment Configuration

```bash
# .env.local
VITE_SUPABASE_URL=https://xxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJxxx...
VITE_GOOGLE_CLIENT_ID=xxx.apps.googleusercontent.com
VITE_PHASE=3
VITE_ENABLE_AUTH=true
VITE_ENABLE_DB=true
```

---

## Testing Strategy

### Auth Tests
- Google OAuth flow
- Session persistence
- Profile creation
- Profile updates
- Sign out flow

### Integration Tests
- Anonymous to authenticated migration
- Stats merging
- Cross-device sync
- Protected route access

### Security Tests
- RLS policy validation
- Unauthorized access attempts
- Session token security

---

## Success Criteria

- [ ] Users can sign in with Google OAuth
- [ ] Profiles are created automatically on first sign in
- [ ] Anonymous sessions are linked to authenticated users
- [ ] Stats are merged correctly
- [ ] Progress syncs across devices
- [ ] Protected routes enforce authentication
- [ ] Users can update their profiles
- [ ] Sign out works correctly
- [ ] RLS policies prevent unauthorized access
- [ ] Auth state persists across page refreshes

---

## Migration Path to Phase 4

When moving to Phase 4 (multiplayer + other games):
1. Extend RLS policies for multiplayer sessions
2. Add session_players table
3. Implement invite system
4. Add other game tables
5. Build game selection UI
