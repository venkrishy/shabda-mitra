-- Shabda Mitra Database Schema
-- All tables prefixed with sm_ for namespace isolation
-- Row Level Security (RLS) enabled on all tables

-- =============================================================================
-- USER PROFILES
-- =============================================================================

CREATE TABLE sm_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS Policies
ALTER TABLE sm_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public profiles are viewable by everyone"
  ON sm_profiles FOR SELECT
  USING (true);

CREATE POLICY "Users can update own profile"
  ON sm_profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON sm_profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- =============================================================================
-- GAME SESSIONS
-- =============================================================================

CREATE TABLE sm_game_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  game_type TEXT NOT NULL CHECK (game_type IN ('rupaksham', 'antyakshari', 'riddle', 'verse')),
  created_by UUID REFERENCES auth.users(id),
  status TEXT NOT NULL CHECK (status IN ('waiting', 'active', 'completed', 'abandoned')),
  settings JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

CREATE INDEX idx_sm_game_sessions_created_by ON sm_game_sessions(created_by);
CREATE INDEX idx_sm_game_sessions_status ON sm_game_sessions(status);

-- RLS Policies
ALTER TABLE sm_game_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Active sessions are visible to all authenticated users"
  ON sm_game_sessions FOR SELECT
  USING (status IN ('waiting', 'active') OR created_by = auth.uid());

CREATE POLICY "Authenticated users can create sessions"
  ON sm_game_sessions FOR INSERT
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Creator can update own session"
  ON sm_game_sessions FOR UPDATE
  USING (auth.uid() = created_by);

-- =============================================================================
-- SESSION PLAYERS
-- =============================================================================

CREATE TABLE sm_session_players (
  session_id UUID REFERENCES sm_game_sessions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  joined_at TIMESTAMPTZ DEFAULT NOW(),
  turn_order INTEGER,
  is_active BOOLEAN DEFAULT true,
  PRIMARY KEY (session_id, user_id)
);

CREATE INDEX idx_sm_session_players_user_id ON sm_session_players(user_id);

