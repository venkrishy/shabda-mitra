# Phase 1: Rupaksham Solo Game (No Auth, No DB, No Multiplayer)

**Goal:** Build a functional single-player Rupaksham game running entirely in the browser with local storage and WebLLM hints.

**Timeline:** 2-3 weeks
**Priority:** P0 - Critical
**Dependencies:** None

---

## Overview

Phase 1 delivers a working prototype of the Rupaksham game that can be played immediately without any authentication or backend infrastructure. All game state is stored locally in the browser, and the WebLLM model provides AI-powered hints.

## Scope

### In Scope
- Single-player Rupaksham word guessing game
- Client-side game logic and state management
- Local storage for game progress and stats
- WebLLM integration for AI hints
- On-screen keyboard with color feedback
- Letter tile grid with animations
- Predefined word lists (JSON files)
- Basic UI with the Manuscript Modernism design system
- Responsive design (mobile-first)

### Out of Scope
- User authentication
- Database storage
- Multiplayer features
- User profiles
- Session management
- Custom word list uploads (will load from JSON files)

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
│  │  │  Game UI   │  │  WebLLM    │ │   │
│  │  │ Components │  │   Hints    │ │   │
│  │  └────────────┘  └────────────┘ │   │
│  │                                  │   │
│  │  ┌────────────────────────────┐ │   │
│  │  │   Local Storage            │ │   │
│  │  │   - Game state             │ │   │
│  │  │   - User stats             │ │   │
│  │  │   - Word progress          │ │   │
│  │  └────────────────────────────┘ │   │
│  └──────────────────────────────────┘   │
│                                          │
│  Static Word Lists (JSON)                │
│  - beginner.json                         │
│  - intermediate.json                     │
│  - advanced.json                         │
└─────────────────────────────────────────┘
```

---

## Features

### Core Game Mechanics
1. **Word Grid**
   - 6 rows x 5 columns letter grid
   - Color-coded feedback (correct/present/absent)
   - Tile flip animations on reveal
   - Empty state with dashed borders

2. **On-screen Keyboard**
   - QWERTY layout
   - Color updates based on letter status
   - Click and physical keyboard support
   - Special keys: Enter, Backspace

3. **Game Flow**
   - Select difficulty level (Beginner/Intermediate/Advanced)
   - 10-15 words per level
   - 6 attempts per word
   - Automatic progression to next word
   - Reveal answer on failure

4. **AI Hints**
   - WebLLM-powered hint generation
   - Click "Get Hint" button
   - Display word meaning/context
   - Track hints used

5. **Statistics**
   - Words completed
   - Success rate
   - Current streak
   - Best streak
   - Total hints used
   - Stored in localStorage

### UI Components
- Landing page with game start
- Difficulty selector
- Game board with grid and keyboard
- Stats display
- Hint display area
- Win/Loss modals
- Level completion screen

---

## Data Structures

### Game State (localStorage)

```typescript
interface GameState {
  currentLevel: number;
  currentWordIndex: number;
  targetWord: string;
  guesses: string[];
  letterStatus: Map<string, 'correct' | 'present' | 'absent'>;
  hintsUsed: number;
  wordList: string; // 'beginner' | 'intermediate' | 'advanced'
  isComplete: boolean;
  isWon: boolean;
}
```

### User Stats (localStorage)

```typescript
interface UserStats {
  gamesPlayed: number;
  gamesWon: number;
  wordsCompleted: number;
  currentStreak: number;
  bestStreak: number;
  totalHintsUsed: number;
  lastPlayed: string; // ISO date
}
```

### Word List Format (JSON)

```json
{
  "name": "Beginner Words",
  "difficulty": 1,
  "words": [
    {
      "word": "karma",
      "devanagari": "कर्म",
      "meaning": "Action or deed",
      "hint": "The cosmic principle of cause and effect"
    }
  ]
}
```

---

## File Structure

```
src/
├── components/
│   ├── Rupaksham/
│   │   ├── GameBoard.tsx
│   │   ├── LetterTile.tsx
│   │   ├── TileGrid.tsx
│   │   ├── Keyboard.tsx
│   │   ├── Key.tsx
│   │   ├── HintPanel.tsx
│   │   ├── StatsDisplay.tsx
│   │   ├── WinModal.tsx
│   │   ├── LoseModal.tsx
│   │   └── DifficultySelector.tsx
│   └── shared/
│       ├── Button.tsx
│       ├── Modal.tsx
│       ├── Toast.tsx
│       └── Spinner.tsx
├── lib/
│   ├── webllm.ts          # WebLLM initialization and hint generation
│   ├── gameLogic.ts       # Core game validation logic
│   ├── storage.ts         # localStorage utilities
│   └── validation.ts      # Word validation and normalization
├── hooks/
│   ├── useGameState.ts
│   ├── useKeyboard.ts
│   ├── useWebLLM.ts
│   └── useStats.ts
├── data/
│   ├── wordlists/
│   │   ├── beginner.json
│   │   ├── intermediate.json
│   │   └── advanced.json
│   └── constants.ts       # Imported from config/
├── styles/
│   ├── theme.css
│   ├── animations.css
│   ├── components.css
│   └── rupaksham.css      # Game-specific styles
└── App.tsx
```

---

## Implementation Tasks

See JIRA stories in `/jira/phase-1-stories.md`

---

## Testing Strategy

### Unit Tests (Vitest)
- Word validation logic
- Letter status calculation
- Lenient spelling matcher
- LocalStorage utilities

### Integration Tests
- Complete game flow (start to win)
- Hint generation and display
- Stats tracking and persistence
- Keyboard input handling

### Manual Testing
- Cross-browser compatibility (Chrome, Edge, Safari)
- Mobile responsive design
- Accessibility (keyboard navigation, screen readers)
- WebLLM model download and caching

---

## Deployment

**Target:** Cloudflare Pages

### Build Configuration
```yaml
Framework: Vite
Build command: npm run build
Build output: dist
Node version: 20
```

### Environment Variables
```bash
# None required for Phase 1 (all client-side)
VITE_PHASE: "1"
VITE_ENABLE_AUTH: "false"
VITE_ENABLE_DB: "false"
```

---

## Success Criteria

- [ ] User can play complete Rupaksham game without any authentication
- [ ] Game logic correctly validates words and provides feedback
- [ ] WebLLM hints work on supported browsers (Chrome, Edge)
- [ ] Game state persists across browser refreshes
- [ ] Stats are tracked and displayed accurately
- [ ] UI is responsive and works on mobile devices
- [ ] Animations are smooth and enhance UX
- [ ] Accessibility standards met (WCAG AA)
- [ ] Initial load time < 3 seconds (excluding WebLLM download)
- [ ] WebLLM download shows clear progress indicator

---

## Known Limitations

1. **Browser Compatibility**: WebLLM requires WebGPU (Chrome/Edge 113+)
2. **Data Persistence**: localStorage only - data lost if browser cache cleared
3. **No Sync**: Progress not synced across devices
4. **Word Lists**: Limited to predefined lists (no custom uploads)
5. **Solo Only**: No multiplayer or competitive features

---

## Migration Path to Phase 2

When moving to Phase 2 (database integration):
1. Export localStorage data to migration format
2. Offer users option to import existing progress
3. Replace localStorage calls with Supabase queries
4. Maintain backward compatibility for existing users
