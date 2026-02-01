# Shabda Mitra - JIRA User Stories

**Project:** Shabda Mitra - Sanskrit Learning Games Platform
**Epic Structure:** 4 Phases (Phase 1-4)
**Story Point Scale:** Fibonacci (1, 2, 3, 5, 8, 13)

---

## EPIC 1: Phase 1 - Rupaksham Solo Game

**Epic Description:** Build a functional single-player Rupaksham game running entirely in the browser with local storage and WebLLM hints.

**Epic Story Points:** 55
**Target Sprint:** Sprint 1-4

---

### SM-001: Project Setup and Build Configuration

**Story:** As a developer, I need to set up the React + Vite project with all necessary dependencies so that I can start building the application.

**Acceptance Criteria:**
- React 18+ with Vite build tool is initialized
- Tailwind CSS is configured and working
- TypeScript is configured with strict mode
- ESLint and Prettier are set up
- Git repository is initialized with proper .gitignore
- Package.json has all required dependencies
- Build command produces optimized production bundle
- Dev server runs without errors

**Story Points:** 3

**Technical Notes:**
- Use Vite 5+
- Configure path aliases for clean imports
- Set up vitest for testing
- Configure Tailwind with custom theme file

---

### SM-002: Design System Implementation

**Story:** As a UI developer, I need to implement the Manuscript Modernism design system so that all components follow consistent styling.

**Acceptance Criteria:**
- CSS custom properties defined in theme.css
- All color tokens implemented
- Typography system configured (Playfair Display, DM Sans, Devanagari fonts)
- Spacing scale defined
- Border radius and shadow utilities created
- Dark mode support added (CSS variables)
- Responsive breakpoints configured
- Theme is imported and working globally

**Story Points:** 5

**Dependencies:** SM-001

**Files:**
- src/styles/theme.css
- src/styles/animations.css
- src/styles/components.css

---

### SM-003: Core Animation Library

**Story:** As a UI developer, I need to implement all game animations so that the user experience is smooth and engaging.

**Acceptance Criteria:**
- Tile flip animation implemented
- Tile pop animation for letter entry
- Shake animation for invalid input
- Pulse animation for hint button
- Fade in/out transitions
- Slide animations for modals
- Color reveal animations (correct/present/absent)
- Reduced motion support for accessibility
- All animations use CSS keyframes (no JS animation)

**Story Points:** 3

**Dependencies:** SM-002

---

### SM-004: Letter Tile Component

**Story:** As a player, I want to see letter tiles that show my guesses with color-coded feedback so that I can understand which letters are correct.

**Acceptance Criteria:**
- Tile renders as 60x60px square with proper styling
- Tile shows empty, filled, correct, present, absent states
- Tile has flip animation on reveal
- Tile has pop animation when letter is entered
- Tile is accessible (proper ARIA labels)
- Tile supports keyboard navigation
- Tile color matches design system
- Component is fully typed with TypeScript

**Story Points:** 2

**Dependencies:** SM-002, SM-003

**Component:** `src/components/Rupaksham/LetterTile.tsx`

---

### SM-005: Tile Grid Component

**Story:** As a player, I want to see a 6x5 grid of letter tiles so that I can track my guesses.

**Acceptance Criteria:**
- Grid renders 6 rows and 5 columns
- Grid uses CSS Grid for layout
- Grid has proper spacing between tiles
- Grid supports staggered reveal animations
- Grid is responsive on mobile devices
- Grid handles different word lengths (4-5 letters)
- Current row is highlighted
- Completed rows are locked

**Story Points:** 3

**Dependencies:** SM-004

**Component:** `src/components/Rupaksham/TileGrid.tsx`

---

### SM-006: On-Screen Keyboard Component

**Story:** As a player, I want an on-screen QWERTY keyboard so that I can enter guesses on mobile devices.

**Acceptance Criteria:**
- Keyboard displays standard QWERTY layout
- Keys update colors based on letter status (correct/present/absent)
- Keys respond to click/touch events
- Enter and Backspace keys are larger
- Keyboard is responsive and scales on mobile
- Keyboard has haptic feedback on mobile (if supported)
- Keyboard is accessible (keyboard nav works)
- Physical keyboard also triggers key visual feedback

**Story Points:** 5

**Dependencies:** SM-002

**Components:**
- `src/components/Rupaksham/Keyboard.tsx`
- `src/components/Rupaksham/Key.tsx`

---

### SM-007: Game Logic - Word Validation

**Story:** As a developer, I need core game logic to validate guesses and calculate letter statuses so that the game rules are correctly enforced.

