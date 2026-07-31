-- Stream Básquet — Initial Schema
-- Migration V1: Core domain tables, RLS, indexes
-- Applied: 2026-07-30

-- ============================================================
-- EXTENSIONS
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- ENUMS
-- ============================================================
CREATE TYPE match_status AS ENUM (
  'draft', 'scheduled', 'postponed', 'cancelled', 'in_progress', 'completed'
);

CREATE TYPE season_status AS ENUM (
  'draft', 'active', 'completed', 'archived'
);

CREATE TYPE roster_status AS ENUM (
  'draft', 'active', 'closed', 'archived'
);

CREATE TYPE roster_membership_status AS ENUM (
  'active', 'released', 'transferred'
);

CREATE TYPE roster_role AS ENUM (
  'player', 'captain', 'assistant'
);

CREATE TYPE convocation_status AS ENUM (
  'draft', 'confirmed', 'locked'
);

CREATE TYPE player_status AS ENUM (
  'activo', 'lesionado', 'suspendido', 'inactivo'
);

CREATE TYPE player_position AS ENUM (
  'base', 'escolta', 'alero', 'ala_pivot', 'pivot', 'unknown'
);

CREATE TYPE dominant_hand AS ENUM (
  'right', 'left', 'ambidextrous'
);

CREATE TYPE control_table_status AS ENUM (
  'ready', 'running', 'paused', 'period_ended', 'finished'
);

CREATE TYPE game_clock_status AS ENUM (
  'ready', 'running', 'paused', 'ended', 'finished'
);

CREATE TYPE possession_side AS ENUM (
  'none', 'home', 'away'
);

CREATE TYPE match_event_type AS ENUM (
  'session_created', 'clock_started', 'clock_paused', 'clock_resumed',
  'score_added', 'score_corrected', 'team_foul_added', 'team_foul_corrected',
  'timeout_used', 'possession_changed', 'period_started', 'period_ended',
  'period_advanced', 'clock_reset', 'event_undone', 'match_finished'
);

CREATE TYPE public_match_event_type AS ENUM (
  'match_started', 'clock_started', 'clock_paused', 'score_changed',
  'team_foul_changed', 'timeout_used', 'possession_changed',
  'period_started', 'period_ended', 'match_finished',
  'correction', 'event_reverted'
);

CREATE TYPE public_match_event_status AS ENUM (
  'pending', 'published', 'corrected', 'reverted'
);

CREATE TYPE remote_sync_status AS ENUM (
  'idle', 'connecting', 'syncing', 'synchronized', 'offline',
  'retry_scheduled', 'conflict', 'sequence_gap', 'finished', 'error'
);

CREATE TYPE sync_operation_status AS ENUM (
  'pending', 'sending', 'succeeded', 'failed', 'retry_scheduled'
);

CREATE TYPE sync_payload_type AS ENUM (
  'snapshot', 'event'
);

CREATE TYPE remote_connection_state AS ENUM (
  'online', 'offline', 'degraded'
);

CREATE TYPE sync_conflict_type AS ENUM (
  'sequence_mismatch', 'event_identity_mismatch', 'checksum_mismatch',
  'remote_closed', 'incompatible_history', 'match_mismatch'
);

CREATE TYPE sync_failure_type AS ENUM (
  'transient', 'permanent', 'timeout', 'conflict',
  'unsupported_version', 'remote_closed', 'sequence_gap'
);

-- ============================================================
-- CORE TABLES (Multi-tenant)
-- ============================================================

CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  logo_url TEXT,
  primary_color TEXT,
  secondary_color TEXT,
  website TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE organization_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  setting_key TEXT NOT NULL,
  setting_value JSONB NOT NULL DEFAULT '{}',
  UNIQUE(organization_id, setting_key)
);

CREATE TABLE roles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  is_system BOOLEAN NOT NULL DEFAULT false,
  UNIQUE(organization_id, name)
);

CREATE TABLE permissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  resource TEXT NOT NULL,
  action TEXT NOT NULL,
  UNIQUE(role_id, resource, action)
);

