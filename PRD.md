# Product Requirements Document: Shabda Mitra
## Sanskrit Learning Games Platform

**Version:** 1.0
**Last Updated:** 2026-01-31
**Status:** Draft

---

## Executive Summary

Shabda Mitra (शब्द मित्र - "Word Friend") is a multiplayer web-based platform for learning Sanskrit through interactive games. The platform features four engaging games designed for beginners, combining traditional Sanskrit learning methods with modern game mechanics and AI assistance.

**Core Philosophy:** Simple implementation, maximum engagement, minimal complexity.

---

## Product Vision

### Goals
- Make Sanskrit accessible and fun for beginners
- Leverage multiplayer gameplay for social learning
- Use AI (LLM) to enhance learning without overwhelming users
- Create a demo-ready platform that can be expanded later

### Non-Goals (MVP)
- Advanced Sanskrit grammar instruction
- Comprehensive dictionary or reference materials
- Mobile native apps (web-responsive only)
- Offline mode
- Payment/monetization features

---

## Target Audience

**Primary Users:**
- Sanskrit beginners (no prior knowledge required)
- Language enthusiasts curious about Sanskrit
- Students looking for interactive learning tools
- Small groups wanting to learn together

**Use Cases:**
- Solo practice with AI hints
- Turn-based cooperative play with friends
- Casual learning sessions (5-15 minutes)
- Classroom/group learning activities

---

## Technical Architecture

### Technology Stack

**Frontend:**
- React 18+ (UI framework)
- Vite (build tool)
- Tailwind CSS (styling)
- React Router (navigation)

**Backend:**
- Supabase (PostgreSQL database, Auth, Realtime)
- Cloudflare Workers/Functions (serverless API)
- Drizzle ORM (database access)

**AI/ML:**
- WebLLM (client-side LLM for hints)
- Context7 MCP (library documentation)

**Authentication:**
- Supabase Auth with Google OAuth

**Deployment:**
- Cloudflare Pages (frontend)
- Cloudflare Workers (API endpoints)
- Supabase Cloud (database, auth, realtime)

### System Architecture

```
┌─────────────────────────────────────────────────────┐
│                   User Browser                       │
│  ┌─────────────┐  ┌──────────────┐  ┌────────────┐ │
│  │   React UI  │  │   WebLLM     │  │  Supabase  │ │
│  │   (Vite)    │  │  (Hints)     │  │   Client   │ │
│  └──────┬──────┘  └──────────────┘  └─────┬──────┘ │
└─────────┼──────────────────────────────────┼────────┘
          │                                   │
          │ HTTP/REST                         │ WebSocket
          │                                   │ (Realtime)
┌─────────▼───────────────────────────────────▼────────┐
│              Cloudflare Edge Network                 │
│  ┌─────────────────────────────────────────────────┐ │
│  │         Cloudflare Workers (API)                │ │
│  │  - Game logic validation                        │ │
│  │  - Score calculation                            │ │
│  │  - Custom endpoints                             │ │
│  └────────────────────┬────────────────────────────┘ │
└───────────────────────┼──────────────────────────────┘
                        │
                        │ Drizzle ORM
┌───────────────────────▼──────────────────────────────┐
│              Supabase Cloud                          │
│  ┌──────────────┐  ┌─────────────┐  ┌────────────┐  │
│  │  PostgreSQL  │  │  Auth       │  │  Realtime  │  │
│  │  (Database)  │  │  (Google)   │  │  (WS)      │  │
│  │  + RLS       │  │             │  │            │  │
│  └──────────────┘  └─────────────┘  └────────────┘  │
└──────────────────────────────────────────────────────┘
```

### Database Schema

**Core Tables:**

