# Coordinación activa de agentes

Registro obligatorio antes y después de cada tarea.

## Reglas

1. Ejecutar `git fetch --prune` antes de consultarlo.
2. Agregar una fila antes de modificar código.
3. Declarar módulos propios y archivos compartidos de riesgo.
4. Una misma área no puede tener dos propietarios activos sin acuerdo.
5. La integración en `develop/mvp-v0.2` se realiza de a una.
6. Al cerrar, registrar commit, validación y estado.
7. Publicar este registro junto con `develop/mvp-v0.2`.

## Estados

- `reserved`: registrada, todavía sin cambios.
- `active`: implementación en curso.
- `validating`: quality gate en curso.
- `integrating`: integración exclusiva sobre el checkout canónico.
- `completed`: integrada, validada y publicada.
- `blocked`: requiere decisión o coordinación.

## Tareas

| Tarea | Responsable | Rama | Worktree | Base | Propiedad/alcance | Archivos de riesgo | Estado | Commit final | Validación |
|---|---|---|---|---|---|---|---|---|---|---|
| SB-018 Mesa de Control | Codex | `feature/sb-018-control-table` | `C:\Users\pablo\.codex\worktrees\26c2\StreamBasquet_Flutter_V1` | `cdb3aa3` | `lib/features/control_table/**`, tests y documentación SB-018 | `app_router.dart`, `match_detail_page.dart`, documentación maestra | completed | `ea49ae5` | 90/90; analyze 0 errores, 0 warnings |
| SB-019 Live Match Events | opencode | `feature/sb-019-live-match-events` | — | `ea49ae5` | `lib/features/live_match_events/**`, tests SB-019 | `app_router.dart`, `match_detail_page.dart`, documentación maestra | completed | merge into develop/mvp-v0.2 | 127 tests; analyze 0 errores, 0 warnings |
| SB-020 Remote Sync | opencode | `feature/sb-020-remote-sync` | — | SB-019 | `lib/features/remote_sync/**`, tests SB-020 | `app_router.dart`, `live_match_page.dart`, documentación maestra | completed | merge into develop/mvp-v0.2 | 167 tests; analyze 0 errores, 0 warnings |
| SB-021 Persistence & Backend | opencode | `feature/sb-021-persistence-backend` | — | `develop/mvp-v0.2` | `lib/core/supabase/**`, `lib/features/audit/**`, `supabase/**`, datasources supabase por feature, docs SB-021 | `docs/DECISION_LOG.md`, `AI_MEMORY.md`, `pubspec.yaml` | completed | `39be270` (audit) + merge `b592084` | 179 tests; analyze 0 errores, 0 warnings |
| SB-022 Authentication & Authorization | opencode | `feature/sb-022-auth-authorization` | — | `develop/mvp-v0.2` | `lib/features/authentication/**`, `lib/features/authorization/**`, `lib/core/router/auth_redirect.dart`, `lib/core/router/router_container.dart`, `lib/app/app.dart`, `lib/main.dart`, `lib/features/splash/**`, `supabase/migrations/20260731000002_auth_authorization.sql`, tests SB-022 | `app_router.dart`, `app_routes.dart`, documentación maestra | completed | integrado en merge SB-023 | 227 tests; analyze 0 errores, 0 warnings |
| SB-023 Multi-tenant Organizations | Codex | `feature/sb-023-multi-tenant` | `E:\StreamBasquet_Flutter_V1` | `ad673ec` | `lib/features/organizations/**`, entidades/repositorios tenant-aware, `supabase/migrations/20260803000003_multi_tenant_hardening.sql`, tests y docs SB-023 | `app_router.dart`, `app_routes.dart`, documentación maestra | completed | merge `79e6129` | GO audit; 335 tests; analyze 0 errores/0 warnings |
| SB-023.1 Multi-tenant Hardening | Codex | `feature/sb-023-multi-tenant` | `E:\StreamBasquet_Flutter_V1` | `dde6da6` | repositories/entidades tenant-aware, provisioning, módulos, branding, auditoría, migración `20260804000004*`, tests y docs | routers, providers, entidades compartidas, migraciones y documentación maestra | completed | `73a0bd2` (superado por audit) | 304/304 tests (bloqueantes cerrados en 2A–2C) |
| SB-023.2A Tenant Boundary Core | Codex | `feature/sb-023-multi-tenant` | `E:\StreamBasquet_Flutter_V1` | `733a869` | repositories, datasources, providers, callers y entidades institucionales tenant-aware; tests y docs SB-023.2A | contratos y entidades compartidas, providers, documentación maestra | completed | `e34d4b8` | 313 tests; analyze 0 errores/0 warnings |
| SB-023.2B Atomic Provisioning | Codex | `feature/sb-023-multi-tenant` | `E:\StreamBasquet_Flutter_V1` | `e34d4b8` | OrganizationProvisioningService (5 etapas, rollback, idempotencia), errores tipados ProvisioningFailed/DuplicateOrganization/RollbackFailed, tests y docs SB-023.2B | services compartidos, controller activo, documentación maestra | completed | `e0e744c` | 316 tests; analyze 0 errores/0 warnings |
| SB-023.2C RLS & Cross-Tenant FKs | opencode | `feature/sb-023-multi-tenant` | `E:\StreamBasquet_Flutter_V1` | `e0e744c` | migración incremental `20260805000005_sb023_2c_rls_cross_tenant_hardening.sql`, tests de contrato RLS/FKs, docs SB-023.2C | migración V5, tests de contrato, documentación maestra | completed | `3638912` | 322 tests; analyze 0 errores/0 warnings |
| SB-023 Final Audit + Integración | opencode | `feature/sb-023-multi-tenant` | `E:\StreamBasquet_Flutter_V1` | `3638912` | reauditoría integral 5 puntos, correcciones (V6 role_codes, RemoteSyncController tenant, createOrganization rollback, Competition/Tournament orgId, Role.copyWith), 13 tests, `docs/reports/SB-023_FINAL_AUDIT_REPORT.md` y `SB-023_INTEGRATION_REPORT.md` | migración V6, providers, controllers, entidades compartidas, documentación maestra | completed | merge `79e6129` | 335 tests; analyze 0 errores/0 warnings; GO integración |
| SB-024 Dashboard Institucional | opencode | `feature/sb-024-institutional-dashboard` | `E:\StreamBasquet_Flutter_V1` | `develop/mvp-v0.2` (`79e6129`) | `lib/features/dashboard/**`, `test/features/dashboard/**`, wiring `/dashboard` en `app_router.dart`, docs SB-024 | `app_router.dart`, documentación maestra | completed | merge `6279c72` | 367 tests; analyze 0 errores/0 warnings; GO integración |
| SB-025.1 Web Foundation | opencode | `feature/sb-025-web-foundation` | `C:\Users\pablo\AppData\Local\Temp\opencode\sb025-web-foundation` | `develop/mvp-v0.2` (`f111152`) | `web/**`, `AppErrorPage` + `errorBuilder` en `app_router.dart`, `.env.example`, tests web config/error/deep-links, docs SB-025.1 | `app_router.dart`, `app_routes.dart`, documentación maestra | completed | merge `61fecff` | 386 tests; analyze 0 errores/0 warnings; build web --release OK; auditoría GO; integración OK |
| SB-025.2A Supabase + Auth + Tenant Context | opencode | `feature/sb-025-2a-supabase-auth` | `C:\Users\pablo\AppData\Local\Temp\opencode\sb025-2a` | `develop/mvp-v0.2` (`b561941`) | `lib/core/supabase/**`, `supabase_auth_client.dart`, repos Supabase (organizations/settings/memberships), `ConfigurationErrorPage`, bootstrap `main.dart`/`app.dart`, migración V7, 26 tests nuevos, docs SB-025.2A | `app_router.dart`, `app_routes.dart`, `auth_redirect.dart`, `pubspec.yaml`, documentación maestra | completed | pendiente merge | 412 tests; analyze 0 errores/0 warnings; build web --release OK; GO auditoría |

## Integración vigente

- Checkout: `E:\StreamBasquet_Flutter_V1`
- Rama: `develop/mvp-v0.2`
- Último sprint integrado: **SB-025.1** (merge `61fecff`, auditado GO)
- Master Plan V1 integrado: `410201d`
- Integrador activo: ninguno
- Fecha: 2026-08-17

## Plantilla

```text
| ID y nombre | agente | rama | ruta worktree | commit base | módulos/archivos propios | archivos compartidos | reserved | pendiente | pendiente |
```
