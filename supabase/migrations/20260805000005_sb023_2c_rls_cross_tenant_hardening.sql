-- Stream Básquet — SB-023.2C: RLS hardening + cross-tenant referential integrity
-- Migration V5 (incremental, non destructive). Applies after 20260804000004.
--
-- Cierra los criterios estrictos pendientes de la reauditoría SB-023:
--   4) rol de sistema protegido y sin autoescalada / roles de plataforma no
--      asignables desde cliente; validación de pertenencia de role_id.
--   5) índices compuestos (organization_id, foreign_id) para todas las FKs
--      cross-tenant; funciones SECURITY DEFINER con search_path restringido.
--
-- No se introduce ningún USING(true) de escritura, no hay DROP de tablas y no
-- se eliminan políticas de lectura existentes.

-- ============================================================
-- 1) PROTECCIÓN DE ROLES DE SISTEMA (roles)
-- ============================================================
-- sustituye las policies genéricas de rol: un administrador de tenant puede
-- gestionar marcadores no reservados, pero jamás crear/editar/borrar un rol
-- is_system ni mutar un rol de sistema existente.
DROP POLICY IF EXISTS roles_role_insert ON public.roles;
DROP POLICY IF EXISTS roles_role_update ON public.roles;
DROP POLICY IF EXISTS roles_role_delete ON public.roles;

CREATE POLICY roles_manage_non_system_insert ON public.roles FOR INSERT
  TO authenticated WITH CHECK (
    auth.can_tenant_operation(organization_id, 'roles', 'insert')
    AND NOT NEW.is_system
  );

CREATE POLICY roles_manage_non_system_update ON public.roles FOR UPDATE
  TO authenticated USING (
    auth.can_tenant_operation(organization_id, 'roles', 'update')
    AND NOT is_system
  ) WITH CHECK (
    auth.can_tenant_operation(organization_id, 'roles', 'update')
    AND NOT is_system
  );

CREATE POLICY roles_manage_non_system_delete ON public.roles FOR DELETE
  TO authenticated USING (
    auth.can_tenant_operation(organization_id, 'roles', 'delete')
    AND NOT is_system
  );

-- ============================================================
-- 2) VALIDACIÓN DE MEMBRESÍAS: rol dentro del tenant y sin auto-escalada
-- ============================================================
-- Reemplaza las policies admin de memberships para exigir que:
--   a) el rol asignado existe y pertenece AL MISMO tenant (anti asignación de
--      roles de plataforma/otro tenant vía role_id);
--   b) usuario no se otorga a sí mismo una membresía;
--   c) nunca se concede super_admin desde el cliente.
DROP POLICY IF EXISTS memberships_admin_insert ON public.memberships;
DROP POLICY IF EXISTS memberships_admin_update ON public.memberships;
DROP POLICY IF EXISTS memberships_admin_delete ON public.memberships;

CREATE POLICY memberships_admin_insert ON public.memberships FOR INSERT
  TO authenticated WITH CHECK (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND auth.uid() IS DISTINCT FROM user_id
    AND NOT ('super_admin' = ANY(role_codes))
    AND EXISTS (
      SELECT 1 FROM public.roles r
      WHERE r.id = role_id AND r.organization_id = organization_id
    )
  );

CREATE POLICY memberships_admin_update ON public.memberships FOR UPDATE
  TO authenticated USING (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND user_id IS DISTINCT FROM auth.uid()
  ) WITH CHECK (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND user_id IS DISTINCT FROM auth.uid()
    AND NOT ('super_admin' = ANY(role_codes))
    AND EXISTS (
      SELECT 1 FROM public.roles r
      WHERE r.id = role_id AND r.organization_id = organization_id
    )
  );

CREATE POLICY memberships_admin_delete ON public.memberships FOR DELETE
  TO authenticated USING (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND user_id IS DISTINCT FROM auth.uid()
  );

-- ============================================================
-- 3) SEARCH_PATH ESTRECHO PARA SECURITY DEFINER LEGACY
-- ============================================================
-- V3 definitions log_organization_created con search_path = public, auth, que
-- amplía el riesgo de hijacking. Se redefina con la misma firma (superficie ya
-- reemplazada de las funciones auth.* de la V4) usando public, pg_temp.
CREATE OR REPLACE FUNCTION log_organization_created()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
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

REVOKE ALL ON FUNCTION log_organization_created() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION log_organization_created() TO authenticated;

-- ============================================================
-- 4) ÍNDICES COMPOSITE CROSS-TENANT (organization_id, foreign_id)
-- ============================================================
-- Completan las FKs compuestas de la V3/V4: evitan seq scans por tenant y
-- mantienen checks rápidos de integridad referencial, todos con organization_id
-- a la izquierda (nunca cross-tenant).
CREATE INDEX IF NOT EXISTS idx_categories_org_club ON public.categories(organization_id, club_id);
CREATE INDEX IF NOT EXISTS idx_teams_org_club ON public.teams(organization_id, club_id);
CREATE INDEX IF NOT EXISTS idx_teams_org_category ON public.teams(organization_id, category_id);
CREATE INDEX IF NOT EXISTS idx_players_org_person ON public.players(organization_id, person_id);
CREATE INDEX IF NOT EXISTS idx_players_org_team ON public.players(organization_id, team_id);
CREATE INDEX IF NOT EXISTS idx_rosters_org_team ON public.rosters(organization_id, team_id);
CREATE INDEX IF NOT EXISTS idx_rosters_org_season ON public.rosters(organization_id, season_id);
CREATE INDEX IF NOT EXISTS idx_roster_memberships_org_roster ON public.roster_memberships(organization_id, roster_id);
CREATE INDEX IF NOT EXISTS idx_roster_memberships_org_player ON public.roster_memberships(organization_id, player_id);
CREATE INDEX IF NOT EXISTS idx_matches_org_season ON public.matches(organization_id, season_id);
CREATE INDEX IF NOT EXISTS idx_matches_org_home_team ON public.matches(organization_id, home_team_id);
CREATE INDEX IF NOT EXISTS idx_matches_org_away_team ON public.matches(organization_id, away_team_id);
CREATE INDEX IF NOT EXISTS idx_convocations_org_match ON public.convocations(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_convocations_org_roster ON public.convocations(organization_id, roster_id);
CREATE INDEX IF NOT EXISTS idx_convocations_org_team ON public.convocations(organization_id, team_id);
CREATE INDEX IF NOT EXISTS idx_control_sessions_org_match ON public.control_table_sessions(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_public_events_org_match ON public.public_match_events(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_sync_outbox_org_match ON public.sync_outbox(organization_id, match_id);

-- ============================================================
-- NOTAS
-- ============================================================
-- - Cobertura RLS: lectura por membresía activa (V4), escritura por la matriz
--   de can_tenant_operation (V4). Esta migración SOLO añade restricciones:
--   roles de sistema inmutables, membresías con rol intra-tenant y
--   search_path restringido en la función de auditoría legacy.
-- - Sin USING(true), sin DROP de tablas, sin TRUNCATE, sin secretos.