```sql
-- Users (managed by Supabase Auth)
-- auth.users table (built-in)

-- User Profiles
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  username TEXT UNIQUE NOT NULL,
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Game Sessions
CREATE TABLE game_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  game_type TEXT NOT NULL CHECK (game_type IN ('rupaksham', 'antyakshari', 'riddle', 'verse')),
  created_by UUID REFERENCES auth.users(id),
  status TEXT NOT NULL CHECK (status IN ('waiting', 'active', 'completed')),
  settings JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

-- Session Players
CREATE TABLE session_players (
  session_id UUID REFERENCES game_sessions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id),
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  turn_order INTEGER,
  PRIMARY KEY (session_id, user_id)
);

-- Game State (stores current game state)
CREATE TABLE game_states (
  session_id UUID PRIMARY KEY REFERENCES game_sessions(id) ON DELETE CASCADE,
  current_turn_user_id UUID REFERENCES auth.users(id),
  state JSONB NOT NULL, -- game-specific state
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Moves/Actions Log
CREATE TABLE game_moves (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES game_sessions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id),
  move_type TEXT NOT NULL,
  move_data JSONB NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Word Lists (for Rupaksham)
CREATE TABLE word_lists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  created_by UUID REFERENCES auth.users(id),
  is_public BOOLEAN DEFAULT FALSE,
  words JSONB NOT NULL, -- [{word, hint, level}]
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Shloka Database (for Verse Completer)
CREATE TABLE shlokas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sanskrit_text TEXT NOT NULL,
  transliteration TEXT NOT NULL,
  meaning TEXT,
  lines JSONB NOT NULL, -- array of lines
  difficulty INTEGER DEFAULT 1,
  source TEXT
);

-- User Progress/Stats
CREATE TABLE user_stats (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id),
  games_played INTEGER DEFAULT 0,
  words_learned INTEGER DEFAULT 0,
  current_streak INTEGER DEFAULT 0,
  best_streak INTEGER DEFAULT 0,
  stats_by_game JSONB DEFAULT '{}',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

**Row Level Security (RLS) Policies:**

All tables will have RLS enabled with policies:
- Users can read public data
- Users can read/write their own data
- Session participants can read/write session data
- Only session creator can delete sessions

---

## Game Specifications

### Game 1: Rupaksham (रूपाक्षम)
**Tagline:** "Wordle meets Sanskrit"

#### Game Mechanics
- **Type:** Word guessing, turn-based cooperative
- **Players:** 1-2 (cooperative)
- **Word Length:** 4-5 letters (English transliteration)
- **Attempts:** 6 guesses per word
- **Win Condition:** Guess the correct word
- **Progression:** Complete words to advance through levels

#### Gameplay Flow
1. Player 1 sees a blank 5-letter word grid
2. Player 1 makes a guess (using keyboard or on-screen input)
3. System provides color-coded feedback:
   - **Green:** Correct letter in correct position
   - **Yellow/Amber:** Correct letter in wrong position
   - **Gray:** Letter not in word
4. In multiplayer: Turn passes to Player 2 (if present)
5. Players alternate until word is guessed or 6 attempts exhausted
6. On success: Proceed to next word in level
7. On failure: Reveal answer, proceed to next word

#### Features
- **AI Hints:** Click "Get Hint" to receive LLM-generated Sanskrit word meaning/context
- **Custom Word Lists:** Upload JSON word lists with custom levels
- **Level Progression:** 10-15 words per level, increasing difficulty
- **Visual Feedback:** Tile flip animations, color transitions

#### UI Components
- 6x5 letter tile grid
- On-screen QWERTY keyboard (colored based on letter status)
- Hint display area
- Stats display (current level, word X of Y)
- Action buttons (Get Hint, Skip Word)

#### Data Storage
```javascript
// Game State for Rupaksham
{
  currentLevel: 1,
  currentWordIndex: 0,
  targetWord: "karma",
  guesses: ["kaama", "karta"],
  currentTurn: "user-uuid",
  hintsUsed: 1,
  wordList: "default" // or custom list ID
}
```

---

### Game 2: Antyakshari Lite (अन्त्याक्षरी)
**Tagline:** "The endless word chain"

#### Game Mechanics
- **Type:** Word chain, real-time multiplayer
- **Players:** 2-4
- **Rules:** Each word must start with the last syllable/sound of previous word
- **Categories:** Optional restrictions (animals, nature, gods)
- **Win Condition:** Last player with a valid word wins

#### Gameplay Flow
1. Game starts with a random Sanskrit word (e.g., "Gaja" - elephant)
2. Player 1's turn: Must enter word starting with "ja" (e.g., "Jala" - water)
3. System validates:
   - Word starts with correct sound
   - Word is in dictionary OR accepted by lenient spelling check
   - Word hasn't been used in current game
4. Turn passes to next player
5. Continue until a player cannot provide valid word (30 second timer)
6. Remaining players continue until one winner

#### Features
- **Lenient Spelling:** Accept variations ("Agachami" / "Aagacchāmi")
- **Sound Matching:** Smart phonetic matching for last syllable
- **Timer:** 30 seconds per turn (configurable)
- **Category Mode:** Filter words by category
- **Dictionary Lookup:** Show meaning after each word submission

#### UI Components
- Word chain display (scrolling list of submitted words)
- Input field with auto-suggest
- Timer countdown
- Player turn indicator
- Category selector (optional)
- Used words list

#### Data Storage
```javascript
// Game State for Antyakshari
{
  wordChain: [
    {word: "gaja", player: "user-1", timestamp: "..."},
    {word: "jala", player: "user-2", timestamp: "..."}
  ],
  currentTurn: "user-3",
  requiredStart: "la",
  usedWords: ["gaja", "jala"],
  category: "animals", // optional
  turnStartTime: "...",
  activePlayers: ["user-1", "user-2", "user-3"]
}
```

---

### Game 3: Riddle Me Sanskrit (प्रहेलिका)
**Tagline:** "Picture worth a thousand words"

#### Game Mechanics
- **Type:** Riddle solving, single/multiplayer
- **Players:** 1+ (cooperative or competitive)
- **Answer Format:** Single Sanskrit word (transliteration)
- **Difficulty:** Beginner level vocabulary only
- **Riddle Types:** Text-based OR picture-based

#### Gameplay Flow
1. System presents riddle:
   - **Text:** "I have a neck but no head, and wear a cap. What am I?"
   - **Picture:** Image of a bottle
2. Player types answer (e.g., "bottle" → "बोतल" / "botala")
3. System validates with lenient matching
4. Multiplayer: First correct answer wins round
5. Show word meaning and pronunciation after reveal
6. Proceed to next riddle

#### Features
- **LLM-Generated Riddles:** Simple, beginner-friendly riddles
- **Image Riddles:** Visual clues for concrete nouns
- **Hint System:** Progressive hints (letter count → first letter → syllables)
- **Word Learning:** Display Devanagari, transliteration, meaning
- **Difficulty Levels:** Easy (common objects) → Medium (actions) → Hard (abstract)

#### UI Components
- Riddle display area (text or image)
- Answer input field
- Hint button (progressive hints)
- Validation feedback
- Word reveal card (Devanagari + transliteration + meaning)

#### Data Storage
```javascript
// Riddle Structure
{
  id: "riddle-123",
  type: "text", // or "image"
  riddle: "I have a neck but no head...",
  imageUrl: null, // or URL for image riddles
  answer: "botala",
  answerDevanagari: "बोतल",
  meaning: "bottle",
  difficulty: 1,
  hints: [
    "It's a container",
    "6 letters",
    "Starts with 'b'"
  ]
}

