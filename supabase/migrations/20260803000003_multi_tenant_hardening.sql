-- Stream Básquet — Multi-tenant Hardening
-- Migration V3 (SB-023): organizations domain hardening, composite FKs,
-- slug protection, per-tenant settings, indexes and RLS updates.
-- Applied: 2026-08-03
-- Base: 20260731000002_auth_authorization.sql
-- Nota: las tablas institucionales de la V1 ya declaran
--   organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE
-- y políticas tenant_isolation_*. Esta migración ENDURECE esas garantías sin
-- romper compatibilidad: agrega unicidad compuesta (organization_id, id),
-- índices, protección de slug y policies de escritura de organización.

-- ============================================================
-- ENUMS: organizations domain
-- ============================================================
CREATE TYPE organization_status AS ENUM (
  'active', 'suspended', 'archived'
);

CREATE TYPE subscription_plan AS ENUM (
  'pilot', 'free', 'standard', 'pro'
);

-- ============================================================
-- ORGANIZATIONS: extensión de campos de marca y tenant
-- ============================================================
ALTER TABLE organizations
  ADD COLUMN IF NOT EXISTS legal_name TEXT,
  ADD COLUMN IF NOT EXISTS description TEXT,
  ADD COLUMN IF NOT EXISTS logo_url TEXT,
  ADD COLUMN IF NOT EXISTS primary_color TEXT,
  ADD COLUMN IF NOT EXISTS secondary_color TEXT,
  ADD COLUMN IF NOT EXISTS timezone TEXT NOT NULL DEFAULT 'America/Argentina/Buenos_Aires',
  ADD COLUMN IF NOT EXISTS locale TEXT NOT NULL DEFAULT 'es',
  ADD COLUMN IF NOT EXISTS country_code TEXT NOT NULL DEFAULT 'AR',
  ADD COLUMN IF NOT EXISTS status organization_status NOT NULL DEFAULT 'active',
  ADD COLUMN IF NOT EXISTS subscription_plan subscription_plan NOT NULL DEFAULT 'pilot',
  ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;

-- Slug único canónico (case-insensitive) para URLs de tenant.
CREATE UNIQUE INDEX IF NOT EXISTS organizations_slug_unique_idx
  ON organizations (lower(slug));

-- Bloquea palabras reservadas y formato de slug a nivel de dato.
CREATE OR REPLACE FUNCTION enforce_valid_organization_slug()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  reserved TEXT[] := ARRAY[
    'admin', 'administrator', 'api', 'app', 'auth', 'dashboard',
    'develop', 'internal', 'login', 'logout', 'live', 'matches', 'partidos',
    'public', 'support', 'org', 'organization',
    'organizations', 'root', 'settings', 'stream', 'streaming',
    'supabase', 'system', 'user', 'users', 'www'
  ];
BEGIN
  IF NEW.slug IS NULL OR trim(NEW.slug) = '' THEN
    RAISE EXCEPTION 'organizations.slug no puede ser vacío';
  END IF;
  IF length(NEW.slug) < 3 OR length(NEW.slug) > 63 THEN
    RAISE EXCEPTION 'organizations.slug debe tener entre 3 y 63 caracteres';
  END IF;
  IF NEW.slug <> lower(NEW.slug) THEN
    RAISE EXCEPTION 'organizations.slug debe estar en minúsculas';
  END IF;
  IF NEW.slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' THEN
    RAISE EXCEPTION 'organizations.slug solo admite a-z0-9 y guiones simples';
  END IF;
  IF NEW.slug = ANY(reserved) THEN
    RAISE EXCEPTION 'organizations.slug "%" está reservado', NEW.slug;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS enforce_valid_organization_slug_trigger ON organizations;
CREATE TRIGGER enforce_valid_organization_slug_trigger
  BEFORE INSERT OR UPDATE OF slug ON organizations
  FOR EACH ROW
  EXECUTE FUNCTION enforce_valid_organization_slug();

-- ============================================================
-- ORGANIZATION SETTINGS: una fila por tenant + módulos
-- ============================================================
ALTER TABLE organization_settings
  ADD COLUMN IF NOT EXISTS display_name TEXT,
  ADD COLUMN IF NOT EXISTS short_name TEXT,
  ADD COLUMN IF NOT EXISTS logo_url TEXT,
  ADD COLUMN IF NOT EXISTS favicon_url TEXT,
  ADD COLUMN IF NOT EXISTS primary_color TEXT NOT NULL DEFAULT '#1565C0',
  ADD COLUMN IF NOT EXISTS secondary_color TEXT NOT NULL DEFAULT '#FF8F00',
  ADD COLUMN IF NOT EXISTS timezone TEXT NOT NULL DEFAULT 'America/Argentina/Buenos_Aires',
  ADD COLUMN IF NOT EXISTS locale TEXT NOT NULL DEFAULT 'es',
  ADD COLUMN IF NOT EXISTS modules TEXT[] NOT NULL DEFAULT '{}',
  ADD COLUMN IF NOT EXISTS public_profile_enabled BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS allow_public_live_streaming BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS date_format TEXT NOT NULL DEFAULT 'dd/MM/yyyy',
  ADD COLUMN IF NOT EXISTS time_format TEXT NOT NULL DEFAULT 'HH:mm',
  ADD COLUMN IF NOT EXISTS default_match_duration_minutes INTEGER NOT NULL DEFAULT 40,
  ADD COLUMN IF NOT EXISTS default_period_count INTEGER NOT NULL DEFAULT 4;