**Acceptance Criteria:**
- Function validates if guess is correct word
- Function calculates letter status (correct/present/absent)
- Function handles duplicate letters correctly
- Function normalizes transliteration (removes diacritics)
- Function validates word length
- Lenient spelling matcher allows 1 character typo
- All logic has unit tests with >90% coverage

**Story Points:** 5

**Dependencies:** None

**File:** `src/lib/gameLogic.ts`

**Tests:** `src/lib/gameLogic.test.ts`

---

### SM-008: LocalStorage Game State Management

**Story:** As a player, I want my game progress to be saved so that I can continue playing after closing the browser.

**Acceptance Criteria:**
- Game state persists to localStorage on every move
- Game state loads from localStorage on app start
- State includes: current level, word index, guesses, target word
- LocalStorage wrapper handles errors gracefully
- State is properly typed with TypeScript
- Migration support for schema changes
- Clear storage option in settings

**Story Points:** 3

**Dependencies:** None

**File:** `src/lib/storage.ts`

---

### SM-009: Game State Hook

**Story:** As a developer, I need a React hook to manage game state so that components can easily access and update game data.

**Acceptance Criteria:**
- useGameState hook manages all game state
- Hook exposes methods: makeGuess, skipWord, newGame, resetGame
- Hook syncs with localStorage automatically
- Hook calculates derived state (isWon, isLost, currentRow)
- Hook validates moves before updating state
- Hook triggers appropriate callbacks
- Hook is properly typed

**Story Points:** 5

**Dependencies:** SM-007, SM-008

**File:** `src/hooks/useGameState.ts`

---

### SM-010: Keyboard Input Hook

**Story:** As a developer, I need a hook to handle keyboard input so that players can type guesses using their physical keyboard.

**Acceptance Criteria:**
- Hook listens to keyboard events
- Hook handles letter keys (A-Z)
- Hook handles Enter (submit guess)
- Hook handles Backspace (delete letter)
- Hook ignores other keys
- Hook is disabled when game is complete
- Hook cleans up listeners on unmount
- Hook works with on-screen keyboard

**Story Points:** 3

**Dependencies:** None

**File:** `src/hooks/useKeyboard.ts`

---

### SM-011: WebLLM Integration and Hint Generation

**Story:** As a player, I want AI-powered hints for difficult words so that I can learn Sanskrit vocabulary.

**Acceptance Criteria:**
- WebLLM (Llama-3.2-1B) initializes on app load
- Model download shows progress bar
- Model is cached in IndexedDB
- Hint generation takes < 5 seconds
- Hint is displayed in modal/panel
- Fallback to predefined hints if WebLLM fails
- Browser compatibility check (WebGPU required)
- Loading spinner shown during inference

**Story Points:** 8

**Dependencies:** SM-002

**File:** `src/lib/webllm.ts`

**Prompts:**
```
Provide a concise 1-sentence hint for the Sanskrit word "[word]" (romanized).
Focus on its meaning or common usage. Keep it under 20 words.
```

---

### SM-012: WebLLM Hook

**Story:** As a developer, I need a hook to manage WebLLM state and hint generation so that components can easily request hints.

**Acceptance Criteria:**
- useWebLLM hook manages model initialization
- Hook exposes: generateHint, isLoading, progress, error
- Hook handles initialization errors gracefully
- Hook caches hints to avoid re-generation
- Hook tracks hint usage
- Hook provides fallback hints

**Story Points:** 3

**Dependencies:** SM-011

**File:** `src/hooks/useWebLLM.ts`

---

### SM-013: Hint Panel Component

**Story:** As a player, I want to see hints in a clear panel so that I can get help when stuck.

**Acceptance Criteria:**
- Hint button is prominently displayed
- Button pulses when no hints have been used
- Click shows loading spinner
- Hint displays in styled panel
- Panel shows word meaning/context
- Panel tracks how many hints used
- Panel is responsive
- Panel is accessible

**Story Points:** 3

**Dependencies:** SM-012

**Component:** `src/components/Rupaksham/HintPanel.tsx`

---

### SM-014: Word Lists Data Structure

**Story:** As a developer, I need properly structured word lists so that the game has quality content.

**Acceptance Criteria:**
- Three JSON files created (beginner, intermediate, advanced)
- Each file has 30-50 words
- Each word has: word, devanagari, meaning, hint
- Words are 4-5 letters in transliteration
- Words are appropriate for difficulty level
- JSON schema is validated
- Words are curated for learning value

**Story Points:** 5

**Dependencies:** None