// Game State
{
  currentRiddle: "riddle-123",
  hintsRevealed: 1,
  attempts: 2,
  scores: {
    "user-1": 5,
    "user-2": 3
  }
}
```

---

### Game 4: Verse Completer (समस्यापूर्ति)
**Tagline:** "Complete the wisdom"

#### Game Mechanics
- **Type:** Shloka completion, multiple choice or type-in
- **Players:** 1+ (competitive)
- **Format:** 3 lines shown, complete the 4th line
- **Validation:** Lenient spelling matching
- **Learning Focus:** Famous shlokas and their meanings

#### Gameplay Flow
1. Display 3 lines of famous shloka (transliteration):
   ```
   Om Asato Maa Sad-Gamaya
   Tamaso Maa Jyotir-Gamaya
   Mrtyor-Maa Amrtam Gamaya
   ___________________
   ```
2. Player must complete 4th line:
   - **Mode A:** Multiple choice (3 options)
   - **Mode B:** Type the line
3. Validate with lenient spelling
4. Show full shloka with meaning after answer
5. Multiplayer: First correct answer scores points

#### Features
- **Shloka Database:** Well-known beginner shlokas (Gayatri Mantra, Shanti Mantra, etc.)
- **Learning Mode:** Show full shloka + translation before game
- **Difficulty Levels:** Common shlokas only, no rare shlokas

#### UI Components
- Shloka display (3 visible lines in styled boxes)
- Answer input OR multiple choice buttons
- Submit button
- Full shloka reveal (Devanagari + transliteration + meaning)
- Score display (multiplayer)

#### Data Storage
```javascript
// Shloka Structure (from database)
{
  id: "shloka-123",
  name: "Shanti Mantra",
  lines: [
    "Om Asato Maa Sad-Gamaya",
    "Tamaso Maa Jyotir-Gamaya",
    "Mrtyor-Maa Amrtam Gamaya",
    "Om Shanti Shanti Shanti"
  ],
  linesDevanagari: [...],
  meaning: "Lead me from ignorance to truth...",
  difficulty: 1,
  source: "Brihadaranyaka Upanishad"
}

