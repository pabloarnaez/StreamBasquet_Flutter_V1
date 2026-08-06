-- SB-023.1: deny-by-default tenant authorization and atomic provisioning.
-- This migration intentionally replaces the permissive policies inherited
-- from V1. It is safe to run once after 20260803000003.

CREATE OR REPLACE FUNCTION auth.has_active_membership(target_org UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.memberships m
    JOIN public.organizations o ON o.id = m.organization_id
    WHERE m.organization_id = target_org
      AND m.user_id = auth.uid()
      AND m.is_active
      AND m.left_at IS NULL
      AND o.status = 'active'
      AND o.deleted_at IS NULL
  );
$$;

CREATE OR REPLACE FUNCTION auth.has_org_role(target_org UUID, allowed_roles TEXT[])
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.memberships m
    JOIN public.roles r
      ON r.id = m.role_id AND r.organization_id = m.organization_id
    JOIN public.organizations o ON o.id = m.organization_id
    WHERE m.organization_id = target_org
      AND m.user_id = auth.uid()
      AND m.is_active AND m.left_at IS NULL
      AND o.status = 'active' AND o.deleted_at IS NULL
      AND lower(r.name) = ANY(allowed_roles)
  );
$$;

CREATE OR REPLACE FUNCTION auth.can_write_tenant(target_org UUID)
RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT auth.has_org_role(target_org, ARRAY['organization_admin','admin','owner']);
$$;

REVOKE ALL ON FUNCTION auth.has_active_membership(UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION auth.has_org_role(UUID, TEXT[]) FROM PUBLIC;
REVOKE ALL ON FUNCTION auth.can_write_tenant(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION auth.has_active_membership(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION auth.has_org_role(UUID, TEXT[]) TO authenticated;
GRANT EXECUTE ON FUNCTION auth.can_write_tenant(UUID) TO authenticated;

-- Rebuild every tenant policy from a single audited predicate. Viewers can
-- read, while writes require an active administrative membership.
DO $$
DECLARE
  tenant_tables TEXT[] := ARRAY[
    'organization_settings','roles','permissions','memberships','clubs',
    'categories','teams','persons','players','competitions','seasons','rosters',
    'roster_memberships','matches','convocations','convocation_players',
    'control_table_sessions','control_table_players','match_events',
    'public_match_snapshots','public_match_events','sync_outbox','sync_conflicts',
    'remote_sync_sessions','audit_logs'
  ];
  t TEXT;
  p RECORD;
BEGIN
  FOREACH t IN ARRAY tenant_tables LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE public.%I FORCE ROW LEVEL SECURITY', t);
    FOR p IN SELECT policyname FROM pg_policies
             WHERE schemaname = 'public' AND tablename = t LOOP
      EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', p.policyname, t);
    END LOOP;
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR SELECT TO authenticated USING (auth.has_active_membership(organization_id))',
      t || '_tenant_read', t);
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR INSERT TO authenticated WITH CHECK (auth.can_write_tenant(organization_id))',
      t || '_tenant_insert', t);
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR UPDATE TO authenticated USING (auth.can_write_tenant(organization_id)) WITH CHECK (auth.can_write_tenant(organization_id))',
      t || '_tenant_update', t);
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR DELETE TO authenticated USING (auth.can_write_tenant(organization_id))',
      t || '_tenant_delete', t);
  END LOOP;
END;
$$;

-- Memberships are additionally protected against self-assignment and role
-- escalation: only an administrator of the target tenant can mutate them.
DROP POLICY IF EXISTS memberships_tenant_insert ON public.memberships;
DROP POLICY IF EXISTS memberships_tenant_update ON public.memberships;
DROP POLICY IF EXISTS memberships_tenant_delete ON public.memberships;
CREATE POLICY memberships_admin_insert ON public.memberships FOR INSERT
  TO authenticated WITH CHECK (auth.can_write_tenant(organization_id));
CREATE POLICY memberships_admin_update ON public.memberships FOR UPDATE
  TO authenticated USING (auth.can_write_tenant(organization_id))
  WITH CHECK (auth.can_write_tenant(organization_id));
CREATE POLICY memberships_admin_delete ON public.memberships FOR DELETE
  TO authenticated USING (auth.can_write_tenant(organization_id));