**Files:**
- `src/data/wordlists/beginner.json`
- `src/data/wordlists/intermediate.json`
- `src/data/wordlists/advanced.json`

---

### SM-015: Stats Tracking and Display

**Story:** As a player, I want to see my game statistics so that I can track my progress.

**Acceptance Criteria:**
- Stats stored in localStorage
- Stats include: games played, won, words learned, streak, hints used
- Stats update after each game
- Stats display in modal/page
- Stats are visualized (charts optional)
- Stats can be reset
- Stats are properly typed

**Story Points:** 3

**Dependencies:** SM-008

**Files:**
- `src/hooks/useStats.ts`
- `src/components/Rupaksham/StatsDisplay.tsx`

---

### SM-016: Win/Loss Modal Components

**Story:** As a player, I want to see a modal when I win or lose so that I get feedback on my performance.

**Acceptance Criteria:**
- Win modal shows congratulations message
- Loss modal shows correct answer
- Both modals show stats summary
- Modals have "Next Word" and "Quit" buttons
- Modals have celebration animation (win)
- Modals have fade-in animation
- Modals are accessible (focus trap)
- Modals are responsive

**Story Points:** 5

**Dependencies:** SM-002, SM-015

**Components:**
- `src/components/Rupaksham/WinModal.tsx`
- `src/components/Rupaksham/LoseModal.tsx`

---

### SM-017: Difficulty Selector Component

**Story:** As a player, I want to choose a difficulty level so that I can play at my skill level.

**Acceptance Criteria:**
- Three difficulty buttons (Beginner, Intermediate, Advanced)
- Selected difficulty is highlighted
- Difficulty determines word list
- Difficulty selection is stored
- Selector has proper styling
- Selector is responsive
- Selector is accessible

**Story Points:** 2

**Dependencies:** SM-002

**Component:** `src/components/Rupaksham/DifficultySelector.tsx`

---

### SM-018: Game Board Component Integration

**Story:** As a developer, I need to integrate all game components into a main GameBoard component so that the game is fully functional.

**Acceptance Criteria:**
- GameBoard renders TileGrid, Keyboard, HintPanel, StatsDisplay
- GameBoard manages game state via useGameState hook
- GameBoard handles all user interactions
- GameBoard shows modals at appropriate times
- GameBoard handles errors gracefully
- Component is properly typed
- Component is responsive

**Story Points:** 5

**Dependencies:** SM-005, SM-006, SM-009, SM-010, SM-013, SM-015

**Component:** `src/components/Rupaksham/GameBoard.tsx`

---

### SM-019: Shared UI Components

**Story:** As a developer, I need reusable UI components so that I can build consistent interfaces.

**Acceptance Criteria:**
- Button component with variants (primary, secondary, ghost)
- Modal component with backdrop and animations
- Toast notification component
- Spinner/loader component
- All components follow design system
- All components are accessible
- All components are typed
- Components are documented

**Story Points:** 5

**Dependencies:** SM-002

**Components:**
- `src/components/shared/Button.tsx`
- `src/components/shared/Modal.tsx`
- `src/components/shared/Toast.tsx`
- `src/components/shared/Spinner.tsx`

---

### SM-020: Landing Page and App Layout

**Story:** As a player, I want a landing page with clear instructions so that I know how to play the game.

**Acceptance Criteria:**
- Landing page has game title and tagline
- Landing page has "Start Game" button
- Landing page has "How to Play" section
- Layout has header with logo and stats link
- Layout is responsive
- Routing is set up (React Router)

**Story Points:** 3

**Dependencies:** SM-019

**Pages:**
- `src/pages/Landing.tsx`
- `src/App.tsx`

---

### SM-021: Unit Test Suite

**Story:** As a developer, I need comprehensive unit tests so that I can ensure code quality.

**Acceptance Criteria:**
- All utility functions have tests
- Game logic has >90% coverage
- Storage utilities have tests
- Validation functions have tests
- Tests use Vitest
- Tests are fast (< 5 seconds total)
- CI runs tests on every commit

**Story Points:** 8

**Dependencies:** SM-007, SM-008

---

### SM-022: Integration Tests

**Story:** As a QA engineer, I need integration tests so that I can verify complete game flows.

**Acceptance Criteria:**
- Test: Complete game from start to win
- Test: Complete game from start to loss
- Test: Hint generation and display
- Test: Stats tracking
- Test: LocalStorage persistence
- Tests use Vitest + Testing Library

**Story Points:** 5

**Dependencies:** SM-018, SM-020

---

### SM-023: Cloudflare Pages Deployment Setup