CREATE TABLE memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL,
  role_id UUID NOT NULL REFERENCES roles(id),
  is_active BOOLEAN NOT NULL DEFAULT true,
  invited_at TIMESTAMPTZ,
  joined_at TIMESTAMPTZ,
  left_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(organization_id, user_id)
);

-- ============================================================
-- CLUBS
-- ============================================================

CREATE TABLE clubs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  short_name TEXT,
  logo_url TEXT,
  city TEXT,
  country TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_clubs_organization ON clubs(organization_id);

CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  club_id UUID NOT NULL REFERENCES clubs(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  gender TEXT,
  age_min INTEGER,
  age_max INTEGER,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_categories_club ON categories(club_id);

-- ============================================================
-- TEAMS
-- ============================================================

CREATE TABLE teams (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  club_id UUID REFERENCES clubs(id),
  category_id UUID REFERENCES categories(id),
  name TEXT NOT NULL,
  short_name TEXT,
  logo_url TEXT,
  branch TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_teams_organization ON teams(organization_id);
CREATE INDEX idx_teams_club ON teams(club_id);

-- ============================================================
-- PERSONS & PLAYERS
-- ============================================================

CREATE TABLE persons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  birth_date DATE,
  document TEXT,
  nationality TEXT,
  gender TEXT,
  photo_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_persons_organization ON persons(organization_id);

CREATE TABLE players (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  person_id UUID NOT NULL REFERENCES persons(id),
  number INTEGER,
  position player_position,
  height DECIMAL(5,2),
  weight DECIMAL(5,2),
  dominant_hand dominant_hand,
  sports_license TEXT,
  medical_clearance TIMESTAMPTZ,
  status player_status NOT NULL DEFAULT 'activo',
  team_id UUID REFERENCES teams(id),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_players_organization ON players(organization_id);
CREATE INDEX idx_players_person ON players(person_id);

-- ============================================================
-- SEASONS & COMPETITIONS
-- ============================================================

CREATE TABLE competitions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_competitions_organization ON competitions(organization_id);

CREATE TABLE seasons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  competition_id UUID REFERENCES competitions(id),
  name TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status season_status NOT NULL DEFAULT 'draft',
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT valid_date_range CHECK (start_date < end_date)
);

CREATE INDEX idx_seasons_organization ON seasons(organization_id);
CREATE INDEX idx_seasons_competition ON seasons(competition_id);

-- ============================================================
-- ROSTERS
-- ============================================================

CREATE TABLE rosters (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  team_id UUID NOT NULL REFERENCES teams(id),
  season_id UUID NOT NULL REFERENCES seasons(id),
  name TEXT NOT NULL,
  status roster_status NOT NULL DEFAULT 'draft',
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(team_id, season_id, is_active)
);

CREATE INDEX idx_rosters_team ON rosters(team_id);
CREATE INDEX idx_rosters_season ON rosters(season_id);

CREATE TABLE roster_memberships (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  roster_id UUID NOT NULL REFERENCES rosters(id),
  player_id UUID NOT NULL REFERENCES players(id),
  shirt_number INTEGER,
  role roster_role NOT NULL DEFAULT 'player',
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  left_at TIMESTAMPTZ,
  status roster_membership_status NOT NULL DEFAULT 'active',
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(roster_id, player_id, left_at)
);

CREATE INDEX idx_roster_memberships_roster ON roster_memberships(roster_id);
CREATE INDEX idx_roster_memberships_player ON roster_memberships(player_id);

-- ============================================================
-- MATCHES
-- ============================================================

CREATE TABLE matches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  season_id UUID NOT NULL REFERENCES seasons(id),
  home_team_id UUID NOT NULL REFERENCES teams(id),
  away_team_id UUID NOT NULL REFERENCES teams(id),
  scheduled_at TIMESTAMPTZ NOT NULL,
  venue TEXT,
  status match_status NOT NULL DEFAULT 'draft',
  round INTEGER,
  match_number INTEGER,
  notes TEXT,
  cancelled_at TIMESTAMPTZ,
  cancellation_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT different_teams CHECK (home_team_id <> away_team_id)
);

CREATE INDEX idx_matches_season ON matches(season_id);
CREATE INDEX idx_matches_home_team ON matches(home_team_id);
CREATE INDEX idx_matches_away_team ON matches(away_team_id);
CREATE INDEX idx_matches_status ON matches(status);
CREATE INDEX idx_matches_scheduled ON matches(scheduled_at);

-- ============================================================
-- CONVOCATIONS
-- ============================================================

CREATE TABLE convocations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id),
  roster_id UUID NOT NULL REFERENCES rosters(id),
  team_id UUID NOT NULL REFERENCES teams(id),
  status convocation_status NOT NULL DEFAULT 'draft',
  confirmed_at TIMESTAMPTZ,
  locked_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(match_id, roster_id)
);

