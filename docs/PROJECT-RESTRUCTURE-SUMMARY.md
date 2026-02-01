# Project Restructure Summary

**Date:** 2026-02-01
**Project:** Shabda Mitra - Sanskrit Learning Games Platform

---

## Overview

This document summarizes the restructuring of the Shabda Mitra project for phased, continuous deployment with proper separation of concerns.

---

## Key Changes

### 1. Database Schema Updates

**File:** `database/schema.sql`

- All tables now prefixed with `sm_` for namespace isolation
- Game-specific prefixes: `sm_rupaksham_`, `sm_antyakshari_`, `sm_riddle_`, `sm_verse_`
- Full Row Level Security (RLS) policies implemented
- Support for both anonymous and authenticated users
- Indexes optimized for query performance
- Triggers for automatic timestamp updates

**Key Tables:**
- `sm_profiles` - User profiles
- `sm_game_sessions` - Game sessions
- `sm_session_players` - Multiplayer participants
- `sm_game_states` - Current game state
- `sm_game_moves` - Move history
- `sm_rupaksham_word_lists` - Word lists for Rupaksham
- `sm_verse_shlokas` - Shloka database
- `sm_riddle_riddles` - Riddle database
- `sm_antyakshari_words` - Word dictionary
- `sm_user_stats` - User statistics

### 2. Configuration Externalization

**File:** `config/constants.ts`

All constants extracted from PRD into a single TypeScript constants file:

- Game types and metadata
- Game-specific settings (word length, attempts, timers)
- Session states and timeouts
- Difficulty levels
- AI/LLM configuration
- Performance targets
- Validation rules
- UI constants (breakpoints, animation durations)
- API endpoints
- Feature flags for phased rollout
- Storage keys
- Error and success messages
- Analytics events

**Benefits:**
- Easy configuration management
- Type safety with TypeScript
- Single source of truth
- Feature flags for phase control

### 3. CSS Separation

**Files:**
- `src/styles/theme.css` - Design system (colors, typography, spacing)
- `src/styles/animations.css` - All animations (flip, shake, pulse, etc.)
- `src/styles/components.css` - Component styles (buttons, inputs, tiles, cards)

**Design System:** Manuscript Modernism
- Color palette inspired by Sanskrit palm-leaf manuscripts
- Typography: Playfair Display, DM Sans, Noto Sans Devanagari
- Responsive design with mobile-first approach
- Dark mode support via CSS custom properties
- Accessibility features (reduced motion, WCAG AA compliance)

### 4. Phased Documentation

**Directory:** `docs/phases/`

Four comprehensive phase documents created:

1. **PHASE-1-RUPAKSHAM-SOLO.md**
   - Solo Rupaksham game
   - No auth, no database, no multiplayer
   - LocalStorage only
   - WebLLM hints
   - Target: 2-3 weeks

2. **PHASE-2-DATABASE.md**
   - Supabase PostgreSQL integration
   - Anonymous sessions
   - Server-side data storage
   - Migration from localStorage
   - Target: 1-2 weeks

3. **PHASE-3-AUTHENTICATION.md**
   - Google OAuth via Supabase Auth
   - User profiles
   - Account linking
   - Cross-device sync
   - Target: 1-2 weeks

4. **PHASE-4-MULTIPLAYER-ALL-GAMES.md**
   - Supabase Realtime for multiplayer
   - All 4 games (Rupaksham, Antyakshari, Riddle, Verse)
   - Session management
   - Leaderboards
   - Target: 3-4 weeks

### 5. JIRA-Ready User Stories

**File:** `jira/stories.md`

68 user stories across 4 epics:

- **Phase 1:** 25 stories, 55 story points
- **Phase 2:** 9 stories, 34 story points
- **Phase 3:** 10 stories, 34 story points
- **Phase 4:** 24 stories, 89 story points

**Total:** 212 story points, estimated 8-12 weeks