**Story:** As a DevOps engineer, I need to configure Cloudflare Pages deployment so that the app is accessible online.

**Acceptance Criteria:**
- Cloudflare Pages project created
- Build settings configured (Vite)
- Custom domain configured (optional)
- HTTPS enabled
- Deploy preview for PRs enabled
- Production deployment on main branch
- Environment variables configured

**Story Points:** 3

**Dependencies:** SM-001

---

### SM-024: GitHub Workflow for CD

**Story:** As a DevOps engineer, I need a GitHub Actions workflow so that deployments are automated.

**Acceptance Criteria:**
- Workflow runs on push to main
- Workflow runs tests before deploy
- Workflow builds production bundle
- Workflow deploys to Cloudflare Pages
- Workflow creates GitHub releases
- Workflow handles failures gracefully
- Workflow uses secrets for API tokens

**Story Points:** 3

**Dependencies:** SM-023

**File:** `.github/workflows/deploy.yml`

---

### SM-025: Responsive Design and Mobile Testing

**Story:** As a mobile user, I want the game to work perfectly on my phone so that I can play anywhere.

**Acceptance Criteria:**
- All components are responsive (320px+)
- Touch targets are min 44x44px
- Keyboard scales properly on mobile
- Modals don't overflow viewport
- Tiles are visible on small screens
- Tested on iOS Safari and Chrome Android
- No horizontal scrolling
- Performance is acceptable on mid-range devices

**Story Points:** 5

**Dependencies:** SM-018, SM-020

---

---

## EPIC 2: Phase 2 - Database Integration

**Epic Description:** Add Supabase database backend while keeping the game playable without authentication using anonymous sessions.

**Epic Story Points:** 34
**Target Sprint:** Sprint 5-6

---

### SM-026: Supabase Project Setup

**Story:** As a developer, I need to set up Supabase project and configure database so that I can store game data server-side.

**Acceptance Criteria:**
- Supabase project created
- PostgreSQL database provisioned
- Database URL and anon key obtained
- Environment variables configured
- Supabase client initialized in app
- Connection tested successfully

**Story Points:** 2

**Dependencies:** None

---

### SM-027: Database Schema Migration

**Story:** As a database admin, I need to create database tables with sm_ prefixes so that game data can be stored.

**Acceptance Criteria:**
- All tables from schema.sql created
- Tables use sm_ prefix
- Foreign keys and constraints configured
- Indexes created for performance
- Triggers for updated_at timestamps
- Migration is idempotent
- Migration can be rolled back

**Story Points:** 5

**Dependencies:** SM-026

**File:** `database/schema.sql`

---

### SM-028: Row Level Security Policies

**Story:** As a security engineer, I need RLS policies so that anonymous users can only access their own data.

**Acceptance Criteria:**
- RLS enabled on all tables
- Anonymous users can create sessions
- Session token validation in policies
- Anonymous users can read/write own data
- Public word lists are readable
- Policies tested with anonymous users
- No data leakage between sessions

**Story Points:** 5

**Dependencies:** SM-027

---

### SM-029: Drizzle ORM Setup

**Story:** As a developer, I need Drizzle ORM configured so that I can interact with the database using type-safe queries.

**Acceptance Criteria:**
- Drizzle ORM installed and configured
- Schema definitions match database
- TypeScript types generated
- Query builder works with Supabase
- Migration tooling configured
- ORM tested with simple queries

**Story Points:** 3

**Dependencies:** SM-027

**File:** `src/db/schema.ts`

---

### SM-030: Anonymous Session Management

**Story:** As a player, I want my progress saved without signing up so that I can play immediately.

**Acceptance Criteria:**
- Session token generated on first visit
- Session token stored in localStorage
- Session token used for database queries
- Session creation in database
- Session validation works
- Sessions can be refreshed
- Sessions have 30-day expiry

**Story Points:** 5

**Dependencies:** SM-028, SM-029

**File:** `src/lib/session.ts`

---

### SM-031: Replace LocalStorage with Database

**Story:** As a developer, I need to replace all localStorage calls with Supabase queries so that data is stored server-side.

**Acceptance Criteria:**
- Game state stored in sm_game_states
- Stats stored in sm_user_stats
- Moves logged in sm_game_moves
- All localStorage references removed
- Backward compatibility maintained during migration
- Error handling for database failures
- Offline fallback to localStorage

**Story Points:** 8

**Dependencies:** SM-030

**Files:** Multiple (refactor existing hooks)

---

### SM-032: Word Lists Database Migration

**Story:** As a content manager, I need word lists in the database so that they can be managed centrally.