CREATE INDEX idx_convocations_match ON convocations(match_id);
CREATE INDEX idx_convocations_roster ON convocations(roster_id);

CREATE TABLE convocation_players (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  convocation_id UUID NOT NULL REFERENCES convocations(id) ON DELETE CASCADE,
  membership_id UUID NOT NULL REFERENCES roster_memberships(id),
  player_id UUID NOT NULL REFERENCES players(id),
  shirt_number INTEGER,
  selected BOOLEAN NOT NULL DEFAULT true,
  is_captain BOOLEAN NOT NULL DEFAULT false,
  UNIQUE(convocation_id, membership_id)
);

CREATE INDEX idx_convocation_players_convocation ON convocation_players(convocation_id);

-- ============================================================
-- CONTROL TABLE
-- ============================================================

CREATE TABLE control_table_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id) UNIQUE,
  status control_table_status NOT NULL DEFAULT 'ready',
  clock_status game_clock_status NOT NULL DEFAULT 'ready',
  clock_elapsed INTEGER NOT NULL DEFAULT 0,
  period INTEGER NOT NULL DEFAULT 1,
  possession possession_side NOT NULL DEFAULT 'none',
  home_team_id UUID NOT NULL,
  away_team_id UUID NOT NULL,
  home_score INTEGER NOT NULL DEFAULT 0,
  away_score INTEGER NOT NULL DEFAULT 0,
  home_fouls INTEGER NOT NULL DEFAULT 0,
  away_fouls INTEGER NOT NULL DEFAULT 0,
  home_timeouts INTEGER NOT NULL DEFAULT 3,
  away_timeouts INTEGER NOT NULL DEFAULT 3,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_ct_sessions_match ON control_table_sessions(match_id);

CREATE TABLE control_table_players (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  session_id UUID NOT NULL REFERENCES control_table_sessions(id) ON DELETE CASCADE,
  team_id UUID NOT NULL,
  player_id UUID NOT NULL,
  person_id UUID,
  display_name_snapshot TEXT NOT NULL,
  jersey_number_snapshot INTEGER,
  is_captain BOOLEAN NOT NULL DEFAULT false,
  UNIQUE(session_id, team_id, player_id)
);

CREATE INDEX idx_ct_players_session ON control_table_players(session_id);

-- ============================================================
-- MATCH EVENTS
-- ============================================================

CREATE TABLE match_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  session_id UUID NOT NULL REFERENCES control_table_sessions(id),
  sequence INTEGER NOT NULL,
  event_type match_event_type NOT NULL,
  period INTEGER NOT NULL,
  clock_remaining INTEGER NOT NULL,
  team_id UUID,
  player_id UUID,
  value INTEGER,
  payload JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(session_id, sequence)
);

CREATE INDEX idx_match_events_session ON match_events(session_id);

-- ============================================================
-- PUBLIC MATCH EVENTS & SNAPSHOTS
-- ============================================================

CREATE TABLE public_match_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id) UNIQUE,
  home_team_name TEXT NOT NULL,
  away_team_name TEXT NOT NULL,
  home_score INTEGER NOT NULL DEFAULT 0,
  away_score INTEGER NOT NULL DEFAULT 0,
  period INTEGER NOT NULL DEFAULT 1,
  clock_remaining INTEGER NOT NULL DEFAULT 0,
  clock_status game_clock_status NOT NULL DEFAULT 'ready',
  possession possession_side NOT NULL DEFAULT 'none',
  status TEXT NOT NULL DEFAULT 'scheduled',
  source_sequence INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_public_snapshots_match ON public_match_snapshots(match_id);

