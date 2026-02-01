// Shabda Mitra - Application Constants
// All configuration values extracted from PRD

// =============================================================================
// GAME TYPES
// =============================================================================

export const GAME_TYPES = {
  RUPAKSHAM: 'rupaksham',
  ANTYAKSHARI: 'antyakshari',
  RIDDLE: 'riddle',
  VERSE: 'verse',
} as const;

export type GameType = typeof GAME_TYPES[keyof typeof GAME_TYPES];

export const GAME_METADATA = {
  [GAME_TYPES.RUPAKSHAM]: {
    name: 'Rupaksham',
    devanagari: 'रूपाक्षम',
    tagline: 'Wordle meets Sanskrit',
    description: 'Guess the Sanskrit word with color-coded feedback',
    minPlayers: 1,
    maxPlayers: 2,
    icon: '🔤',
  },
  [GAME_TYPES.ANTYAKSHARI]: {
    name: 'Antyakshari Lite',
    devanagari: 'अन्त्याक्षरी',
    tagline: 'The endless word chain',
    description: 'Create word chains where each word starts with the last sound',
    minPlayers: 2,
    maxPlayers: 4,
    icon: '🔗',
  },
  [GAME_TYPES.RIDDLE]: {
    name: 'Riddle Me Sanskrit',
    devanagari: 'प्रहेलिका',
    tagline: 'Picture worth a thousand words',
    description: 'Solve riddles to learn Sanskrit vocabulary',
    minPlayers: 1,
    maxPlayers: 6,
    icon: '🧩',
  },
  [GAME_TYPES.VERSE]: {
    name: 'Verse Completer',
    devanagari: 'समस्यापूर्ति',
    tagline: 'Complete the wisdom',
    description: 'Complete famous shlokas and learn their meanings',
    minPlayers: 1,
    maxPlayers: 6,
    icon: '📜',
  },
} as const;

// =============================================================================
// RUPAKSHAM GAME SETTINGS
// =============================================================================

export const RUPAKSHAM = {
  WORD_LENGTH: {
    MIN: 4,
    MAX: 5,
    DEFAULT: 5,
  },
  MAX_ATTEMPTS: 6,
  WORDS_PER_LEVEL: {
    MIN: 10,
    MAX: 15,
  },
  TILE_SIZE: 60, // pixels
  ANIMATION_DURATION: 400, // milliseconds
} as const;

// =============================================================================
// ANTYAKSHARI GAME SETTINGS
// =============================================================================

export const ANTYAKSHARI = {
  TURN_TIMEOUT: 30000, // 30 seconds in milliseconds
  MIN_WORD_LENGTH: 2,
  SOUND_LENGTH: 2, // syllable length for matching
  CATEGORIES: [
    'all',
    'animals',
    'nature',
    'gods',
    'objects',
    'actions',
    'qualities',
  ],
} as const;

// =============================================================================
// RIDDLE GAME SETTINGS
// =============================================================================

export const RIDDLE = {
  RIDDLE_TYPES: {
    TEXT: 'text',
    IMAGE: 'image',
  },
  MAX_HINTS: 3,
  CATEGORIES: [
    'objects',
    'animals',
    'nature',
    'actions',
    'abstract',
  ],
} as const;

// =============================================================================
// VERSE GAME SETTINGS
// =============================================================================

export const VERSE = {
  MODES: {
    MULTIPLE_CHOICE: 'multiple-choice',
    TYPE_IN: 'type-in',
  },
  CHOICES_COUNT: 3,
  MIN_LINES: 3,
  MAX_LINES: 8,
} as const;

// =============================================================================
// SESSION SETTINGS
// =============================================================================

export const SESSION = {
  STATES: {
    WAITING: 'waiting',
    ACTIVE: 'active',
    COMPLETED: 'completed',
    ABANDONED: 'abandoned',
  },
  TURN_TIMEOUT: 60000, // 60 seconds for turn-based games
  LOBBY_TIMEOUT: 300000, // 5 minutes before auto-abandon
} as const;

export type SessionState = typeof SESSION.STATES[keyof typeof SESSION.STATES];

// =============================================================================
// DIFFICULTY LEVELS
// =============================================================================

export const DIFFICULTY = {
  VERY_EASY: 1,
  EASY: 2,
  MEDIUM: 3,
  HARD: 4,
  VERY_HARD: 5,
} as const;

export type DifficultyLevel = typeof DIFFICULTY[keyof typeof DIFFICULTY];

export const DIFFICULTY_LABELS = {
  [DIFFICULTY.VERY_EASY]: 'Beginner',
  [DIFFICULTY.EASY]: 'Easy',
  [DIFFICULTY.MEDIUM]: 'Medium',
  [DIFFICULTY.HARD]: 'Hard',
  [DIFFICULTY.VERY_HARD]: 'Expert',
} as const;

// =============================================================================
// AI/LLM SETTINGS
// =============================================================================

