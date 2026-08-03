-- Stream Básquet — Auth & Authorization
-- Migration V2 (SB-022): user profiles, sessions, permission catalog,
-- system roles, role_permissions, membership status and incremental RLS.
-- Applied: 2026-07-31
-- Base: 20260730000001_initial_schema.sql

-- ============================================================
-- ENUMS
-- ============================================================
CREATE TYPE membership_status AS ENUM (
  'invited', 'active', 'disabled', 'removed'
);

CREATE TYPE session_status AS ENUM (
  'active', 'expired', 'revoked'
);

CREATE TYPE permission_action AS ENUM (
  'create', 'read', 'update', 'delete', 'approve', 'manage'
);

-- ============================================================
-- USER PROFILES
-- ============================================================
CREATE TABLE user_profiles (
  user_id UUID PRIMARY KEY,
  display_name TEXT,
  avatar_url TEXT,
  preferred_locale TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- AUTH SESSIONS
-- ============================================================
CREATE TABLE auth_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  access_token TEXT,
  refresh_token TEXT,
  status session_status NOT NULL DEFAULT 'active',
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_auth_sessions_user ON auth_sessions(user_id);
CREATE INDEX idx_auth_sessions_expires ON auth_sessions(expires_at);

-- ============================================================
-- PERMISSION CATALOG
-- ============================================================
CREATE TABLE permission_catalog (
  code TEXT PRIMARY KEY,
  action permission_action NOT NULL,
  resource TEXT NOT NULL,
  description TEXT
);

-- ============================================================
-- ROLE CATALOG (system roles)
-- ============================================================
CREATE TABLE role_catalog (
  code TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  is_system BOOLEAN NOT NULL DEFAULT true
);

-- ============================================================
-- ROLE PERMISSIONS
-- ============================================================
CREATE TABLE role_permissions (
  role_code TEXT NOT NULL REFERENCES role_catalog(code) ON DELETE CASCADE,
  permission_code TEXT NOT NULL REFERENCES permission_catalog(code) ON DELETE CASCADE,
  PRIMARY KEY (role_code, permission_code)
);

-- ============================================================
-- MEMBERSHIPS: status + role codes (incremental, non-destructive)
-- ============================================================
ALTER TABLE memberships
  ADD COLUMN status membership_status NOT NULL DEFAULT 'active';

ALTER TABLE memberships
  ADD COLUMN role_codes TEXT[] NOT NULL DEFAULT '{}';

CREATE INDEX idx_memberships_status ON memberships(status);

-- ============================================================
-- SEED: PERMISSION CATALOG
-- ============================================================
INSERT INTO permission_catalog (code, action, resource, description) VALUES
  ('organization.read', 'read', 'organization', 'Ver información de la organización'),
  ('organization.update', 'update', 'organization', 'Editar información de la organización'),
  ('membership.read', 'read', 'membership', 'Ver membresías de la organización'),
  ('membership.manage', 'manage', 'membership', 'Gestionar membresías y accesos'),
  ('role.read', 'read', 'role', 'Ver roles'),
  ('role.manage', 'manage', 'role', 'Gestionar roles'),
  ('permission.read', 'read', 'permission', 'Ver catálogo de permisos'),
  ('permission.manage', 'manage', 'permission', 'Gestionar permisos'),
  ('club.read', 'read', 'club', 'Ver clubes'),
  ('club.create', 'create', 'club', 'Crear clubes'),
  ('club.update', 'update', 'club', 'Editar clubes'),
  ('team.read', 'read', 'team', 'Ver equipos'),
  ('team.create', 'create', 'team', 'Crear equipos'),
  ('team.update', 'update', 'team', 'Editar equipos'),
  ('player.read', 'read', 'player', 'Ver jugadores'),
  ('player.create', 'create', 'player', 'Crear jugadores'),
  ('player.update', 'update', 'player', 'Editar jugadores'),
  ('roster.read', 'read', 'roster', 'Ver planteles'),
  ('roster.manage', 'manage', 'roster', 'Gestionar planteles'),
  ('season.read', 'read', 'season', 'Ver temporadas'),
  ('season.create', 'create', 'season', 'Crear temporadas'),
  ('season.update', 'update', 'season', 'Editar temporadas'),
  ('match.read', 'read', 'match', 'Ver partidos'),
  ('match.create', 'create', 'match', 'Crear partidos'),
  ('match.update', 'update', 'match', 'Editar partidos'),
  ('convocation.read', 'read', 'convocation', 'Ver convocatorias'),
  ('convocation.manage', 'manage', 'convocation', 'Gestionar convocatorias'),
  ('control_table.operate', 'manage', 'control_table', 'Operar la mesa de control'),
  ('live_match.read', 'read', 'live_match', 'Ver eventos en vivo'),
  ('live_match.operate', 'manage', 'live_match', 'Registrar eventos en vivo'),
  ('streaming.manage', 'manage', 'streaming', 'Gestionar streaming'),
  ('settings.read', 'read', 'settings', 'Ver configuración'),
  ('settings.update', 'update', 'settings', 'Actualizar configuración'),
  ('audit.read', 'read', 'audit', 'Ver registros de auditoría'),
  ('profile.read', 'read', 'profile', 'Ver perfil propio'),
  ('profile.update', 'update', 'profile', 'Editar perfil propio')
ON CONFLICT (code) DO NOTHING;

-- ============================================================
-- SEED: SYSTEM ROLES
-- ============================================================
INSERT INTO role_catalog (code, name, description, is_system) VALUES
  ('super_admin', 'Super Administrador', 'Acceso total al sistema (multi-organización).', true),
  ('organization_admin', 'Administrador de Organización', 'Gestiona la organización y sus accesos.', true),
  ('competition_admin', 'Administrador de Competición', 'Gestiona temporadas, partidos y convocatorias.', true),
  ('club_admin', 'Administrador de Club', 'Gestiona clubes, equipos, jugadores y planteles.', true),
  ('coach', 'Entrenador', 'Gestiona planteles y convocatorias del equipo.', true),
  ('table_official', 'Oficial de Mesa', 'Opera la mesa de control durante los partidos.', true),
  ('statistician', 'Estadístico', 'Registra eventos y estadísticas en vivo.', true),
  ('viewer', 'Espectador', 'Acceso de solo lectura.', true)
ON CONFLICT (code) DO NOTHING;

-- ============================================================
-- SEED: ROLE PERMISSIONS (authorization matrix)
-- ============================================================
INSERT INTO role_permissions (role_code, permission_code)
SELECT 'super_admin', code FROM permission_catalog
ON CONFLICT (role_code, permission_code) DO NOTHING;

INSERT INTO role_permissions (role_code, permission_code) VALUES
  -- organization_admin
  ('organization_admin', 'organization.read'),
  ('organization_admin', 'organization.update'),
  ('organization_admin', 'membership.read'),
  ('organization_admin', 'membership.manage'),
  ('organization_admin', 'role.read'),
  ('organization_admin', 'role.manage'),
  ('organization_admin', 'permission.read'),
  ('organization_admin', 'permission.manage'),
  ('organization_admin', 'club.read'),
  ('organization_admin', 'team.read'),
  ('organization_admin', 'player.read'),
  ('organization_admin', 'roster.read'),
  ('organization_admin', 'season.read'),
  ('organization_admin', 'match.read'),
  ('organization_admin', 'convocation.read'),
  ('organization_admin', 'settings.read'),
  ('organization_admin', 'settings.update'),
  ('organization_admin', 'audit.read'),
  ('organization_admin', 'profile.read'),
  ('organization_admin', 'profile.update'),
  -- competition_admin
  ('competition_admin', 'season.read'),
  ('competition_admin', 'season.create'),
  ('competition_admin', 'season.update'),
  ('competition_admin', 'match.read'),
  ('competition_admin', 'match.create'),
  ('competition_admin', 'match.update'),
  ('competition_admin', 'convocation.read'),
  ('competition_admin', 'convocation.manage'),
  ('competition_admin', 'club.read'),
  ('competition_admin', 'team.read'),
  ('competition_admin', 'player.read'),
  ('competition_admin', 'roster.read'),
  ('competition_admin', 'settings.read'),
  ('competition_admin', 'profile.read'),
  ('competition_admin', 'profile.update'),
  -- club_admin
  ('club_admin', 'club.read'),
  ('club_admin', 'club.create'),
  ('club_admin', 'club.update'),
  ('club_admin', 'team.read'),
  ('club_admin', 'team.create'),
  ('club_admin', 'team.update'),
  ('club_admin', 'player.read'),
  ('club_admin', 'player.create'),
  ('club_admin', 'player.update'),
  ('club_admin', 'roster.read'),
  ('club_admin', 'roster.manage'),
  ('club_admin', 'match.read'),
  ('club_admin', 'convocation.read'),
  ('club_admin', 'convocation.manage'),
  ('club_admin', 'settings.read'),
  ('club_admin', 'profile.read'),
  ('club_admin', 'profile.update'),
  -- coach
  ('coach', 'team.read'),
  ('coach', 'player.read'),
  ('coach', 'roster.read'),
  ('coach', 'roster.manage'),
  ('coach', 'match.read'),
  ('coach', 'convocation.read'),
  ('coach', 'convocation.manage'),
  ('coach', 'live_match.read'),
  ('coach', 'profile.read'),
  ('coach', 'profile.update'),
  -- table_official
  ('table_official', 'match.read'),
  ('table_official', 'convocation.read'),
  ('table_official', 'control_table.operate'),
  ('table_official', 'live_match.read'),
  ('table_official', 'live_match.operate'),
  ('table_official', 'profile.read'),
  ('table_official', 'profile.update'),
  -- statistician
  ('statistician', 'match.read'),
  ('statistician', 'live_match.read'),
  ('statistician', 'live_match.operate'),
  ('statistician', 'profile.read'),
  ('statistician', 'profile.update'),
  -- viewer
  ('viewer', 'organization.read'),
  ('viewer', 'club.read'),
  ('viewer', 'team.read'),
  ('viewer', 'player.read'),
  ('viewer', 'roster.read'),
  ('viewer', 'season.read'),
  ('viewer', 'match.read'),
  ('viewer', 'convocation.read'),
  ('viewer', 'live_match.read'),
  ('viewer', 'profile.read'),
  ('viewer', 'profile.update')
ON CONFLICT (role_code, permission_code) DO NOTHING;

-- ============================================================
-- HELPER: CURRENT USER PERMISSION CODES
-- ============================================================
CREATE OR REPLACE FUNCTION auth.current_user_permission_codes()
RETURNS SETOF TEXT
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public, auth
AS $$
  SELECT DISTINCT rp.permission_code
  FROM memberships m
  JOIN unnest(m.role_codes) AS rc(role_code) ON true
  JOIN role_permissions rp ON rp.role_code = rc.role_code
  WHERE m.user_id = auth.uid()
    AND m.is_active = true
    AND m.status = 'active';
$$;

CREATE OR REPLACE FUNCTION auth.has_permission(p_permission_code TEXT)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public, auth
AS $$
  SELECT EXISTS (
    SELECT 1 FROM auth.current_user_permission_codes() c WHERE c = p_permission_code
  );
$$;

CREATE OR REPLACE FUNCTION auth.is_super_admin()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = public, auth
AS $$
  SELECT EXISTS (
    SELECT 1 FROM memberships m
    JOIN unnest(m.role_codes) AS rc(role_code) ON true
    WHERE m.user_id = auth.uid()
      AND m.role_codes @> ARRAY['super_admin']::TEXT[]
  );
$$;

-- ============================================================
-- ROW LEVEL SECURITY (incremental)
-- ============================================================
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE auth_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE permission_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE role_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE role_permissions ENABLE ROW LEVEL SECURITY;

-- user_profiles: own profile or organization admin
CREATE POLICY user_profiles_select ON user_profiles
  FOR SELECT USING (
    user_id = auth.uid() OR
    EXISTS (
      SELECT 1 FROM memberships m
      WHERE m.user_id = auth.uid()
        AND m.role_codes @> ARRAY['super_admin', 'organization_admin']::TEXT[]
    )
  );

CREATE POLICY user_profiles_insert ON user_profiles
  FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY user_profiles_update ON user_profiles
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- auth_sessions: own sessions only
CREATE POLICY auth_sessions_select ON auth_sessions
  FOR SELECT USING (user_id = auth.uid());

CREATE POLICY auth_sessions_insert ON auth_sessions
  FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY auth_sessions_update ON auth_sessions
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

CREATE POLICY auth_sessions_delete ON auth_sessions
  FOR DELETE USING (user_id = auth.uid());

-- permission_catalog: read for authenticated users; writes privileged only
CREATE POLICY permission_catalog_select ON permission_catalog
  FOR SELECT USING (auth.role() IS NOT NULL);

CREATE POLICY role_catalog_select ON role_catalog
  FOR SELECT USING (auth.role() IS NOT NULL);

CREATE POLICY role_permissions_select ON role_permissions
  FOR SELECT USING (auth.role() IS NOT NULL);

-- NOTE: catalog writes, role assignment and session revocation are NOT granted
-- to clients here. They must go through a privileged path (server/service role)
-- or future admin policies gated by auth.has_permission(...).
