# Preparación SB-024 — Dashboard

## Readiness posterior a la integración de SB-023 (2026-08-08)

> **SB-023 auditado (GO) e integrado en `develop/mvp-v0.2`.** La reauditoría final corrigió los hallazgos de RLS (`role_codes` del admin provisionado), providers con tenant incondicional, rollback del controller de provisioning y entidades con `organizationId` obligatorio (Competition, Tournament, Role.copyWith). La auditoría anterior NO-GO (2026-08-05) queda superada por `docs/reports/SB-023_FINAL_AUDIT_REPORT.md`. SB-024 queda habilitado.

Los agregadores de SB-024 deben conservar `organizationId` en claves de cache, invalidar A antes de resolver B y aplicar guards de módulo. SB-024 aún no comenzó.

> **Autorizado para iniciar:** SB-023 está integrado y el dashboard puede consumir
> `activeOrganizationControllerProvider` y sus providers derivados para resolver organización, settings, permisos y módulos. Todo provider de dashboard deberá usar el tenant como parte de su identidad de caché y descartar resultados al cambiarlo.

Riesgos/deuda pendiente antes de exponer métricas productivas: validar las migraciones SB-023 (V3–V6) en Supabase remoto, completar la migración de settings key/value a una fila por tenant y ejecutar pruebas RLS server-side. El dashboard no debe introducir consultas globales ni fallback al tenant anterior.