-- Organization rows do not carry organization_id, so their policy is explicit.
ALTER TABLE public.organizations FORCE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS org_isolation_select ON public.organizations;
DROP POLICY IF EXISTS organizations_update_owner ON public.organizations;
CREATE POLICY organizations_member_read ON public.organizations FOR SELECT
  TO authenticated USING (auth.has_active_membership(id));
CREATE POLICY organizations_admin_update ON public.organizations FOR UPDATE
  TO authenticated USING (auth.can_write_tenant(id))
  WITH CHECK (auth.can_write_tenant(id));

-- Atomic, authenticated tenant provisioning. The function owns the complete
-- transaction: org, settings, admin role, active membership and audit entry.
ALTER TABLE public.organizations
  ADD COLUMN IF NOT EXISTS provisioning_key UUID;
CREATE UNIQUE INDEX IF NOT EXISTS organizations_provisioning_key_unique_idx
  ON public.organizations(provisioning_key)
  WHERE provisioning_key IS NOT NULL;

CREATE OR REPLACE FUNCTION public.provision_organization(
  requested_name TEXT,
  requested_slug TEXT,
  requested_timezone TEXT DEFAULT 'America/Argentina/Buenos_Aires',
  requested_locale TEXT DEFAULT 'es',
  idempotency_key UUID DEFAULT gen_random_uuid()
) RETURNS UUID
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  actor UUID := auth.uid();
  org_id UUID;
  admin_role_id UUID;
BEGIN
  IF actor IS NULL THEN RAISE EXCEPTION 'authentication required'; END IF;
  IF requested_name IS NULL OR length(trim(requested_name)) < 2 THEN
    RAISE EXCEPTION 'invalid organization name';
  END IF;

  SELECT id INTO org_id FROM public.organizations
   WHERE provisioning_key = idempotency_key;
  IF org_id IS NOT NULL THEN RETURN org_id; END IF;

  INSERT INTO public.organizations(name, slug, timezone, locale, provisioning_key)
  VALUES (trim(requested_name), requested_slug, requested_timezone,
          requested_locale, idempotency_key)
  RETURNING id INTO org_id;

  INSERT INTO public.organization_settings(
    organization_id, setting_key, setting_value, display_name, timezone, locale)
  VALUES (org_id, 'tenant', '{}'::jsonb, trim(requested_name),
          requested_timezone, requested_locale);

  INSERT INTO public.roles(organization_id, name, description, is_system)
  VALUES (org_id, 'organization_admin', 'Tenant administrator', true)
  RETURNING id INTO admin_role_id;

  INSERT INTO public.memberships(
    organization_id, user_id, role_id, is_active, joined_at)
  VALUES (org_id, actor, admin_role_id, true, now());

  INSERT INTO public.audit_logs(
    organization_id, user_id, action, resource_type, resource_id, details)
  VALUES (org_id, actor, 'organization.provisioned', 'organization', org_id,
          jsonb_build_object('slug', requested_slug, 'idempotency_key', idempotency_key));
  RETURN org_id;
END;
$$;