-- RLS Policies
ALTER TABLE sm_session_players ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Session participants can view players"
  ON sm_session_players FOR SELECT
  USING (
    session_id IN (
      SELECT session_id FROM sm_session_players WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Users can join sessions"
  ON sm_session_players FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- =============================================================================
-- GAME STATE
-- =============================================================================

CREATE TABLE sm_game_states (
  session_id UUID PRIMARY KEY REFERENCES sm_game_sessions(id) ON DELETE CASCADE,
  current_turn_user_id UUID REFERENCES auth.users(id),
  state JSONB NOT NULL DEFAULT '{}',
  turn_number INTEGER DEFAULT 1,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS Policies
ALTER TABLE sm_game_states ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Session participants can view game state"
  ON sm_game_states FOR SELECT
  USING (
    session_id IN (
      SELECT session_id FROM sm_session_players WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Session participants can update game state"
  ON sm_game_states FOR UPDATE
  USING (
    session_id IN (
      SELECT session_id FROM sm_session_players WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Authenticated users can insert game state"
  ON sm_game_states FOR INSERT
  WITH CHECK (
    session_id IN (
      SELECT session_id FROM sm_session_players WHERE user_id = auth.uid()
    )
  );

-- =============================================================================
-- GAME MOVES/ACTIONS LOG
-- =============================================================================

CREATE TABLE sm_game_moves (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sm_game_sessions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id),
  move_type TEXT NOT NULL,
  move_data JSONB NOT NULL,
  is_valid BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sm_game_moves_session_id ON sm_game_moves(session_id);
CREATE INDEX idx_sm_game_moves_user_id ON sm_game_moves(user_id);
CREATE INDEX idx_sm_game_moves_created_at ON sm_game_moves(created_at DESC);

-- RLS Policies
ALTER TABLE sm_game_moves ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Session participants can view moves"
  ON sm_game_moves FOR SELECT
  USING (
    session_id IN (
      SELECT session_id FROM sm_session_players WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "Session participants can insert moves"
  ON sm_game_moves FOR INSERT
  WITH CHECK (
    auth.uid() = user_id AND
    session_id IN (
      SELECT session_id FROM sm_session_players WHERE user_id = auth.uid()
    )
  );

-- =============================================================================
-- RUPAKSHAM GAME - WORD LISTS
-- =============================================================================

CREATE TABLE sm_rupaksham_word_lists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT,
  created_by UUID REFERENCES auth.users(id),
  is_public BOOLEAN DEFAULT false,
  difficulty INTEGER DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 5),
  words JSONB NOT NULL, -- [{word, hint, devanagari, meaning}]
  word_count INTEGER GENERATED ALWAYS AS (jsonb_array_length(words)) STORED,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sm_rupaksham_word_lists_public ON sm_rupaksham_word_lists(is_public) WHERE is_public = true;
CREATE INDEX idx_sm_rupaksham_word_lists_difficulty ON sm_rupaksham_word_lists(difficulty);

-- RLS Policies
ALTER TABLE sm_rupaksham_word_lists ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public word lists are viewable by everyone"
  ON sm_rupaksham_word_lists FOR SELECT
  USING (is_public = true OR created_by = auth.uid());

CREATE POLICY "Authenticated users can create word lists"
  ON sm_rupaksham_word_lists FOR INSERT
  WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Users can update own word lists"
  ON sm_rupaksham_word_lists FOR UPDATE
  USING (auth.uid() = created_by);

CREATE POLICY "Users can delete own word lists"
  ON sm_rupaksham_word_lists FOR DELETE
  USING (auth.uid() = created_by);

-- =============================================================================
-- VERSE GAME - SHLOKA DATABASE
-- =============================================================================

CREATE TABLE sm_verse_shlokas (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  sanskrit_text TEXT NOT NULL,
  transliteration TEXT NOT NULL,
  meaning TEXT,
  lines JSONB NOT NULL, -- array of line objects with sanskrit, transliteration, devanagari
  line_count INTEGER GENERATED ALWAYS AS (jsonb_array_length(lines)) STORED,
  difficulty INTEGER DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 5),
  source TEXT,
  tags TEXT[] DEFAULT '{}',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sm_verse_shlokas_difficulty ON sm_verse_shlokas(difficulty);
CREATE INDEX idx_sm_verse_shlokas_active ON sm_verse_shlokas(is_active) WHERE is_active = true;
CREATE INDEX idx_sm_verse_shlokas_tags ON sm_verse_shlokas USING GIN(tags);

-- RLS Policies
ALTER TABLE sm_verse_shlokas ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Active shlokas are viewable by everyone"
  ON sm_verse_shlokas FOR SELECT
  USING (is_active = true);

-- =============================================================================
-- RIDDLE GAME - RIDDLE DATABASE
-- =============================================================================

CREATE TABLE sm_riddle_riddles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  riddle_type TEXT NOT NULL CHECK (riddle_type IN ('text', 'image')),
  riddle_text TEXT,
  image_url TEXT,
  answer TEXT NOT NULL,
  answer_devanagari TEXT NOT NULL,
  meaning TEXT NOT NULL,
  difficulty INTEGER DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 5),
  hints JSONB DEFAULT '[]', -- array of progressive hints
  category TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT check_riddle_content CHECK (
    (riddle_type = 'text' AND riddle_text IS NOT NULL) OR
    (riddle_type = 'image' AND image_url IS NOT NULL)
  )
);

CREATE INDEX idx_sm_riddle_riddles_difficulty ON sm_riddle_riddles(difficulty);
CREATE INDEX idx_sm_riddle_riddles_active ON sm_riddle_riddles(is_active) WHERE is_active = true;
CREATE INDEX idx_sm_riddle_riddles_category ON sm_riddle_riddles(category);

-- RLS Policies
ALTER TABLE sm_riddle_riddles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Active riddles are viewable by everyone"
  ON sm_riddle_riddles FOR SELECT
  USING (is_active = true);

-- =============================================================================
-- ANTYAKSHARI GAME - WORD DICTIONARY
-- =============================================================================

CREATE TABLE sm_antyakshari_words (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  word TEXT UNIQUE NOT NULL,
  word_normalized TEXT NOT NULL, -- normalized for matching
  devanagari TEXT NOT NULL,
  meaning TEXT NOT NULL,
  category TEXT,
  first_sound TEXT NOT NULL, -- first syllable for matching
  last_sound TEXT NOT NULL, -- last syllable for matching
  difficulty INTEGER DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 5),
  usage_count INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sm_antyakshari_words_normalized ON sm_antyakshari_words(word_normalized);
CREATE INDEX idx_sm_antyakshari_words_first_sound ON sm_antyakshari_words(first_sound);
CREATE INDEX idx_sm_antyakshari_words_last_sound ON sm_antyakshari_words(last_sound);
CREATE INDEX idx_sm_antyakshari_words_category ON sm_antyakshari_words(category);
CREATE INDEX idx_sm_antyakshari_words_active ON sm_antyakshari_words(is_active) WHERE is_active = true;

-- RLS Policies
ALTER TABLE sm_antyakshari_words ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Active words are viewable by everyone"
  ON sm_antyakshari_words FOR SELECT
  USING (is_active = true);

-- =============================================================================
-- USER STATISTICS
-- =============================================================================

CREATE TABLE sm_user_stats (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  games_played INTEGER DEFAULT 0,
  games_won INTEGER DEFAULT 0,
  words_learned INTEGER DEFAULT 0,
  current_streak INTEGER DEFAULT 0,
  best_streak INTEGER DEFAULT 0,
  total_hints_used INTEGER DEFAULT 0,
  stats_by_game JSONB DEFAULT '{}', -- {rupaksham: {...}, antyakshari: {...}}
  last_played_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS Policies
ALTER TABLE sm_user_stats ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own stats"
  ON sm_user_stats FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own stats"
  ON sm_user_stats FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own stats"
  ON sm_user_stats FOR UPDATE
  USING (auth.uid() = user_id);

-- =============================================================================
-- FUNCTIONS AND TRIGGERS
-- =============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply triggers to relevant tables
CREATE TRIGGER update_sm_profiles_updated_at
  BEFORE UPDATE ON sm_profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sm_rupaksham_word_lists_updated_at
  BEFORE UPDATE ON sm_rupaksham_word_lists
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sm_verse_shlokas_updated_at
  BEFORE UPDATE ON sm_verse_shlokas
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sm_riddle_riddles_updated_at
  BEFORE UPDATE ON sm_riddle_riddles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sm_user_stats_updated_at
  BEFORE UPDATE ON sm_user_stats
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sm_game_states_updated_at
  BEFORE UPDATE ON sm_game_states
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
