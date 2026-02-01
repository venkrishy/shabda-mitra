# Phase 4: Multiplayer + All Games

**Goal:** Add multiplayer support and implement all remaining games (Antyakshari, Riddle, Verse Completer).

**Timeline:** 3-4 weeks
**Priority:** P2 - Medium
**Dependencies:** Phase 3 complete

---

## Overview

Phase 4 completes the full vision of Shabda Mitra by adding multiplayer capabilities and all four games. Users can now play cooperatively or competitively with friends in real-time.

## Scope

### In Scope
- Supabase Realtime for multiplayer
- Session management (create, join, invite)
- Turn-based gameplay
- Antyakshari Lite game
- Riddle Me Sanskrit game
- Verse Completer game
- Player presence indicators
- In-game notifications
- Game session history
- Leaderboards (basic)

### Out of Scope
- Voice/video chat
- Advanced social features
- Payment/monetization
- Mobile native apps
- Achievements system (future)

---

## Technical Architecture

```
┌─────────────────────────────────────────┐
│         User Browser (Player 1)          │
│  ┌────────────────────────────────────┐ │
│  │     React App + Supabase Client    │ │
│  │                                    │ │
│  │  Realtime Subscription:            │ │
│  │  - Game state changes              │ │
│  │  - Player actions                  │ │
│  │  - Turn updates                    │ │
│  └──────────────┬─────────────────────┘ │
└─────────────────┼──────────────────────────┘
                  │
       WebSocket  │
                  │
┌─────────────────▼──────────────────────────┐
│         Supabase Realtime                  │
│  - Broadcast player moves                  │
│  - Presence tracking                       │
│  - Database change subscriptions           │
└─────────────────┬──────────────────────────┘
                  │
┌─────────────────▼──────────────────────────┐
│         PostgreSQL + RLS                   │
│                                            │
│  Tables:                                   │
│  - sm_game_sessions                        │
│  - sm_session_players                      │
│  - sm_game_states                          │
│  - sm_game_moves                           │
│  - sm_antyakshari_words                    │
│  - sm_riddle_riddles                       │
│  - sm_verse_shlokas                        │
└────────────────────────────────────────────┘
                  ▲
                  │ WebSocket
                  │
┌─────────────────┼──────────────────────────┐
│         User Browser (Player 2)            │
│  ┌──────────────┴───────────────────────┐ │
│  │     React App + Supabase Client      │ │
│  └──────────────────────────────────────┘ │
└────────────────────────────────────────────┘
```

---

## Multiplayer Session Flow

### Session Creation

```typescript
// Create new game session
async function createGameSession(gameType: GameType, settings: GameSettings) {
  const { data: session } = await supabase
    .from('sm_game_sessions')
    .insert({
      game_type: gameType,
      created_by: user.id,
      status: 'waiting',
      settings,
    })
    .select()
    .single();

  // Add creator as first player
  await supabase.from('sm_session_players').insert({
    session_id: session.id,
    user_id: user.id,
    turn_order: 0,
  });

  return session;
}
```

### Joining Session

```typescript
// Join existing session
async function joinSession(sessionId: string) {
  // Get current player count
  const { count } = await supabase
    .from('sm_session_players')
    .select('*', { count: 'exact', head: true })
    .eq('session_id', sessionId);

  // Check if session is full
  const { data: session } = await supabase
    .from('sm_game_sessions')
    .select('game_type, settings')
    .eq('id', sessionId)
    .single();

  const maxPlayers = GAME_METADATA[session.game_type].maxPlayers;
  if (count >= maxPlayers) {
    throw new Error('Session is full');
  }

  // Add player
  await supabase.from('sm_session_players').insert({
    session_id: sessionId,
    user_id: user.id,
    turn_order: count,
  });
}
```

### Realtime Subscription

```typescript
// Subscribe to game updates
function useGameSession(sessionId: string) {
  const [gameState, setGameState] = useState(null);

  useEffect(() => {
    // Subscribe to game state changes
    const channel = supabase
      .channel(`game:${sessionId}`)
      .on('postgres_changes', {
        event: '*',
        schema: 'public',
        table: 'sm_game_states',
        filter: `session_id=eq.${sessionId}`,
      }, (payload) => {
        setGameState(payload.new);
      })
      .on('broadcast', {
        event: 'player_move',
      }, (payload) => {
        handlePlayerMove(payload);
      })
      .on('presence', { event: 'sync' }, () => {
        const state = channel.presenceState();
        updatePlayerPresence(state);
      })
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  }, [sessionId]);

  return { gameState };
}
```

---

## Game Implementations

### Antyakshari Lite

```typescript
interface AntyakshariState {
  wordChain: Array<{
    word: string;
    player: string;
    timestamp: string;
  }>;
  currentTurn: string; // user_id
  requiredStart: string; // syllable
  usedWords: string[];
  category?: string;
  turnStartTime: string;
  activePlayers: string[];
}

// Validate word chain
async function validateAntyakshariWord(
  word: string,
  gameState: AntyakshariState
): Promise<boolean> {
  // Check if word starts with required syllable
  const normalizedWord = normalizeTransliteration(word);
  const firstSound = getFirstSound(normalizedWord);

  if (!firstSound.startsWith(gameState.requiredStart)) {
    return false;
  }

  // Check if word already used
  if (gameState.usedWords.includes(normalizedWord)) {
    return false;
  }

  // Verify word exists in dictionary
  const { data } = await supabase
    .from('sm_antyakshari_words')
    .select('*')
    .eq('word_normalized', normalizedWord)
    .single();

  return !!data;
}
```