// Game State
{
  currentShloka: "shloka-123",
  hiddenLineIndex: 3,
  mode: "multiple-choice", // or "type-in"
  options: ["Option A", "Option B", "Option C"], // for MC mode
  attempts: 1,
  scores: {"user-1": 10}
}
```

---

## User Interface Design

### Design System: Manuscript Modernism

**Visual Concept:** Ancient Sanskrit palm-leaf manuscripts meet contemporary minimalism.

#### Color Palette
```css
/* Primary Colors */
--bg-manuscript: #F5F1E8;      /* Warm cream (paper) */
--bg-parchment: #E8E0D5;       /* Darker parchment */
--text-ink: #2C3E50;           /* Deep blue-gray (ink) */
--text-accent: #4A5D7F;        /* Indigo */

/* Game Feedback */
--correct: #B8860B;            /* Dark goldenrod */
--present: #CD853F;            /* Peru/amber */
--absent: #8B8B83;             /* Warm gray */
--success: #2E7D32;            /* Sanskrit green */
--error: #C62828;              /* Sanskrit red */

/* Accents */
--gold-highlight: #DAA520;     /* Goldenrod */
--border-ornament: #9C8B7A;    /* Antique bronze */
```

#### Typography
```css
/* Display/Headings */
font-family: 'Playfair Display', serif;
/* Sanskrit text, game titles */

/* Body/UI */
font-family: 'DM Sans', sans-serif;
/* Gameplay, buttons, input */

/* Devanagari */
font-family: 'Noto Sans Devanagari', sans-serif;
/* Sanskrit text in Devanagari script */
```

#### Layout Structure
```
┌─────────────────────────────────────────────────────┐
│                    Header                            │
│  [Logo: शब्द मित्र]  [User: Avatar]  [Logout]      │
├──────────┬──────────────────────────────────────────┤
│          │                                           │
│  Sidebar │         Main Game Area                    │
│          │                                           │
│  Games:  │  ┌─────────────────────────────────┐     │
│  • Rupak │  │   Game Title & Stats            │     │
│  • Antya │  ├─────────────────────────────────┤     │
│  • Riddl │  │                                 │     │
│  • Verse │  │   Game Board / Content          │     │
│          │  │                                 │     │
│  Custom  │  │                                 │     │
│  [Upload]│  ├─────────────────────────────────┤     │
│          │  │   Controls / Input              │     │
│          │  └─────────────────────────────────┘     │
│          │                                           │
└──────────┴──────────────────────────────────────────┘
```

#### Component Styles

**Letter Tiles (Rupaksham):**
- 60x60px squares
- Border radius: 8px
- Border: 2px solid var(--border-ornament)
- Font: 24px bold, DM Sans
- Flip animation: rotateX(180deg) over 0.4s
- States: empty → filled → revealed (colored)

**Buttons:**
- Primary: Rounded, indigo background, white text
- Secondary: Outlined, transparent background
- Hover: Subtle lift (box-shadow), scale(1.02)
- Disabled: Opacity 0.5, cursor not-allowed

**Input Fields:**
- Border: 2px solid var(--border-ornament)
- Focus: Border color → var(--text-accent), glow
- Font: 16px DM Sans
- Padding: 12px 16px

**Decorative Elements:**
- Corner ornaments: SVG geometric patterns inspired by Sanskrit manuscripts
- Subtle texture overlay on backgrounds
- Elegant borders around game boards

#### Animations
```css
/* Tile Flip (Rupaksham) */
@keyframes flip {
  0% { transform: rotateX(0); }
  50% { transform: rotateX(90deg); }
  100% { transform: rotateX(0); }
}

/* Shake (Invalid Input) */
@keyframes shake {
  0%, 100% { transform: translateX(0); }
  25% { transform: translateX(-10px); }
  75% { transform: translateX(10px); }
}

/* Pulse (Hint Button) */
@keyframes pulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.8; transform: scale(1.05); }
}