**Acceptance Criteria:**
- Word lists migrated from JSON to database
- Seeding script created
- sm_rupaksham_word_lists table populated
- Word lists are queryable
- Difficulty filtering works
- Performance is acceptable (< 100ms query)

**Story Points:** 3

**Dependencies:** SM-029

**File:** `database/seed_wordlists.sql`

---

### SM-033: Data Migration Tool

**Story:** As a player, I want my existing progress migrated so that I don't lose my stats.

**Acceptance Criteria:**
- Migration utility detects localStorage data
- Migration prompts user for consent
- Migration creates database records
- Migration validates data integrity
- Migration clears localStorage after success
- Migration shows progress
- Migration handles errors gracefully

**Story Points:** 5

**Dependencies:** SM-031

**File:** `src/lib/migration.ts`

---

### SM-034: Database Error Handling

**Story:** As a player, I want the game to work even if the database is down so that I can always play.

**Acceptance Criteria:**
- Database errors are caught and logged
- UI shows error messages gracefully
- Offline mode falls back to localStorage
- Retry mechanism for failed queries
- Connection status indicator
- Error boundary for database errors

**Story Points:** 3

**Dependencies:** SM-031

---

---

## EPIC 3: Phase 3 - User Authentication

**Epic Description:** Add Google OAuth authentication via Supabase Auth, user profiles, and persistent cross-device progress.

**Epic Story Points:** 34
**Target Sprint:** Sprint 7-8

---

### SM-035: Supabase Auth Configuration

**Story:** As a developer, I need Supabase Auth configured with Google OAuth so that users can sign in.

**Acceptance Criteria:**
- Google OAuth enabled in Supabase dashboard
- OAuth redirect URLs configured
- Google Client ID/Secret configured
- Auth callback route set up
- Auth state persists across refreshes
- Logout functionality works

**Story Points:** 3

**Dependencies:** SM-026

---

### SM-036: User Profile Schema and RLS

**Story:** As a database admin, I need a profiles table so that user data can be stored.

**Acceptance Criteria:**
- sm_profiles table created
- Table references auth.users
- Username, display_name, avatar_url fields
- RLS policies for profiles
- Profile creation trigger on signup
- Profile updates restricted to owner

**Story Points:** 3

**Dependencies:** SM-027

---

### SM-037: Auth Context and Hooks

**Story:** As a developer, I need auth state management so that components can access user information.

**Acceptance Criteria:**
- AuthContext created with React Context
- useAuth hook exposes user, loading, signIn, signOut
- Auth state syncs with Supabase
- Session persistence works
- Hook properly typed
- Hook tested

**Story Points:** 5

**Dependencies:** SM-035

**Files:**
- `src/contexts/AuthContext.tsx`
- `src/hooks/useAuth.ts`

---

### SM-038: Login Page with Google OAuth

**Story:** As a player, I want to sign in with Google so that my progress is saved to my account.

**Acceptance Criteria:**
- Login page with Google button
- "Continue as Guest" option maintained
- Google OAuth flow works
- Successful login redirects to dashboard
- Error messages display clearly
- Loading states shown
- Responsive design

**Story Points:** 5

**Dependencies:** SM-037

**Page:** `src/pages/Login.tsx`

---

### SM-039: Profile Page

**Story:** As a player, I want to manage my profile so that I can customize my account.

**Acceptance Criteria:**
- Profile page shows user info
- Avatar display (from Google)
- Username input (unique validation)
- Display name input
- Save changes button
- Logout button
- Success/error messages
- Responsive design

**Story Points:** 5

**Dependencies:** SM-037

**Page:** `src/pages/Profile.tsx`

---

### SM-040: Protected Routes

**Story:** As a developer, I need route protection so that authenticated pages require login.

**Acceptance Criteria:**
- ProtectedRoute wrapper component
- Redirects to login if not authenticated
- Preserves intended destination
- Shows loading spinner during auth check
- Works with React Router
- Properly typed

**Story Points:** 3

**Dependencies:** SM-037

**Component:** `src/components/ProtectedRoute.tsx`

---

### SM-041: Account Linking Flow

**Story:** As a player, I want my anonymous progress linked to my account so that I don't lose my stats.

**Acceptance Criteria:**
- Detect anonymous session on login
- Prompt user to link data
- Associate anonymous sessions with user_id
- Merge anonymous stats with user stats
- Clear session token after linking
- Show success confirmation
- Handle edge cases (no anonymous data)

**Story Points:** 8

**Dependencies:** SM-038, SM-039

**File:** `src/lib/accountLinking.ts`

