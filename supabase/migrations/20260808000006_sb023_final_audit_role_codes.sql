-- Stream Básquet — SB-023 final audit: provisioned admin write capability.
-- Migration V6 (incremental, non destructive). Applies after 20260805000005.
--
-- Fecha de la auditoría final SB-023: el RPC provision_organization creaba la
-- membresía de administrador sin `role_codes`, dejando el array por defecto
-- `'{}'`. auth.can_tenant_operation() exige `'organization_admin' = ANY(
-- role_codes)`, por lo que el administrador recién provisionado NO podía
-- escribir en las tablas institucionales. Esta migración redefine el RPC para
-- fijar `role_codes = ARRAY['organization_admin']` al crear la membresía.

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
    organization_id, user_id, role_id, role_codes, is_active, joined_at)
  VALUES (org_id, actor, admin_role_id, ARRAY['organization_admin'], true, now());

  INSERT INTO public.audit_logs(
    organization_id, user_id, action, resource_type, resource_id, details)
  VALUES (org_id, actor, 'organization.provisioned', 'organization', org_id,
          jsonb_build_object('slug', requested_slug, 'idempotency_key', idempotency_key));
  RETURN org_id;
END;
$$;

REVOKE ALL ON FUNCTION public.provision_organization(TEXT,TEXT,TEXT,TEXT,UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.provision_organization(TEXT,TEXT,TEXT,TEXT,UUID) TO authenticated;