/* Fade In/Out (Transitions) */
@keyframes fadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}
```

#### Responsive Breakpoints
- **Desktop:** 1024px+ (sidebar + main layout)
- **Tablet:** 768px - 1023px (collapsible sidebar)
- **Mobile:** < 768px (stacked layout, bottom nav)

---

## Multiplayer Features

### Game Session Management

**Session Lifecycle:**
1. **Create:** User creates new game session (selects game type)
2. **Invite:** Share session link OR invite from friends list
3. **Join:** Players join via link (authenticated)
4. **Start:** Creator starts game when ready (min 2 players for competitive)
5. **Play:** Real-time turn-based or simultaneous gameplay
6. **Complete:** Game ends, show results, option to play again

**Session States:**
- `waiting` - Lobby, waiting for players
- `active` - Game in progress
- `completed` - Game finished

### Real-time Communication

**Supabase Realtime Channels:**
```javascript
// Subscribe to game session updates
const channel = supabase.channel(`game:${sessionId}`)
  .on('postgres_changes', {
    event: '*',
    schema: 'public',
    table: 'game_states',
    filter: `session_id=eq.${sessionId}`
  }, handleGameUpdate)
  .subscribe();

// Broadcast player actions
channel.send({
  type: 'broadcast',
  event: 'player_move',
  payload: { userId, move }
});
```

### Turn Management

**Turn-based Games (Rupaksham, Verse Completer):**
- `current_turn_user_id` stored in game_states
- Turn timer: 60 seconds (configurable)
- Auto-skip on timeout
- Turn order: Round-robin based on join order

**Real-time Games (Antyakshari, Riddle competitive):**
- All players active simultaneously
- First valid answer wins
- 30-second response window

### Presence & Notifications

**Player Presence:**
- Online/offline status via Supabase Realtime presence
- Typing indicators (for Antyakshari)
- "Player X's turn" notifications

**In-game Notifications:**
- Turn notifications
- Game invites
- Session status changes
- Achievement unlocks (future)

---

## AI Integration (WebLLM)

### Model Selection
**Recommended:** Llama-3.2-1B-Instruct-q4f16_1-MLC
- Size: ~600MB download
- Speed: 2-5 seconds inference on modern laptops
- Quality: Sufficient for simple hints and riddles

### Use Cases

#### 1. Rupaksham Hints
```javascript
async function generateWordHint(word) {
  const prompt = `Provide a concise 1-sentence hint for the Sanskrit word "${word}" (romanized). Focus on its meaning or common usage. Keep it under 20 words.`;

  const response = await llmEngine.chat.completions.create({
    messages: [{role: 'user', content: prompt}],
    max_tokens: 50,
    temperature: 0.7
  });

  return response.choices[0].message.content;
}
```

#### 2. Riddle Generation
```javascript
async function generateRiddle(sanskritWord, difficulty = 1) {
  const prompt = `Create a simple riddle for the Sanskrit word "${sanskritWord}" (meaning: ${meaning}).
  Difficulty: beginner level.
  Format: One-sentence riddle suitable for a child.
  Example: "I have a neck but no head. What am I?" (bottle)`;

  const response = await llmEngine.chat.completions.create({
    messages: [{role: 'user', content: prompt}],
    max_tokens: 80,
    temperature: 0.8
  });

  return response.choices[0].message.content;
}
```

#### 3. Spelling Validation (Antyakshari/Verse Completer)
```javascript
async function validateSpelling(userInput, correctAnswer) {
  const prompt = `Are "${userInput}" and "${correctAnswer}" the same Sanskrit word with different transliteration?
  Answer only: YES or NO`;

  const response = await llmEngine.chat.completions.create({
    messages: [{role: 'user', content: prompt}],
    max_tokens: 5,
    temperature: 0.1
  });

  return response.choices[0].message.content.toUpperCase().includes('YES');
}
```

### Client-side Implementation
```javascript
// Initialize WebLLM on app load
import { CreateMLCEngine } from '@mlc-ai/web-llm';

let llmEngine = null;

export async function initWebLLM(onProgress) {
  if (llmEngine) return llmEngine;

  llmEngine = await CreateMLCEngine(
    'Llama-3.2-1B-Instruct-q4f16_1-MLC',
    {
      initProgressCallback: onProgress // Show download progress
    }
  );

  return llmEngine;
}
```

### User Experience Considerations
- **First Load:** Show clear progress bar for model download (~600MB)
- **Caching:** Model cached in browser IndexedDB (reused across sessions)
- **Loading States:** Show "Generating hint..." spinner during inference
- **Fallback:** If WebLLM fails, use pre-written hints from database
- **Browser Compatibility:** Warn users on Safari/Firefox (WebGPU required)

---

## Authentication & Authorization

### Authentication Flow

**Google OAuth via Supabase:**
```javascript
// Login
const { data, error } = await supabase.auth.signInWithOAuth({
  provider: 'google',
  options: {
    redirectTo: `${window.location.origin}/auth/callback`
  }
});