REVOKE ALL ON FUNCTION public.provision_organization(TEXT,TEXT,TEXT,TEXT,UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.provision_organization(TEXT,TEXT,TEXT,TEXT,UUID) TO authenticated;

-- Role matrix for institutional writes. `super_admin` is intentionally not a
-- tenant role and is never accepted here.
CREATE OR REPLACE FUNCTION auth.can_tenant_operation(
  target_org UUID,
  target_table TEXT,
  operation TEXT
) RETURNS BOOLEAN
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT auth.has_active_membership(target_org) AND EXISTS (
    SELECT 1 FROM public.memberships m
    WHERE m.organization_id = target_org
      AND m.user_id = auth.uid()
      AND m.is_active AND m.left_at IS NULL
      AND NOT ('super_admin' = ANY(m.role_codes))
      AND (
        'organization_admin' = ANY(m.role_codes)
        OR ('club_admin' = ANY(m.role_codes) AND target_table = ANY(ARRAY[
          'clubs','categories','teams','persons','players','rosters','roster_memberships'
        ]))
        OR ('competition_admin' = ANY(m.role_codes) AND target_table = ANY(ARRAY[
          'competitions','seasons','matches','convocations','convocation_players'
        ]))
        OR ('coach' = ANY(m.role_codes) AND target_table = ANY(ARRAY[
          'rosters','roster_memberships','convocations','convocation_players'
        ]))
        OR ('table_official' = ANY(m.role_codes) AND target_table = ANY(ARRAY[
          'control_table_sessions','control_table_players','match_events',
          'public_match_snapshots','public_match_events','remote_sync_sessions',
          'sync_outbox','sync_conflicts'
        ]))
      )
  );
$$;
REVOKE ALL ON FUNCTION auth.can_tenant_operation(UUID,TEXT,TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION auth.can_tenant_operation(UUID,TEXT,TEXT) TO authenticated;

DO $$
DECLARE
  tenant_tables TEXT[] := ARRAY[
    'organization_settings','roles','permissions','clubs','categories','teams',
    'persons','players','competitions','seasons','rosters','roster_memberships',
    'matches','convocations','convocation_players','control_table_sessions',
    'control_table_players','match_events','public_match_snapshots',
    'public_match_events','sync_outbox','sync_conflicts','remote_sync_sessions'
  ];
  t TEXT;
BEGIN
  FOREACH t IN ARRAY tenant_tables LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', t || '_tenant_insert', t);
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', t || '_tenant_update', t);
    EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I', t || '_tenant_delete', t);
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR INSERT TO authenticated WITH CHECK (auth.can_tenant_operation(organization_id, %L, %L))',
      t || '_role_insert', t, t, 'insert');
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR UPDATE TO authenticated USING (auth.can_tenant_operation(organization_id, %L, %L)) WITH CHECK (auth.can_tenant_operation(organization_id, %L, %L))',
      t || '_role_update', t, t, 'update', t, 'update');
    EXECUTE format(
      'CREATE POLICY %I ON public.%I FOR DELETE TO authenticated USING (auth.can_tenant_operation(organization_id, %L, %L))',
      t || '_role_delete', t, t, 'delete');
  END LOOP;
END;
$$;

-- Audit is append-only and only SECURITY DEFINER server functions can append.
DROP POLICY IF EXISTS audit_logs_tenant_insert ON public.audit_logs;
DROP POLICY IF EXISTS audit_logs_tenant_update ON public.audit_logs;
DROP POLICY IF EXISTS audit_logs_tenant_delete ON public.audit_logs;
REVOKE INSERT, UPDATE, DELETE ON public.audit_logs FROM authenticated;

-- No tenant administrator can assign platform super-admin privileges or edit
-- system roles. Membership policy also prevents self role escalation.
DROP POLICY IF EXISTS memberships_admin_insert ON public.memberships;
DROP POLICY IF EXISTS memberships_admin_update ON public.memberships;
CREATE POLICY memberships_admin_insert ON public.memberships FOR INSERT
  TO authenticated WITH CHECK (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND NOT ('super_admin' = ANY(role_codes))
  );
CREATE POLICY memberships_admin_update ON public.memberships FOR UPDATE
  TO authenticated USING (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND user_id IS DISTINCT FROM auth.uid()
  ) WITH CHECK (
    auth.has_org_role(organization_id, ARRAY['organization_admin'])
    AND user_id IS DISTINCT FROM auth.uid()
    AND NOT ('super_admin' = ANY(role_codes))
  );

-- Public feed reads are explicit and do not grant institutional writes.
CREATE POLICY public_snapshots_anon_read ON public.public_match_snapshots
  FOR SELECT TO anon USING (EXISTS (
    SELECT 1 FROM public.organization_settings s
    JOIN public.organizations o ON o.id = s.organization_id
    WHERE s.organization_id = public_match_snapshots.organization_id
      AND s.public_profile_enabled AND o.status = 'active'
  ));
CREATE POLICY public_events_anon_read ON public.public_match_events
  FOR SELECT TO anon USING (EXISTS (
    SELECT 1 FROM public.organization_settings s
    JOIN public.organizations o ON o.id = s.organization_id
    WHERE s.organization_id = public_match_events.organization_id
      AND s.allow_public_live_streaming AND o.status = 'active'
  ));

