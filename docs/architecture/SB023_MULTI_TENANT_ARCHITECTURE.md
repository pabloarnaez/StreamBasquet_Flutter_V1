# SB-023 — Arquitectura multi-tenant

## Hardening SB-023.1

Toda operación institucional recibe tenant explícito y todo cache/stream usa clave compuesta. No existe fallback cross-tenant. Los providers invalidan el contexto anterior antes de resolver el siguiente tenant y validan el módulo antes de consultar repositories.

Memory implementa provisioning transaccional con snapshots de organizations, settings, memberships y audit; cualquier fallo hasta selección revierte el conjunto. PostgreSQL combina transacción, RLS deny-by-default y FKs `(organization_id, id)`.

`OrganizationMembership` autoriza el acceso y `TenantContextService` cruza esa membresía con `Organization` y `OrganizationSettings`. `ActiveOrganizationController` publica un snapshot reactivo; los providers derivados exponen tenant, settings, roles y permisos.

Las capas de dominio conservan `organizationId` explícito. Los datasources Memory filtran antes de devolver resultados y las relaciones críticas se validan centralmente con `CrossTenantRules`. En Supabase, RLS sigue siendo la frontera definitiva y las FKs compuestas evitan referencias entre tenants.

La creación lógica agrupa organización y settings en Memory. En producción debe ejecutarse mediante una función/transacción backend que cree también la membresía `organizationAdmin` y auditoría; no se confía en IDs ni roles enviados por la UI.

Los recursos públicos mantienen policies de lectura separadas. La migración está preparada localmente, pero su aplicación y prueba contra Supabase remoto no forman parte de este cierre.

## Hardening SB-023.2C — RLS y FKs cross-tenant

La migración incremental `20260805000005_sb023_2c_rls_cross_tenant_hardening.sql` (V5) cierra las brechas RLS y de integridad referencial de la reauditoría sin ser destructiva:

- **Roles de sistema protegidos:** `is_system` no puede insertarse, actualizarse ni eliminarse desde el cliente; se reemplazaron las policies genéricas de `roles` por `roles_manage_non_system_*`.
- **Membresías validadas:** además de bloquear `super_admin` y la autoescalada, `memberships_admin_*` exige que `role_id` exista dentro del mismo tenant (`role_id`+`organization_id` en `roles`), impidiendo asignar roles de otro tenant o de plataforma vía id.
- **Search path legacy:** `log_organization_created()` se redefine con `SECURITY DEFINER SET search_path = public, pg_temp`, eliminando la superficie `public, auth` de la V3.
- **Índices compuestos cross-tenant:** se completan los índices `(organization_id, foreign_id)` para todas las FKs (teams→club/category, players→person/team, rosters→team/season, roster_memberships→roster/player, matches→season/home/away, convocations→match/roster/team, control sessions→match, public events→match, sync_outbox→match y categories→club).

Pendiente no cubierto por 2C: migración de settings key/value preexistentes y validación RLS sobre base local/remota real con identidades (sigue como deuda para la reauditoría final).