// Logout
await supabase.auth.signOut();

// Get current user
const { data: { user } } = await supabase.auth.getUser();
```

### Authorization Rules (RLS)

**Profiles Table:**
```sql
-- Users can read all profiles
CREATE POLICY "Public profiles are viewable by everyone"
  ON profiles FOR SELECT
  USING (true);

-- Users can update own profile
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);
```

**Game Sessions:**
```sql
-- Anyone can view active sessions
CREATE POLICY "Active sessions are visible"
  ON game_sessions FOR SELECT
  USING (status != 'deleted');

-- Only creator can update session
CREATE POLICY "Creator can update session"
  ON game_sessions FOR UPDATE
  USING (auth.uid() = created_by);

-- Session participants can read game state
CREATE POLICY "Participants can read game state"
  ON game_states FOR SELECT
  USING (
    session_id IN (
      SELECT session_id FROM session_players
      WHERE user_id = auth.uid()
    )
  );
```

### User Roles (Future)
- `player` (default)
- `moderator` (can flag inappropriate content)
- `admin` (full access)

---

## API Endpoints (Cloudflare Workers)

### Game Validation Endpoints

**POST `/api/validate-word`**
```javascript
// Validate word for Rupaksham/Antyakshari
{
  "word": "karma",
  "gameType": "rupaksham",
  "context": {...} // game-specific context
}

Response:
{
  "valid": true,
  "feedback": {
    "correct": [0, 4],
    "present": [1, 2],
    "absent": [3]
  }
}
```

**POST `/api/generate-hint`**
```javascript
// Fallback server-side hint generation
{
  "word": "dharma",
  "gameType": "rupaksham"
}

Response:
{
  "hint": "Righteous duty or moral order in Hinduism"
}
```

**POST `/api/validate-shloka`**
```javascript
// Validate shloka line completion
{
  "shlokaId": "shloka-123",
  "userAnswer": "Om Shanti Shanti Shantih",
  "lineIndex": 3
}

Response:
{
  "correct": true,
  "normalizedAnswer": "om shanti shanti shanti"
}
```

### Session Management

**POST `/api/sessions/create`**
```javascript
{
  "gameType": "rupaksham",
  "settings": {
    "maxPlayers": 2,
    "difficulty": 1
  }
}

Response:
{
  "sessionId": "uuid",
  "inviteLink": "https://shabda-mitra.app/join/abc123"
}
```

**POST `/api/sessions/:id/join`**
```javascript
Response:
{
  "success": true,
  "session": {...}
}
```

---

## Data Models & Validation

### Word Validation

**Lenient Spelling Matcher:**
```javascript
function normalizeTransliteration(word) {
  return word
    .toLowerCase()
    .replace(/ā/g, 'a')
    .replace(/ī/g, 'i')
    .replace(/ū/g, 'u')
    .replace(/ṛ/g, 'r')
    .replace(/ḥ/g, 'h')
    .replace(/ṁ/g, 'm')
    .replace(/ṅ/g, 'n')
    .replace(/ñ/g, 'n')
    .replace(/ṭ/g, 't')
    .replace(/ḍ/g, 'd')
    .replace(/ṇ/g, 'n')
    .replace(/ś/g, 's')
    .replace(/ṣ/g, 's')
    .replace(/[^a-z]/g, ''); // Remove non-alpha
}

function matchesLenient(userInput, correctAnswer) {
  const normalized1 = normalizeTransliteration(userInput);
  const normalized2 = normalizeTransliteration(correctAnswer);

  // Exact match after normalization
  if (normalized1 === normalized2) return true;

  // Levenshtein distance <= 1 (allow 1 typo)
  return levenshteinDistance(normalized1, normalized2) <= 1;
}
```

### Sound Matching (Antyakshari)

```javascript
function getLastSound(word) {
  const normalized = normalizeTransliteration(word);
  // Extract last syllable (simplified: last 1-2 chars)
  return normalized.slice(-2);
}

function getFirstSound(word) {
  const normalized = normalizeTransliteration(word);
  return normalized.slice(0, 2);
}

