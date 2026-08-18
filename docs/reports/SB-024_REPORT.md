# SB-024 — Report

**Rama:** `feature/sb-024-institutional-dashboard`
**Base:** `develop/mvp-v0.2` (HEAD previo: SB-023 merge `79e6129`)
**Fecha:** 2026-08-08

## Resumen

Dashboard institucional tenant-aware y personalizado por rol implementado en
`lib/features/dashboard/` (domain / data / application / presentation), wiring de
`/dashboard` en `app_router.dart` y suite de tests en `test/features/dashboard/`.

## Entregables

### Domain
- `DashboardSnapshot` (tenantId, sections, hasActiveTenant, hasAnySectionError).
- `DashboardMatchSummary` + estados (match/control/convocation) + `DashboardControlSummary`.
- `DashboardAlert`, `DashboardMetric`, `DashboardQuickAction`, `DashboardActivityItem`, `DashboardSyncStatus`.
- `DashboardSection` + `DashboardSectionLoadState` + `DashboardSectionState`.
- `DashboardRepository` con `DashboardContext` (tenant, módulos, permisos, roles).
- `DashboardQuickActionCatalog` (accesos por rol con permisos/módulos).

### Data
- `DashboardDataSource` (interfaz tenant-aware).
- `MemoryDashboardDatasource` (seed por tenant, filtros, timezone, módulos).
- `DashboardRepositoryImpl` (secciones aisladas; errores parciales no bloquean).

### Application
- `DashboardAggregationService` (agregación pura: hoy, próximos 7d/10, convocatorias, Mesa, sync, alertas, métricas, quick actions, actividad audit-gated).
- `DashboardController` (AutoDisposeAsyncNotifier; evita doble refresh; invalida por tenant).
- Providers tenant-aware y derivados por sección.

### Presentation
- `InstitutionalDashboardPage` responsive (<700 / 700–1099 / ≥1100).
- Widgets: `DashboardHeader`, `DashboardMetricCard`, `TodayMatchesSection`,
  `UpcomingMatchesSection`, `PendingConvocationsSection`, `DashboardAlertsSection`,
  `QuickActionsGrid`, `RecentActivitySection`, `SyncStatusCard`, `DashboardSkeleton`,
  `DashboardPartialError`, `DashboardMatchTile`, `DashboardSectionCard`.

### Router
- `/dashboard` renderiza `InstitutionalDashboardPage` (reemplaza el redirect).

## Tests

- Nuevos: **32** tests de dashboard (domain, aggregation, datasource, repository,
  controller, page responsive).
- Cobertura: tenant isolation, timezone, permisos, módulos, personalización por rol,
  errores parciales, refresh, doble refresh, A→B→A, logout, stale, hoy/próximos,
  convocatorias, alertas, métricas, actividad, quick actions, mobile 320px, tablet,
  desktop, text scaling, sin overflow.

## Validación

- `flutter analyze`: **0 errores / 0 warnings** (110 infos, baseline 96 + nuevos).
- `flutter test test/features/dashboard`: **32/32 OK**.
- `git diff --check`: OK.

## Nota de coordinación (fuera de alcance SB-024)

El checkout canónico contenía cambios **sin commit de otro agente** que no forman
parte de SB-024 y que rompen un test previo de `organizations`:

- `lib/features/organizations/application/services/tenant_context_service.dart`
  (refactor → `TenantContextService.resolveForUser niega memberships de otro
  usuario` falla: espera `accessDenied`, devuelve `active`).
- `lib/features/authorization/application/providers/authorization_providers.dart`,
  `club_form.dart`, `category_form.dart`, `roster_detail_page.dart`.

Por protocolo `AGENTS.md` (no modificar módulos reservados por otro agente, no
publicar trabajo ajeno), el commit de SB-024 **no incluye esos archivos** y quedan
sin commit. Suite completa: **366 aprobados / 1 fallido** (el test de
`tenant_context_service` afectado por ese refactor ajeno).

## Pendientes

- Coordinar con el agente propietario de `tenant_context_service.dart` la
  terminación de su refactor (test en rojo) antes de la integración.
- Auditoría focalizada SB-024 (cross-tenant, permisos, módulos, stale, mobile 320px, errores parciales).
- Integración en `develop/mvp-v0.2`.