export const WEBLLM = {
  MODEL_NAME: 'Llama-3.2-1B-Instruct-q4f16_1-MLC',
  MODEL_SIZE: 600, // MB
  MAX_TOKENS: {
    HINT: 50,
    RIDDLE: 80,
    VALIDATION: 5,
  },
  TEMPERATURE: {
    HINT: 0.7,
    RIDDLE: 0.8,
    VALIDATION: 0.1,
  },
  INFERENCE_TIMEOUT: 10000, // 10 seconds
} as const;

// =============================================================================
// PERFORMANCE TARGETS
// =============================================================================

export const PERFORMANCE = {
  INITIAL_LOAD_TARGET: 3000, // 3 seconds
  GAME_ACTION_TARGET: 200, // 200ms
  REALTIME_LATENCY_TARGET: 500, // 500ms
} as const;

// =============================================================================
// USER PREFERENCES
// =============================================================================

export const USER_PREFS = {
  ANIMATION_SPEED: {
    SLOW: 0.5,
    NORMAL: 1,
    FAST: 1.5,
    INSTANT: 0,
  },
  SOUND_ENABLED: true,
  HAPTIC_ENABLED: true,
} as const;

// =============================================================================
// VALIDATION RULES
// =============================================================================

export const VALIDATION = {
  USERNAME: {
    MIN_LENGTH: 3,
    MAX_LENGTH: 20,
    PATTERN: /^[a-zA-Z0-9_-]+$/,
  },
  DISPLAY_NAME: {
    MIN_LENGTH: 1,
    MAX_LENGTH: 50,
  },
  WORD_LIST_NAME: {
    MIN_LENGTH: 3,
    MAX_LENGTH: 100,
  },
  MAX_LEVENSHTEIN_DISTANCE: 1, // for lenient spelling
} as const;

// =============================================================================
// UI CONSTANTS
// =============================================================================

export const UI = {
  BREAKPOINTS: {
    MOBILE: 768,
    TABLET: 1024,
    DESKTOP: 1440,
  },
  TOAST_DURATION: 3000, // 3 seconds
  MODAL_ANIMATION_DURATION: 300, // 300ms
  DEBOUNCE_DELAY: 300, // 300ms for input debouncing
} as const;

// =============================================================================
// API ENDPOINTS
// =============================================================================

export const API_ENDPOINTS = {
  VALIDATE_WORD: '/api/validate-word',
  GENERATE_HINT: '/api/generate-hint',
  VALIDATE_SHLOKA: '/api/validate-shloka',
  SESSIONS: {
    CREATE: '/api/sessions/create',
    JOIN: '/api/sessions/:id/join',
    LEAVE: '/api/sessions/:id/leave',
    UPDATE: '/api/sessions/:id/update',
  },
} as const;

// =============================================================================
// FEATURE FLAGS (for phased rollout)
// =============================================================================

export const FEATURES = {
  ENABLE_AUTH: false, // Phase 3
  ENABLE_DATABASE: false, // Phase 2
  ENABLE_MULTIPLAYER: false, // Phase 4
  ENABLE_WEBLLM: true, // Phase 1
  ENABLE_ALL_GAMES: false, // Phase 4
  ENABLED_GAMES: [GAME_TYPES.RUPAKSHAM], // Phase 1: Only Rupaksham
} as const;

// =============================================================================
// STORAGE KEYS (for local/session storage)
// =============================================================================

export const STORAGE_KEYS = {
  USER_PREFS: 'shabda-mitra:user-prefs',
  GAME_STATE: 'shabda-mitra:game-state',
  LLM_CACHE: 'shabda-mitra:llm-cache',
  AUTH_STATE: 'shabda-mitra:auth',
  STATS: 'shabda-mitra:stats',
} as const;

// =============================================================================
// ERROR MESSAGES
// =============================================================================

export const ERROR_MESSAGES = {
  NETWORK_ERROR: 'Unable to connect. Please check your internet connection.',
  AUTH_REQUIRED: 'Please sign in to continue.',
  SESSION_FULL: 'This game session is full.',
  SESSION_NOT_FOUND: 'Game session not found.',
  INVALID_MOVE: 'Invalid move. Please try again.',
  TIMEOUT: 'Request timed out. Please try again.',
  LLM_LOAD_FAILED: 'Failed to load AI model. Using fallback hints.',
  GENERIC_ERROR: 'Something went wrong. Please try again.',
} as const;

// =============================================================================
// SUCCESS MESSAGES
// =============================================================================

export const SUCCESS_MESSAGES = {
  GAME_WON: 'Congratulations! You won!',
  WORD_GUESSED: 'Correct! Well done!',
  SESSION_CREATED: 'Game session created successfully.',
  SESSION_JOINED: 'Joined game successfully.',
  PROFILE_UPDATED: 'Profile updated successfully.',
} as const;

// =============================================================================
// ANALYTICS EVENTS (for future)
// =============================================================================

export const ANALYTICS_EVENTS = {
  GAME_STARTED: 'game_started',
  GAME_COMPLETED: 'game_completed',
  GAME_ABANDONED: 'game_abandoned',
  WORD_GUESSED: 'word_guessed',
  HINT_REQUESTED: 'hint_requested',
  SESSION_CREATED: 'session_created',
  SESSION_JOINED: 'session_joined',
  ERROR_OCCURRED: 'error_occurred',
} as const;