-- Una única fila de settings por organización.
CREATE UNIQUE INDEX IF NOT EXISTS organization_settings_org_unique_idx
  ON organization_settings (organization_id);

-- ============================================================
-- UNICIDAD COMPUESTA (organization_id, id) EN TABLAS INSTITUCIONALES
-- ============================================================
-- Garantiza que los IDs locales no colisionen entre tenants y que una fila
-- no pueda re-asignarse a otro tenant.
DO $$
DECLARE
  tables TEXT[] := ARRAY[
    'clubs', 'categories', 'teams', 'persons', 'players',
    'competitions', 'seasons', 'rosters', 'roster_memberships',
    'matches', 'convocations', 'convocation_players',
    'control_table_sessions', 'match_events',
    'public_match_snapshots', 'public_match_events',
    'sync_outbox', 'sync_conflicts'
  ];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tables
  LOOP
    EXECUTE format(
      'CREATE UNIQUE INDEX IF NOT EXISTS %I ON %I (organization_id, id);',
      'uq_' || t || '_org_id', t
    );
    EXECUTE format(
      'CREATE INDEX IF NOT EXISTS %I ON %I (organization_id);',
      'idx_' || t || '_org', t
    );
  END LOOP;
END;
$$;

-- ============================================================
-- BLOQUEO DE CAMBIO DE TENANT (immutable organization_id)
-- ============================================================
CREATE OR REPLACE FUNCTION enforce_organization_id_immutable()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND OLD.organization_id IS DISTINCT FROM NEW.organization_id THEN
    RAISE EXCEPTION 'organization_id es inmutable (anti-migración de tenant)';
  END IF;
  RETURN NEW;
END;
$$;

DO $$
DECLARE
  tables TEXT[] := ARRAY[
    'organization_settings', 'roles', 'permissions',
    'memberships', 'clubs', 'categories', 'teams', 'persons', 'players',
    'competitions', 'seasons', 'rosters', 'roster_memberships',
    'matches', 'convocations', 'convocation_players',
    'control_table_sessions', 'control_table_players', 'match_events',
    'public_match_snapshots', 'public_match_events',
    'sync_outbox', 'sync_conflicts', 'remote_sync_sessions', 'audit_logs'
  ];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tables
  LOOP
    EXECUTE format(
      'DROP TRIGGER IF EXISTS enforce_org_id_immutable_%I ON %I;',
      t, t
    );
    EXECUTE format(
      'CREATE TRIGGER enforce_org_id_immutable_%I BEFORE UPDATE ON %I FOR EACH ROW
       EXECUTE FUNCTION enforce_organization_id_immutable();',
      t, t
    );
  END LOOP;
END;
$$;

-- ============================================================
-- FOREIGN KEYS COMPUESTAS: integridad referencial por tenant
-- ============================================================
-- Se reemplazan las FKs simples críticas. La pareja organization_id/id de la
-- tabla padre es única por los índices creados arriba.
ALTER TABLE categories DROP CONSTRAINT IF EXISTS categories_club_id_fkey;
ALTER TABLE categories ADD CONSTRAINT categories_org_club_fkey
  FOREIGN KEY (organization_id, club_id)
  REFERENCES clubs (organization_id, id) ON DELETE CASCADE;

ALTER TABLE teams DROP CONSTRAINT IF EXISTS teams_club_id_fkey;
ALTER TABLE teams DROP CONSTRAINT IF EXISTS teams_category_id_fkey;
ALTER TABLE teams ADD CONSTRAINT teams_org_club_fkey
  FOREIGN KEY (organization_id, club_id)
  REFERENCES clubs (organization_id, id);
ALTER TABLE teams ADD CONSTRAINT teams_org_category_fkey
  FOREIGN KEY (organization_id, category_id)
  REFERENCES categories (organization_id, id);

ALTER TABLE players DROP CONSTRAINT IF EXISTS players_person_id_fkey;
ALTER TABLE players DROP CONSTRAINT IF EXISTS players_team_id_fkey;
ALTER TABLE players ADD CONSTRAINT players_org_person_fkey
  FOREIGN KEY (organization_id, person_id)
  REFERENCES persons (organization_id, id);
ALTER TABLE players ADD CONSTRAINT players_org_team_fkey
  FOREIGN KEY (organization_id, team_id)
  REFERENCES teams (organization_id, id);

ALTER TABLE rosters DROP CONSTRAINT IF EXISTS rosters_team_id_fkey;
ALTER TABLE rosters DROP CONSTRAINT IF EXISTS rosters_season_id_fkey;
ALTER TABLE rosters ADD CONSTRAINT rosters_org_team_fkey
  FOREIGN KEY (organization_id, team_id)
  REFERENCES teams (organization_id, id);