CREATE TABLE public_match_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id),
  source_event_id UUID NOT NULL,
  source_sequence INTEGER NOT NULL,
  public_sequence INTEGER NOT NULL,
  event_type public_match_event_type NOT NULL,
  team_id UUID,
  player_id UUID,
  value INTEGER,
  period INTEGER NOT NULL,
  clock_remaining INTEGER NOT NULL,
  status public_match_event_status NOT NULL DEFAULT 'published',
  payload JSONB DEFAULT '{}',
  occurred_at TIMESTAMPTZ NOT NULL,
  UNIQUE(match_id, public_sequence),
  UNIQUE(match_id, source_event_id)
);

CREATE INDEX idx_public_events_match ON public_match_events(match_id);
CREATE INDEX idx_public_events_sequence ON public_match_events(match_id, public_sequence);

-- ============================================================
-- SYNC & OFFLINE
-- ============================================================

CREATE TABLE sync_outbox (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id),
  envelope_id TEXT NOT NULL UNIQUE,
  source_device_id TEXT NOT NULL,
  schema_version INTEGER NOT NULL DEFAULT 1,
  payload_type sync_payload_type NOT NULL,
  source_sequence INTEGER NOT NULL,
  source_event_id UUID,
  payload JSONB NOT NULL,
  checksum TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  status sync_operation_status NOT NULL DEFAULT 'pending',
  attempts INTEGER NOT NULL DEFAULT 0,
  last_error TEXT,
  last_attempt_at TIMESTAMPTZ,
  next_retry_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_sync_outbox_match ON sync_outbox(match_id);
CREATE INDEX idx_sync_outbox_status ON sync_outbox(status);
CREATE INDEX idx_sync_outbox_retry ON sync_outbox(next_retry_at);

CREATE TABLE sync_conflicts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id),
  conflict_type sync_conflict_type NOT NULL,
  local_sequence INTEGER,
  remote_sequence INTEGER,
  local_checksum TEXT,
  remote_checksum TEXT,
  details JSONB DEFAULT '{}',
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ
);

CREATE INDEX idx_sync_conflicts_match ON sync_conflicts(match_id);

CREATE TABLE remote_sync_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  match_id UUID NOT NULL REFERENCES matches(id),
  status remote_sync_status NOT NULL DEFAULT 'idle',
  cursor_last_sequence INTEGER DEFAULT 0,
  cursor_version INTEGER DEFAULT 0,
  last_error TEXT,
  connected_at TIMESTAMPTZ,
  disconnected_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_remote_sync_sessions_match ON remote_sync_sessions(match_id);

-- ============================================================
-- AUDIT LOG
-- ============================================================

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  user_id UUID,
  action TEXT NOT NULL,
  resource_type TEXT NOT NULL,
  resource_id TEXT,
  details JSONB DEFAULT '{}',
  ip_address TEXT,
  user_agent TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_logs_organization ON audit_logs(organization_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at);

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================

-- Enable RLS on all tenant-isolated tables
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE organization_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE clubs ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE persons ENABLE ROW LEVEL SECURITY;
ALTER TABLE players ENABLE ROW LEVEL SECURITY;
ALTER TABLE competitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE seasons ENABLE ROW LEVEL SECURITY;
ALTER TABLE rosters ENABLE ROW LEVEL SECURITY;
ALTER TABLE roster_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE convocations ENABLE ROW LEVEL SECURITY;
ALTER TABLE convocation_players ENABLE ROW LEVEL SECURITY;
ALTER TABLE control_table_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE control_table_players ENABLE ROW LEVEL SECURITY;
ALTER TABLE match_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public_match_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public_match_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE sync_outbox ENABLE ROW LEVEL SECURITY;
ALTER TABLE sync_conflicts ENABLE ROW LEVEL SECURITY;
ALTER TABLE remote_sync_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- Organization-level policies: users see only their organization's data
-- These policies assume a `auth.uid()` function and a `auth.has_organization_access(org_id)` helper.