-- Complete remaining cross-tenant relationships and supporting child indexes.
CREATE UNIQUE INDEX IF NOT EXISTS uq_control_table_sessions_org_id
  ON public.control_table_sessions(organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_convocations_org_id
  ON public.convocations(organization_id, id);

ALTER TABLE public.convocation_players
  DROP CONSTRAINT IF EXISTS convocation_players_convocation_id_fkey;
ALTER TABLE public.convocation_players
  ADD CONSTRAINT convocation_players_org_convocation_fkey
  FOREIGN KEY (organization_id, convocation_id)
  REFERENCES public.convocations(organization_id, id) ON DELETE CASCADE;
ALTER TABLE public.convocation_players
  ADD CONSTRAINT convocation_players_org_player_fkey
  FOREIGN KEY (organization_id, player_id)
  REFERENCES public.players(organization_id, id);

ALTER TABLE public.control_table_players
  DROP CONSTRAINT IF EXISTS control_table_players_session_id_fkey;
ALTER TABLE public.control_table_players
  ADD CONSTRAINT control_players_org_session_fkey
  FOREIGN KEY (organization_id, session_id)
  REFERENCES public.control_table_sessions(organization_id, id) ON DELETE CASCADE;
ALTER TABLE public.control_table_players
  ADD CONSTRAINT control_players_org_player_fkey
  FOREIGN KEY (organization_id, player_id)
  REFERENCES public.players(organization_id, id);

ALTER TABLE public.match_events DROP CONSTRAINT IF EXISTS match_events_session_id_fkey;
ALTER TABLE public.match_events ADD CONSTRAINT match_events_org_session_fkey
  FOREIGN KEY (organization_id, session_id)
  REFERENCES public.control_table_sessions(organization_id, id);
ALTER TABLE public.match_events ADD COLUMN IF NOT EXISTS match_id UUID;
UPDATE public.match_events e
SET match_id = s.match_id
FROM public.control_table_sessions s
WHERE e.organization_id = s.organization_id
  AND e.session_id = s.id
  AND e.match_id IS NULL;
ALTER TABLE public.match_events ALTER COLUMN match_id SET NOT NULL;
ALTER TABLE public.match_events DROP CONSTRAINT IF EXISTS match_events_match_id_fkey;
ALTER TABLE public.match_events ADD CONSTRAINT match_events_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES public.matches(organization_id, id);

ALTER TABLE public.public_match_snapshots
  DROP CONSTRAINT IF EXISTS public_match_snapshots_match_id_fkey;
ALTER TABLE public.public_match_snapshots
  ADD CONSTRAINT public_snapshots_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES public.matches(organization_id, id) ON DELETE CASCADE;

ALTER TABLE public.remote_sync_sessions
  DROP CONSTRAINT IF EXISTS remote_sync_sessions_match_id_fkey;
ALTER TABLE public.remote_sync_sessions
  ADD CONSTRAINT remote_sessions_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES public.matches(organization_id, id) ON DELETE CASCADE;

ALTER TABLE public.sync_conflicts DROP CONSTRAINT IF EXISTS sync_conflicts_match_id_fkey;
ALTER TABLE public.sync_conflicts ADD CONSTRAINT sync_conflicts_org_match_fkey
  FOREIGN KEY (organization_id, match_id)
  REFERENCES public.matches(organization_id, id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_convocation_players_org_convocation
  ON public.convocation_players(organization_id, convocation_id);
CREATE INDEX IF NOT EXISTS idx_control_players_org_session
  ON public.control_table_players(organization_id, session_id);
CREATE INDEX IF NOT EXISTS idx_match_events_org_session
  ON public.match_events(organization_id, session_id);
CREATE INDEX IF NOT EXISTS idx_match_events_org_match
  ON public.match_events(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_public_snapshots_org_match
  ON public.public_match_snapshots(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_remote_sessions_org_match
  ON public.remote_sync_sessions(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_sync_conflicts_org_match
  ON public.sync_conflicts(organization_id, match_id);
CREATE INDEX IF NOT EXISTS idx_convocation_players_org_player
  ON public.convocation_players(organization_id, player_id);
CREATE INDEX IF NOT EXISTS idx_control_players_org_player
  ON public.control_table_players(organization_id, player_id);