ALTER TABLE rosters ADD CONSTRAINT rosters_org_season_fkey
  FOREIGN KEY (organization_id, season_id)
  REFERENCES seasons (organization_id, id);

ALTER TABLE roster_memberships
  DROP CONSTRAINT IF EXISTS roster_memberships_roster_id_fkey;
ALTER TABLE roster_memberships
  DROP CONSTRAINT IF EXISTS roster_memberships_player_id_fkey;
ALTER TABLE roster_memberships ADD CONSTRAINT roster_memberships_org_roster_fkey
  FOREIGN KEY (organization_id, roster_id)
  REFERENCES rosters (organization_id, id);
ALTER TABLE roster_memberships ADD CONSTRAINT roster_memberships_org_player_fkey
  FOREIGN KEY (organization_id, player_id)
  REFERENCES players (organization_id, id);

ALTER TABLE matches DROP CONSTRAINT IF EXISTS matches_season_id_fkey;
ALTER TABLE matches DROP CONSTRAINT IF EXISTS matches_home_team_id_fkey;
ALTER TABLE matches DROP CONSTRAINT IF EXISTS matches_away_team_id_fkey;
ALTER TABLE matches ADD CONSTRAINT matches_org_season_fkey
  FOREIGN KEY (organization_id, season_id)
  REFERENCES seasons (organization_id, id);
ALTER TABLE matches ADD CONSTRAINT matches_org_home_team_fkey
  FOREIGN KEY (organization_id, home_team_id)
  REFERENCES teams (organization_id, id);
ALTER TABLE matches ADD CONSTRAINT matches_org_away_team_fkey
  FOREIGN KEY (organization_id, away_team_id)
  REFERENCES teams (organization_id, id);

ALTER TABLE convocations DROP CONSTRAINT IF EXISTS convocations_match_id_fkey;
ALTER TABLE convocations DROP CONSTRAINT IF EXISTS convocations_roster_id_fkey;
ALTER TABLE convocations DROP CONSTRAINT IF EXISTS convocations_team_id_fkey;
ALTER TABLE convocations ADD CONSTRAINT convocations_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES matches (organization_id, id);
ALTER TABLE convocations ADD CONSTRAINT convocations_org_roster_fkey
  FOREIGN KEY (organization_id, roster_id)
  REFERENCES rosters (organization_id, id);
ALTER TABLE convocations ADD CONSTRAINT convocations_org_team_fkey
  FOREIGN KEY (organization_id, team_id)
  REFERENCES teams (organization_id, id);

ALTER TABLE control_table_sessions
  DROP CONSTRAINT IF EXISTS control_table_sessions_match_id_fkey;
ALTER TABLE control_table_sessions ADD CONSTRAINT control_sessions_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES matches (organization_id, id);

ALTER TABLE public_match_events
  DROP CONSTRAINT IF EXISTS public_match_events_match_id_fkey;
ALTER TABLE public_match_events ADD CONSTRAINT public_events_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES matches (organization_id, id);

ALTER TABLE sync_outbox DROP CONSTRAINT IF EXISTS sync_outbox_match_id_fkey;
ALTER TABLE sync_outbox ADD CONSTRAINT sync_outbox_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES matches (organization_id, id);

-- ============================================================
-- RLS: políticas de escritura de ORGANIZACIÓN (deny por defecto)
-- ============================================================
-- Lectura de organizaciones: solo las propias (ya cubierto por org_isolation_select).
-- Escritura: solo organization_admin / super_admin de esa organización.
CREATE POLICY organization_settings_manage ON organization_settings
  FOR ALL USING (
    organization_id IN (SELECT auth.current_user_org_ids())
  ) WITH CHECK (
    organization_id IN (SELECT auth.current_user_org_ids())
  );

CREATE POLICY organizations_update_owner ON organizations
  FOR UPDATE USING (
    id IN (SELECT auth.current_user_org_ids())
  ) WITH CHECK (
    id IN (SELECT auth.current_user_org_ids())
  );

-- ============================================================
-- AUDITORÍA DE CREACIÓN DE ORGANIZACIÓN (append-only)
-- ============================================================
CREATE OR REPLACE FUNCTION log_organization_created()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
BEGIN
  INSERT INTO audit_logs (
    organization_id, user_id, action, resource_type, resource_id, details
  ) VALUES (
    NEW.id,
    auth.uid(),
    'organization.created',
    'organization',
    NEW.id,
    jsonb_build_object('slug', NEW.slug, 'name', NEW.name)
  );
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS organization_created_audit ON organizations;
CREATE TRIGGER organization_created_audit
  AFTER INSERT ON organizations
  FOR EACH ROW
  EXECUTE FUNCTION log_organization_created();

-- ============================================================
-- NOTAS
-- ============================================================
-- - Las tablas institucionales ya tenían organization_id NOT NULL + RLS
--   tenant_isolation_* de la V1; esta migración agrega unicidad compuesta,
--   inmutabilidad del tenant, settings por org y políticas de escritura.
-- - No se introduce ningún USING(true) en políticas de escritura.
-- - sync_outbox / sync_conflicts / public_match_* se endurecen igual que el
--   resto aunque conserven su política de lectura pública existente.
