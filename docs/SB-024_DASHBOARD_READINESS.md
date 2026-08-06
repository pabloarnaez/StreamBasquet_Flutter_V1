# Preparación SB-024 — Dashboard

## Readiness posterior a SB-023.1

> **Reauditoría independiente 2026-08-05: NO-GO.** Persisten repositories que filtran después de lecturas globales, validación runtime incompleta de tenant, selección fuera de la transacción Memory, brechas RLS y ausencia de índices compuestos para varias FKs. SB-024 continúa bloqueado.

> **Actualización SB-023.2C (2026-08-05):** la migración V5 cierra las brechas RLS de roles de sistema (is_system inmutable), la validación intra-tenant de `role_id` en membresías, el search_path de la función de auditoría legacy y completa los índices compuestos `(organization_id, foreign_id)` de todas las FKs cross-tenant. SB-024 sigue sin autorizarse: faltan la migración de settings key/value y la validación RLS sobre base real.

Los agregadores de SB-024 deben conservar `organizationId` en claves de cache, invalidar A antes de resolver B y aplicar guards de módulo. La implementación local queda apta para re-auditoría; SB-024 no comenzó y la validación remota de RLS/FKs sigue como deuda aceptada.

> **Bloqueado por auditoría SB-023:** el dashboard no debe comenzar hasta que
> las lecturas institucionales sean tenant-aware y RLS/FKs estén completas.

SB-024 puede consumir `activeOrganizationControllerProvider` y sus providers derivados para resolver organización, settings, permisos y módulos. Todo provider de dashboard deberá usar el tenant como parte de su identidad de caché y descartar resultados al cambiarlo.

Riesgos: validar la migración SB-023 en Supabase remoto, completar adapters Supabase de organizaciones y ejecutar pruebas RLS server-side antes de exponer métricas productivas. El dashboard no debe introducir consultas globales ni fallback al tenant anterior.