function isValidChain(prevWord, nextWord) {
  const lastSound = getLastSound(prevWord);
  const firstSound = getFirstSound(nextWord);

  return firstSound.startsWith(lastSound) ||
         lastSound.startsWith(firstSound);
}
```

---

## Non-Functional Requirements

### Performance
- **Initial Load:** < 3 seconds (excluding WebLLM download)
- **WebLLM Download:** Show progress, allow playing while downloading
- **Game Actions:** < 200ms response time
- **Realtime Updates:** < 500ms latency for multiplayer actions

### Scalability
- **Concurrent Users:** 100+ (MVP phase)
- **Database:** Supabase free tier (500MB, 2GB bandwidth/month)
- **Cloudflare Workers:** 100k requests/day (free tier)

### Security
- **Authentication:** OAuth 2.0 via Supabase
- **RLS:** All database queries filtered by user permissions
- **Input Validation:** Sanitize all user inputs
- **Rate Limiting:** 10 requests/minute per user (Cloudflare)

### Browser Compatibility
- **Required:** Chrome/Edge 113+ (WebGPU for WebLLM)
- **Fallback:** Server-side hints for unsupported browsers
- **Mobile:** Responsive design, tested on iOS Safari & Chrome Android

### Accessibility
- **Keyboard Navigation:** Full keyboard support
- **Screen Readers:** ARIA labels on all interactive elements
- **Color Contrast:** WCAG AA compliant
- **Font Sizes:** Minimum 16px, scalable

---

## Development Plan

### Phase 1: Foundation (Week 1-2)
**Tasks:**
- [ ] Initialize React + Vite project
- [ ] Set up Supabase project (database, auth)
- [ ] Configure Cloudflare Workers
- [ ] Implement database schema
- [ ] Set up Drizzle ORM
- [ ] Google OAuth integration
- [ ] Basic UI framework (Tailwind, routing)
- [ ] Design system implementation

**Deliverable:** Authenticated app shell with database connection

### Phase 2: Core Gameplay (Week 3-4)
**Tasks:**
- [ ] Implement Rupaksham game logic
- [ ] WebLLM integration for hints
- [ ] Build game UI components
- [ ] Implement turn-based multiplayer
- [ ] Session management (create/join)
- [ ] Realtime updates via Supabase

**Deliverable:** Playable Rupaksham (single + multiplayer)

### Phase 3: Additional Games (Week 5-6)
**Tasks:**
- [ ] Implement Antyakshari Lite
- [ ] Implement Riddle Me Sanskrit
- [ ] Implement Verse Completer
- [ ] Build shloka database
- [ ] LLM riddle generation
- [ ] Word chain validation logic

**Deliverable:** All 4 games functional

### Phase 4: Polish & Testing (Week 7-8)
**Tasks:**
- [ ] UI/UX refinement (animations, transitions)
- [ ] Responsive design testing
- [ ] Integration tests (Vitest)
- [ ] E2E tests (Playwright)
- [ ] Performance optimization
- [ ] Cross-browser testing
- [ ] Bug fixes

**Deliverable:** Production-ready demo

### Phase 5: Deployment
**Tasks:**
- [ ] Deploy frontend to Cloudflare Pages
- [ ] Deploy Workers to Cloudflare
- [ ] Configure custom domain
- [ ] Set up monitoring (Sentry/LogRocket)
- [ ] Launch demo

**Deliverable:** Live platform at shabda-mitra.app

---

## Testing Strategy

### Unit Tests (Vitest)
```javascript
// Example: Word validation logic
describe('Word Validation', () => {
  test('normalizes transliteration', () => {
    expect(normalizeTransliteration('Kārma')).toBe('karma');
  });

  test('matches lenient spelling', () => {
    expect(matchesLenient('Agachami', 'Aagacchāmi')).toBe(true);
  });
});
```

### Integration Tests (Vitest + Supabase)
```javascript
// Example: Game session creation
describe('Game Sessions', () => {
  test('creates new session', async () => {
    const { data } = await createSession('rupaksham', user.id);
    expect(data.status).toBe('waiting');
  });

  test('allows player to join', async () => {
    const { error } = await joinSession(sessionId, user2.id);
    expect(error).toBeNull();
  });
});
```

### E2E Tests (Playwright)
```javascript
// Example: Full game flow
test('complete Rupaksham game', async ({ page }) => {
  await page.goto('/games/rupaksham');
  await page.fill('[data-testid="guess-input"]', 'karma');
  await page.click('[data-testid="submit-guess"]');
  await expect(page.locator('.tile-correct')).toHaveCount(5);
});
```

### Auth Testing
- **One-time auth:** Authenticate once with Playwright, save state
- **Reuse:** Load saved auth state for subsequent tests
- **No mocking:** Use real Supabase test project

---

## Deployment Architecture

### Cloudflare Pages (Frontend)
```yaml
Build Settings:
  Framework: Vite
  Build command: npm run build
  Build output: dist
  Node version: 18