---

### SM-042: Update RLS Policies for Authenticated Users

**Story:** As a security engineer, I need updated RLS policies so that authenticated users have proper access.

**Acceptance Criteria:**
- All tables support both auth.uid() and session_token
- Users can only access their own data
- Public data remains accessible
- Policies tested with authenticated users
- No regression for anonymous users
- Policies documented

**Story Points:** 3

**Dependencies:** SM-036

---

### SM-043: Header with User Avatar

**Story:** As a player, I want to see my avatar in the header so that I know I'm logged in.

**Acceptance Criteria:**
- Header shows avatar when logged in
- Header shows "Sign In" button when logged out
- Avatar click opens dropdown menu
- Dropdown has Profile and Logout options
- Dropdown closes on outside click
- Responsive on mobile

**Story Points:** 3

**Dependencies:** SM-037

**Component:** `src/components/Header.tsx`

---

### SM-044: Cross-Device Sync Testing

**Story:** As a QA engineer, I need to verify cross-device sync so that user data is consistent.

**Acceptance Criteria:**
- Test login on multiple devices
- Verify stats sync across devices
- Test concurrent gameplay on two devices
- Verify conflict resolution
- Test offline → online sync
- Document sync behavior

**Story Points:** 5

**Dependencies:** SM-041

---

---

## EPIC 4: Phase 4 - Multiplayer + All Games

**Epic Description:** Add multiplayer support and implement all remaining games (Antyakshari, Riddle, Verse Completer).

**Epic Story Points:** 89
**Target Sprint:** Sprint 9-14

---

### SM-045: Multiplayer Database Schema

**Story:** As a database admin, I need multiplayer tables so that sessions can support multiple players.

**Acceptance Criteria:**
- sm_session_players table created
- Turn order field added
- Player status tracking
- RLS policies for multiplayer
- Indexes for performance
- Migration from single-player schema

**Story Points:** 3

**Dependencies:** SM-027

---

### SM-046: Supabase Realtime Setup

**Story:** As a developer, I need Supabase Realtime configured so that multiplayer updates work in real-time.

**Acceptance Criteria:**
- Realtime enabled on Supabase project
- Subscription to game_states table
- Broadcast channel for player moves
- Presence tracking configured
- Connection management
- Error handling and reconnection

**Story Points:** 5

**Dependencies:** SM-045

---

### SM-047: Session Creation Flow

**Story:** As a player, I want to create a game session so that I can invite friends to play.

**Acceptance Criteria:**
- "Create Session" button on dashboard
- Game type selector (Rupaksham, Antyakshari, Riddle, Verse)
- Settings configuration (difficulty, max players)
- Session created in database
- Creator added as first player
- Shareable invite link generated
- Success message shown

**Story Points:** 5

**Dependencies:** SM-046

**Components:**
- `src/pages/CreateSession.tsx`
- `src/components/GameSelector.tsx`

---

### SM-048: Session Join Flow

**Story:** As a player, I want to join a session via invite link so that I can play with friends.

**Acceptance Criteria:**
- Join link opens join page
- Session details displayed (game type, players)
- "Join Session" button
- Player added to session
- Redirect to game lobby
- Handle full sessions
- Handle invalid links

**Story Points:** 5

**Dependencies:** SM-047

**Page:** `src/pages/JoinSession.tsx`

---

### SM-049: Game Lobby Component

**Story:** As a player, I want to see who's in the lobby so that I know when everyone is ready.

**Acceptance Criteria:**
- Lobby shows all joined players
- Lobby shows player avatars and names
- Creator can start game
- Players can leave lobby
- Realtime updates when players join/leave
- Copy invite link button
- Loading states

**Story Points:** 5

**Dependencies:** SM-048

**Component:** `src/components/Lobby.tsx`

---

### SM-050: Turn Management System

**Story:** As a developer, I need turn management logic so that multiplayer games work correctly.

**Acceptance Criteria:**
- Turn order determined by join order
- Current turn tracked in game_states
- Turn advances after valid move
- Turn timer implemented (60 seconds)
- Auto-skip on timeout
- Turn notifications sent
- Turn indicator in UI

**Story Points:** 5

**Dependencies:** SM-046

**File:** `src/lib/turnManagement.ts`

---

### SM-051: Realtime Game State Hook

**Story:** As a developer, I need a hook for realtime game updates so that multiplayer games stay in sync.

**Acceptance Criteria:**
- useRealtimeGame hook subscribes to session
- Hook updates local state on remote changes
- Hook broadcasts local moves
- Hook manages presence
- Hook handles reconnection
- Hook properly typed
- Hook cleans up on unmount

