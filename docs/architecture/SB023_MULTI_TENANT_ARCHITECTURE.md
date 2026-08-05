# SB-023 — Arquitectura multi-tenant

## Hardening SB-023.1

Toda operación institucional recibe tenant explícito y todo cache/stream usa clave compuesta. No existe fallback cross-tenant. Los providers invalidan el contexto anterior antes de resolver el siguiente tenant y validan el módulo antes de consultar repositories.

Memory implementa provisioning transaccional con snapshots de organizations, settings, memberships y audit; cualquier fallo hasta selección revierte el conjunto. PostgreSQL combina transacción, RLS deny-by-default y FKs `(organization_id, id)`.

`OrganizationMembership` autoriza el acceso y `TenantContextService` cruza esa membresía con `Organization` y `OrganizationSettings`. `ActiveOrganizationController` publica un snapshot reactivo; los providers derivados exponen tenant, settings, roles y permisos.

Las capas de dominio conservan `organizationId` explícito. Los datasources Memory filtran antes de devolver resultados y las relaciones críticas se validan centralmente con `CrossTenantRules`. En Supabase, RLS sigue siendo la frontera definitiva y las FKs compuestas evitan referencias entre tenants.

La creación lógica agrupa organización y settings en Memory. En producción debe ejecutarse mediante una función/transacción backend que cree también la membresía `organizationAdmin` y auditoría; no se confía en IDs ni roles enviados por la UI.

Los recursos públicos mantienen policies de lectura separadas. La migración está preparada localmente, pero su aplicación y prueba contra Supabase remoto no forman parte de este cierre.