### Riddle Me Sanskrit

```typescript
interface RiddleState {
  currentRiddle: string; // riddle_id
  hintsRevealed: number;
  attempts: number;
  scores: Record<string, number>; // user_id -> score
  mode: 'cooperative' | 'competitive';
}

// Load random riddle
async function loadRandomRiddle(difficulty: number) {
  const { data: riddles } = await supabase
    .from('sm_riddle_riddles')
    .select('*')
    .eq('difficulty', difficulty)
    .eq('is_active', true);

  return riddles[Math.floor(Math.random() * riddles.length)];
}

// Validate answer
async function validateRiddleAnswer(
  riddleId: string,
  userAnswer: string
): Promise<boolean> {
  const { data: riddle } = await supabase
    .from('sm_riddle_riddles')
    .select('answer')
    .eq('id', riddleId)
    .single();

  return matchesLenient(userAnswer, riddle.answer);
}
```

### Verse Completer

```typescript
interface VerseState {
  currentShloka: string; // shloka_id
  hiddenLineIndex: number;
  mode: 'multiple-choice' | 'type-in';
  options?: string[]; // for MC mode
  attempts: number;
  scores: Record<string, number>;
}

// Load random shloka
async function loadRandomShloka(difficulty: number) {
  const { data: shlokas } = await supabase
    .from('sm_verse_shlokas')
    .select('*')
    .eq('difficulty', difficulty)
    .eq('is_active', true);

  const shloka = shlokas[Math.floor(Math.random() * shlokas.length)];

  // Hide a random line
  const hiddenIndex = Math.floor(Math.random() * shloka.lines.length);

  return { shloka, hiddenIndex };
}

// Validate completion
async function validateVerseCompletion(
  shlokaId: string,
  lineIndex: number,
  userAnswer: string
): Promise<boolean> {
  const { data: shloka } = await supabase
    .from('sm_verse_shlokas')
    .select('lines')
    .eq('id', shlokaId)
    .single();

  const correctLine = shloka.lines[lineIndex].transliteration;

  return matchesLenient(userAnswer, correctLine);
}
```

---

## Implementation Tasks

### 1. Multiplayer Infrastructure
- Implement session management (create/join/leave)
- Set up Supabase Realtime subscriptions
- Build presence tracking
- Create invite system (shareable links)
- Implement turn management

### 2. Antyakshari Lite
- Word dictionary database
- Sound matching logic
- Word chain validation
- Timer implementation
- Category filtering
- UI: word chain display, input, timer

### 3. Riddle Me Sanskrit
- Riddle database
- Progressive hint system
- Image riddle support
- Scoring system
- UI: riddle display, answer input, hints

### 4. Verse Completer
- Shloka database
- Multiple choice generator
- Lenient matching
- Shloka reveal screen
- UI: verse display, answer modes

### 5. Game Selection
- Game lobby/dashboard
- Game type selector
- Session browser
- Active games list

---

## Database Seeding

### Word Lists

```sql
-- Seed Antyakshari words
INSERT INTO sm_antyakshari_words (word, word_normalized, devanagari, meaning, first_sound, last_sound, category)
VALUES
  ('gaja', 'gaja', 'गज', 'elephant', 'ga', 'ja', 'animals'),
  ('jala', 'jala', 'जल', 'water', 'ja', 'la', 'nature'),
  ('lakshmi', 'laksmi', 'लक्ष्मी', 'goddess of wealth', 'la', 'mi', 'gods');
```

### Riddles

```sql
-- Seed riddles
INSERT INTO sm_riddle_riddles (riddle_type, riddle_text, answer, answer_devanagari, meaning, difficulty, hints)
VALUES
  ('text',
   'I have a neck but no head, and wear a cap',
   'botala',
   'बोतल',
   'bottle',
   1,
   '["It holds liquids", "6 letters", "Starts with b"]'::jsonb);
```

### Shlokas

```sql
-- Seed shlokas
INSERT INTO sm_verse_shlokas (name, lines, difficulty, source)
VALUES
  ('Shanti Mantra',
   '[
     {"sanskrit": "ॐ असतो मा सद्गमय", "transliteration": "Om Asato Maa Sad-Gamaya"},
     {"sanskrit": "तमसो मा ज्योतिर्गमय", "transliteration": "Tamaso Maa Jyotir-Gamaya"},
     {"sanskrit": "मृत्योर्मा अमृतं गमय", "transliteration": "Mrtyor-Maa Amrtam Gamaya"},
     {"sanskrit": "ॐ शान्तिः शान्तिः शान्तिः", "transliteration": "Om Shanti Shanti Shanti"}
   ]'::jsonb,
   1,
   'Brihadaranyaka Upanishad');
```

---

## Success Criteria

- [ ] Users can create and join multiplayer sessions
- [ ] Real-time updates work smoothly (< 500ms latency)
- [ ] All four games are playable
- [ ] Turn-based gameplay works correctly
- [ ] Player presence is tracked accurately
- [ ] Notifications work for turn changes
- [ ] Session history is recorded
- [ ] All games have proper validation
- [ ] UI is responsive for all games
- [ ] Database is properly seeded with content
- [ ] RLS policies enforce multiplayer access control

---

## Post-Phase 4 Enhancements

- Audio pronunciation for words
- Daily challenges
- Achievement system
- Friends list
- In-game chat
- Leaderboards
- Themed word packs
- Mobile native apps
- PWA support