**Story Points:** 5

**Dependencies:** SM-046

**File:** `src/hooks/useRealtimeGame.ts`

---

### SM-052: Antyakshari Database Schema

**Story:** As a content manager, I need an Antyakshari word database so that word validation works.

**Acceptance Criteria:**
- sm_antyakshari_words table created
- Fields: word, devanagari, meaning, first_sound, last_sound, category
- Indexes on sound fields for fast lookup
- Seeded with 200+ words
- Categories: animals, nature, gods, objects, actions
- RLS allows public read access

**Story Points:** 5

**Dependencies:** SM-027

**File:** `database/seed_antyakshari.sql`

---

### SM-053: Antyakshari Game Logic

**Story:** As a developer, I need Antyakshari validation logic so that word chains are validated correctly.

**Acceptance Criteria:**
- Sound matching function (last → first syllable)
- Word dictionary lookup
- Used words tracking
- Category filtering
- Lenient spelling validation
- Timer logic (30 seconds)
- All functions tested

**Story Points:** 8

**Dependencies:** SM-052

**File:** `src/lib/antyakshari.ts`

---

### SM-054: Antyakshari UI Components

**Story:** As a player, I want to play Antyakshari with a word chain display so that I can see the game history.

**Acceptance Criteria:**
- Word chain scrolling list
- Input field with auto-suggest
- Timer countdown display
- Turn indicator
- Category selector
- Used words list
- Submit button
- Responsive design

**Story Points:** 8

**Dependencies:** SM-053

**Components:**
- `src/components/Antyakshari/GameBoard.tsx`
- `src/components/Antyakshari/WordChain.tsx`
- `src/components/Antyakshari/WordInput.tsx`

---

### SM-055: Riddle Database Schema and Seeding

**Story:** As a content manager, I need a riddle database so that riddles can be served to players.

**Acceptance Criteria:**
- sm_riddle_riddles table created
- Fields: riddle_text, image_url, answer, hints, difficulty
- Seeded with 50+ riddles
- Mix of text and image riddles
- Progressive hints (3 levels)
- RLS allows public read access

**Story Points:** 5

**Dependencies:** SM-027

**File:** `database/seed_riddles.sql`

---

### SM-056: Riddle Game Logic

**Story:** As a developer, I need riddle validation logic so that answers are checked correctly.

**Acceptance Criteria:**
- Answer validation with lenient matching
- Hint revelation system
- Score calculation (fewer hints = higher score)
- Riddle selection by difficulty
- All functions tested

**Story Points:** 3

**Dependencies:** SM-055

**File:** `src/lib/riddle.ts`

---

### SM-057: Riddle UI Components

**Story:** As a player, I want to solve riddles with a clean interface so that I can learn Sanskrit words.

**Acceptance Criteria:**
- Riddle display area (text or image)
- Answer input field
- Hint button (progressive hints)
- Submit button
- Word reveal card (devanagari, transliteration, meaning)
- Score display
- Responsive design

**Story Points:** 5

**Dependencies:** SM-056

**Components:**
- `src/components/Riddle/GameBoard.tsx`
- `src/components/Riddle/RiddleDisplay.tsx`
- `src/components/Riddle/AnswerInput.tsx`
- `src/components/Riddle/WordReveal.tsx`

---

### SM-058: Verse/Shloka Database Schema and Seeding

**Story:** As a content manager, I need a shloka database so that verse completion works.

**Acceptance Criteria:**
- sm_verse_shlokas table created
- Fields: name, lines (JSONB), meaning, difficulty, source
- Seeded with 30+ famous shlokas
- Lines include sanskrit, transliteration, devanagari
- Shlokas categorized by difficulty
- RLS allows public read access

**Story Points:** 5

**Dependencies:** SM-027

**File:** `database/seed_shlokas.sql`

---

### SM-059: Verse Game Logic

**Story:** As a developer, I need verse completion logic so that answers are validated correctly.

**Acceptance Criteria:**
- Shloka line validation
- Multiple choice option generator
- Type-in mode validation
- Random line selection
- Lenient matching
- All functions tested

**Story Points:** 5

**Dependencies:** SM-058

**File:** `src/lib/verse.ts`

---

### SM-060: Verse UI Components

**Story:** As a player, I want to complete shlokas with a beautiful interface so that I can learn Sanskrit verses.

**Acceptance Criteria:**
- Verse display (3 visible lines, 1 hidden)
- Multiple choice mode (3 options)
- Type-in mode (text input)
- Mode selector
- Full shloka reveal with meaning
- Styled verse boxes
- Responsive design