Each story includes:
- Clear title and description
- Acceptance criteria
- Story point estimate
- Dependencies
- Technical notes
- File references

**Story Format:**
```
### SM-XXX: Story Title

**Story:** As a [role], I want [feature] so that [benefit].

**Acceptance Criteria:**
- Criteria 1
- Criteria 2
- ...

**Story Points:** X

**Dependencies:** SM-YYY

**Files/Components:** Relevant files
```

### 6. GitHub Workflow Updates

**File:** `.github/workflows/deploy.yml`

Updated for Shabda Mitra continuous deployment:

- Separate test and deploy jobs
- Lint, unit tests, type checking before deploy
- Environment variables for phase control
- Deploy to Cloudflare Pages (project: shabda-mitra)
- Cache purging support
- Automated GitHub releases
- PR preview deployments with comments

**Environment Variables:**
- `VITE_SUPABASE_URL` - Supabase project URL
- `VITE_SUPABASE_ANON_KEY` - Public anon key
- `VITE_PHASE` - Current phase (1-4)
- `VITE_ENABLE_AUTH` - Auth feature flag
- `VITE_ENABLE_DB` - Database feature flag
- `VITE_ENABLE_MULTIPLAYER` - Multiplayer feature flag

**Secrets Required:**
- `CLOUDFLARE_PAGES_API_TOKEN`
- `CLOUDFLARE_ACCOUNT_ID`
- `CLOUDFLARE_ZONE_ID` (optional, for cache purge)
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

**Variables:**
- `VITE_PHASE` (default: 1)
- `VITE_ENABLE_AUTH` (default: false)
- `VITE_ENABLE_DB` (default: false)
- `VITE_ENABLE_MULTIPLAYER` (default: false)
- `ENABLE_CACHE_PURGE` (default: false)

---

## File Structure

```
shabda-mitra/
├── .github/
│   └── workflows/
│       └── deploy.yml                 # Updated CD workflow
├── config/
│   └── constants.ts                   # All configuration constants
├── database/
│   ├── schema.sql                     # Full database schema (sm_ prefixed)
│   ├── seed_wordlists.sql            # Word list seeding (future)
│   ├── seed_riddles.sql              # Riddle seeding (future)
│   ├── seed_shlokas.sql              # Shloka seeding (future)
│   └── seed_antyakshari.sql          # Word dictionary seeding (future)
├── docs/
│   └── phases/
│       ├── PHASE-1-RUPAKSHAM-SOLO.md
│       ├── PHASE-2-DATABASE.md
│       ├── PHASE-3-AUTHENTICATION.md
│       └── PHASE-4-MULTIPLAYER-ALL-GAMES.md
├── jira/
│   └── stories.md                     # 68 JIRA-ready user stories
├── src/
│   └── styles/
│       ├── theme.css                  # Design system
│       ├── animations.css             # All animations
│       └── components.css             # Component styles
└── PRD.md                             # Original PRD (reference)
```

---

## Phased Rollout Strategy

### Phase 1: Foundation (Week 1-4)
- **Goal:** Playable Rupaksham game
- **Features:** Solo gameplay, WebLLM hints, localStorage
- **No Backend:** Fully client-side
- **Deliverable:** Demo-ready prototype

### Phase 2: Database (Week 5-6)
- **Goal:** Server-side data persistence
- **Features:** Supabase integration, anonymous sessions
- **Migration:** localStorage → database
- **Deliverable:** Scalable data layer

### Phase 3: Authentication (Week 7-8)
- **Goal:** User accounts
- **Features:** Google OAuth, profiles, cross-device sync
- **Migration:** Anonymous → authenticated
- **Deliverable:** Persistent user progress

### Phase 4: Full Platform (Week 9-14)
- **Goal:** Complete vision
- **Features:** Multiplayer, all 4 games, leaderboards
- **Scale:** Real-time multiplayer
- **Deliverable:** Production-ready platform

---

## Feature Flags

Feature flags in `config/constants.ts` control which features are enabled:

```typescript
export const FEATURES = {
  ENABLE_AUTH: false,              // Phase 3
  ENABLE_DATABASE: false,          // Phase 2
  ENABLE_MULTIPLAYER: false,       // Phase 4
  ENABLE_WEBLLM: true,            // Phase 1
  ENABLE_ALL_GAMES: false,        // Phase 4
  ENABLED_GAMES: [GAME_TYPES.RUPAKSHAM], // Phase 1
};
```

Environment variables override these defaults.

---

## Continuous Deployment

### Workflow

1. Developer commits to feature branch
2. PR created → tests run, preview deployed
3. PR approved and merged to main
4. Main branch → tests run
5. Tests pass → production build
6. Deploy to Cloudflare Pages
7. Cache purge (if enabled)
8. GitHub release created
9. Deployment URL shared

### Deployment URLs

- **Production:** `https://shabda-mitra.pages.dev` (or custom domain)
- **Preview:** `https://[commit-hash].shabda-mitra.pages.dev`

---

## Database Migration Strategy

### Phase 1 → Phase 2
- Detect localStorage data
- Prompt user for migration
- Create anonymous session
- Migrate game state and stats
- Clear localStorage
- Store session token

### Phase 2 → Phase 3
- Detect existing anonymous session
- On login, prompt to link data
- Associate sessions with user_id
- Merge stats
- Clear session token
- Redirect to dashboard

### Phase 3 → Phase 4
- Extend tables with multiplayer fields
- Add session_players table
- Update RLS policies
- No data migration needed

---

## Testing Strategy

### Unit Tests (Vitest)
- Game logic validation
- Word matching algorithms
- Storage utilities
- State management

### Integration Tests (Vitest + Testing Library)
- Complete game flows
- Database operations
- Auth flows
- Stats tracking

### E2E Tests (Playwright)
- Full user journeys
- Multiplayer scenarios
- Cross-browser testing
- Mobile responsive testing

---

## Next Steps

1. **Review and Approve:** Review all documents and stories
2. **Create Beads Issues:** Import JIRA stories into beads
3. **Initialize Project:** Set up React + Vite project (SM-001)
4. **Start Phase 1:** Begin implementing Rupaksham solo game
5. **Continuous Deploy:** Set up Cloudflare Pages project
6. **Iterate:** Complete Phase 1, then move to Phase 2

---

## Success Metrics

### Phase 1
- [ ] Playable Rupaksham game
- [ ] WebLLM hints working
- [ ] Stats tracking functional
- [ ] Mobile responsive
- [ ] Deployed to Cloudflare Pages

### Phase 2
- [ ] Database schema deployed
- [ ] Anonymous sessions working
- [ ] Data migration from localStorage
- [ ] Server-side persistence

### Phase 3
- [ ] Google OAuth working
- [ ] User profiles functional
- [ ] Account linking successful
- [ ] Cross-device sync working

### Phase 4
- [ ] All 4 games playable
- [ ] Multiplayer working smoothly
- [ ] Realtime updates < 500ms
- [ ] Leaderboards functional

---

## Resources

### Documentation
- [Phase 1 Plan](phases/PHASE-1-RUPAKSHAM-SOLO.md)
- [Phase 2 Plan](phases/PHASE-2-DATABASE.md)
- [Phase 3 Plan](phases/PHASE-3-AUTHENTICATION.md)
- [Phase 4 Plan](phases/PHASE-4-MULTIPLAYER-ALL-GAMES.md)
- [JIRA Stories](../jira/stories.md)

### Configuration
- [Database Schema](../database/schema.sql)
- [Constants](../config/constants.ts)
- [Theme CSS](../src/styles/theme.css)
- [Animations](../src/styles/animations.css)
- [Components](../src/styles/components.css)

### CI/CD
- [Deploy Workflow](../.github/workflows/deploy.yml)

---

**Document Status:** Complete
**Ready for:** Implementation
**Next Action:** Review and approve, then begin SM-001