Environment Variables:
  VITE_SUPABASE_URL: <supabase-url>
  VITE_SUPABASE_ANON_KEY: <anon-key>
```

### Cloudflare Workers (API)
```javascript
// wrangler.toml
name = "shabda-mitra-api"
main = "src/index.ts"
compatibility_date = "2024-01-01"

[env.production]
vars = { ENVIRONMENT = "production" }

[[env.production.d1_databases]]
binding = "DB"
database_name = "shabda-mitra"
database_id = "<uuid>"
```

### Supabase Project
- **Region:** US East (closest to Cloudflare edge)
- **Plan:** Free tier → Pro (when scaling)
- **Backups:** Daily automated backups
- **RLS:** Enabled on all tables

---

## Future Enhancements (Post-MVP)

### Gameplay
- [ ] Audio pronunciation for Sanskrit words
- [ ] Daily challenges with leaderboards
- [ ] Achievement system (badges)
- [ ] Themed word lists (festivals, mythology)
- [ ] Timed competitive modes
- [ ] Practice mode (unlimited attempts)

### Social
- [ ] Friends list & invites
- [ ] In-game chat
- [ ] Share results to social media
- [ ] Global leaderboards
- [ ] Clan/team features

### Learning
- [ ] Progress tracking & analytics
- [ ] Personalized word recommendations
- [ ] Flashcard mode for learned words
- [ ] Grammar tips & lessons
- [ ] Video tutorials

### Technical
- [ ] Progressive Web App (PWA)
- [ ] Offline mode (Service Worker)
- [ ] Mobile native apps (React Native)
- [ ] Better LLM models (Llama 3 70B for complex hints)
- [ ] Vector search for word similarity

---

## Success Metrics

### MVP Launch Goals
- **User Acquisition:** 100 registered users (first month)
- **Engagement:** 50% of users play >3 games
- **Retention:** 30% weekly active users (WAU)
- **Technical:** <1% error rate, 99% uptime

### Qualitative Goals
- Positive user feedback on game mechanics
- Smooth multiplayer experience (no lag complaints)
- LLM hints are helpful and accurate
- UI is intuitive (no tutorial needed)

---

## Risks & Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| WebLLM browser compatibility | High | Fallback to server-side hints (Cloudflare AI) |
| Supabase free tier limits | Medium | Optimize queries, upgrade to Pro if needed |
| Multiplayer latency | Medium | Use Supabase Realtime (optimized WebSocket) |
| Sanskrit word database quality | High | Curate high-quality word lists, community moderation |
| User adoption (niche audience) | Medium | Focus on quality over quantity, targeted marketing |

---

## Open Questions

1. **Monetization:** Should we plan for freemium model later? (Ads, premium word lists)
2. **Content Moderation:** How to handle user-generated custom word lists?
3. **Localization:** Support other Indic languages (Hindi, Tamil)?
4. **Mobile Apps:** React Native apps or PWA sufficient?
5. **Scaling:** What's the max user load we should design for?

---

## Appendix

### Glossary
- **Antyakshari:** Traditional Indian word game where players chain words
- **Prahelikā:** Sanskrit riddles
- **Samasya-purti:** Poetic challenge of completing verses
- **Shloka:** Sanskrit verse/stanza
- **Transliteration:** Romanized spelling of Sanskrit (e.g., "karma")
- **Devanagari:** Script used for Sanskrit (e.g., "कर्म")

### Resources
- [Supabase Documentation](https://supabase.com/docs)
- [WebLLM GitHub](https://github.com/mlc-ai/web-llm)
- [Drizzle ORM](https://orm.drizzle.team/)
- [Cloudflare Workers](https://developers.cloudflare.com/workers/)
- [Sanskrit Digital Library](https://sanskritdocuments.org/)

### References
- User preferences from CLAUDE.md
- Original Rupaksham plan (plan mode transcript)
- Game concepts from user requirements

---

**Document Status:** Draft - Ready for Review
**Next Steps:** Review with stakeholder → Begin Phase 1 implementation