**Story Points:** 8

**Dependencies:** SM-059

**Components:**
- `src/components/Verse/GameBoard.tsx`
- `src/components/Verse/VerseDisplay.tsx`
- `src/components/Verse/AnswerMode.tsx`
- `src/components/Verse/ShlokaReveal.tsx`

---

### SM-061: Game Dashboard with All Games

**Story:** As a player, I want a dashboard showing all games so that I can choose what to play.

**Acceptance Criteria:**
- Dashboard shows 4 game cards (Rupaksham, Antyakshari, Riddle, Verse)
- Each card shows game name, icon, tagline
- Cards are clickable (navigate to game)
- "Create Session" and "Join Session" buttons
- Active sessions list
- Recent games history
- Responsive design

**Story Points:** 5

**Dependencies:** SM-047

**Page:** `src/pages/Dashboard.tsx`

---

### SM-062: Player Presence Indicators

**Story:** As a player, I want to see who's online so that I know if players are active.

**Acceptance Criteria:**
- Online/offline status shown
- Typing indicators (for Antyakshari)
- Last seen timestamps
- Presence updates in realtime
- Presence shown in lobby and game
- Graceful handling of disconnections

**Story Points:** 3

**Dependencies:** SM-046

---

### SM-063: In-Game Notifications

**Story:** As a player, I want notifications during gameplay so that I know when it's my turn.

**Acceptance Criteria:**
- Turn notifications ("Your turn!")
- Player joined/left notifications
- Game started notification
- Game ended notification
- Toast notifications with auto-dismiss
- Sound effects (optional, toggleable)

**Story Points:** 3

**Dependencies:** SM-051

---

### SM-064: Session History Page

**Story:** As a player, I want to see my game history so that I can review past games.

**Acceptance Criteria:**
- List of completed sessions
- Session details (game type, players, date, outcome)
- Filter by game type
- Sort by date
- Pagination for long lists
- Click to view detailed stats
- Responsive design

**Story Points:** 5

**Dependencies:** SM-046

**Page:** `src/pages/History.tsx`

---

### SM-065: Basic Leaderboards

**Story:** As a player, I want to see leaderboards so that I can compare my performance.

**Acceptance Criteria:**
- Global leaderboard (top 100 players)
- Leaderboards per game type
- Rank by: games won, streak, words learned
- Show player rank
- Weekly/monthly/all-time filters
- Leaderboard updates daily
- Responsive design

**Story Points:** 5

**Dependencies:** SM-046

**Page:** `src/pages/Leaderboards.tsx`

---

### SM-066: Multiplayer Integration Tests

**Story:** As a QA engineer, I need integration tests for multiplayer so that gameplay is reliable.

**Acceptance Criteria:**
- Test session creation and joining
- Test realtime updates
- Test turn management
- Test all four games in multiplayer mode
- Test disconnection/reconnection
- Test concurrent players
- Tests use Playwright for E2E

**Story Points:** 8

**Dependencies:** All game components

---

### SM-067: Performance Optimization

**Story:** As a developer, I need to optimize performance so that the app is fast and responsive.

**Acceptance Criteria:**
- Code splitting by route
- Lazy loading for games
- Image optimization
- Bundle size < 500KB (excluding WebLLM)
- Lighthouse score > 90
- Database query optimization
- Realtime connection pooling

**Story Points:** 5

**Dependencies:** All components

---

### SM-068: Final Documentation

**Story:** As a developer, I need comprehensive documentation so that the codebase is maintainable.

**Acceptance Criteria:**
- README with setup instructions
- API documentation
- Component documentation
- Database schema documentation
- Deployment guide
- Contributing guide
- Code comments for complex logic

**Story Points:** 5

**Dependencies:** All features complete

---

---

## Summary

**Total Stories:** 68
**Total Story Points:** 212

### By Epic:
- **Phase 1 (Rupaksham Solo):** 25 stories, 55 points
- **Phase 2 (Database):** 9 stories, 34 points
- **Phase 3 (Authentication):** 10 stories, 34 points
- **Phase 4 (Multiplayer + All Games):** 24 stories, 89 points

### Estimated Timeline:
- **Phase 1:** 3-4 weeks (Sprints 1-4)
- **Phase 2:** 1-2 weeks (Sprints 5-6)
- **Phase 3:** 1-2 weeks (Sprints 7-8)
- **Phase 4:** 3-4 weeks (Sprints 9-14)

**Total:** 8-12 weeks (14 sprints @ 2-week sprints)