CREATE POLICY org_isolation_select ON organizations
  FOR SELECT USING (
    id IN (
      SELECT organization_id FROM memberships
      WHERE user_id = auth.uid() AND is_active = true
    )
  );

-- Tenant isolation helper function
-- SECURITY DEFINER so it can read memberships without RLS recursion:
-- the memberships table itself has RLS policies that call this function.
CREATE OR REPLACE FUNCTION auth.current_user_org_ids()
RETURNS SETOF UUID
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public, auth
AS $$
  SELECT organization_id FROM memberships
  WHERE user_id = auth.uid() AND is_active = true;
$$;

-- Apply tenant isolation policies to all entity tables.
-- audit_logs is handled separately below (append-only).
DO $$
DECLARE
  tables TEXT[] := ARRAY[
    'organization_settings', 'roles', 'permissions', 'memberships',
    'clubs', 'categories', 'teams', 'persons', 'players',
    'competitions', 'seasons', 'rosters', 'roster_memberships',
    'matches', 'convocations', 'convocation_players',
    'control_table_sessions', 'control_table_players', 'match_events',
    'public_match_snapshots', 'public_match_events',
    'sync_outbox', 'sync_conflicts', 'remote_sync_sessions'
  ];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tables
  LOOP
    EXECUTE format(
      'CREATE POLICY tenant_isolation_select ON %I FOR SELECT USING (
        organization_id IN (SELECT auth.current_user_org_ids())
      );', t
    );
    EXECUTE format(
      'CREATE POLICY tenant_isolation_insert ON %I FOR INSERT WITH CHECK (
        organization_id IN (SELECT auth.current_user_org_ids())
      );', t
    );
    EXECUTE format(
      'CREATE POLICY tenant_isolation_update ON %I FOR UPDATE USING (
        organization_id IN (SELECT auth.current_user_org_ids())
      ) WITH CHECK (
        organization_id IN (SELECT auth.current_user_org_ids())
      );', t
    );
    EXECUTE format(
      'CREATE POLICY tenant_isolation_delete ON %I FOR DELETE USING (
        organization_id IN (SELECT auth.current_user_org_ids())
      );', t
    );
  END LOOP;
END;
$$;

-- Public match snapshots and events: readable by anyone (for live scores).
-- INSERT/UPDATE/DELETE remain tenant-isolated via the policies above.
CREATE POLICY public_snapshots_select ON public_match_snapshots
  FOR SELECT USING (true);

CREATE POLICY public_events_select ON public_match_events
  FOR SELECT USING (true);

-- audit_logs is APPEND-ONLY: allow SELECT and INSERT for the tenant,
-- but no UPDATE or DELETE from clients.
CREATE POLICY audit_logs_tenant_select ON audit_logs
  FOR SELECT USING (
    organization_id IN (SELECT auth.current_user_org_ids())
  );

CREATE POLICY audit_logs_tenant_insert ON audit_logs
  FOR INSERT WITH CHECK (
    organization_id IN (SELECT auth.current_user_org_ids())
  );

-- NOTE: organization write/delete and role assignment are intentionally NOT
-- granted here. Admin authorization requires real Auth + role checks, planned
-- for SB-022/SB-023. Until then, institutional writes must go through a
-- privileged path (e.g. migrations or a server-side service role).

-- ============================================================
-- TRIGGERS: updated_at
-- ============================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- Apply updated_at trigger to all tables with updated_at column
DO $$
DECLARE
  tables TEXT[] := ARRAY[
    'organizations', 'organization_settings', 'roles',
    'memberships', 'clubs', 'categories', 'teams',
    'persons', 'players', 'competitions', 'seasons',
    'rosters', 'roster_memberships', 'matches',
    'convocations', 'control_table_sessions', 'remote_sync_sessions'
  ];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tables
  LOOP
    EXECUTE format(
      'CREATE TRIGGER update_%I_updated_at
       BEFORE UPDATE ON %I
       FOR EACH ROW
       EXECUTE FUNCTION update_updated_at_column();', t, t
    );
  END LOOP;
END;
$$;
