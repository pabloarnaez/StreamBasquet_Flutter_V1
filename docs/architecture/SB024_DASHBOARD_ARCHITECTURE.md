# SB-024 — Arquitectura del Dashboard Institucional

## 1. Principios

- **Feature First** en `lib/features/dashboard/` con 4 capas: domain, data,
  application, presentation.
- **Repository Pattern** + **DataSource Pattern** (Memory como datasource local).
- **Agregación pura**: `DashboardAggregationService` no accede a repositories; recibe
  datos crudos tenant-aware y produce el `DashboardSnapshot`.
- **Riverpod 2.x** con `AutoDisposeAsyncNotifier`; providers derivados por sección.
- **Deny-by-default**: permisos vía `PermissionCatalog`; roles vía `SystemRoleCode`.
- No hay lógica de negocio en widgets.

## 2. Capas

### Domain (`domain/`)

- `entities/dashboard_snapshot.dart` — snapshot inmutable con `tenantId`,
  `sections`, datos por sección, `hasActiveTenant`, `sectionState`,
  `hasAnySectionError`.
- `entities/dashboard_section_state.dart` — `DashboardSection` + `DashboardSectionLoadState`
  (idle/loading/ready/disabled/error) + `DashboardSectionState`.
- `entities/dashboard_match_summary.dart` — `DashboardMatchSummary`,
  `DashboardMatchState`, `DashboardControlState`, `DashboardConvocationState`,
  `DashboardControlSummary`.
- `entities/dashboard_alert.dart`, `dashboard_metric.dart`,
  `dashboard_quick_action.dart`, `dashboard_activity_item.dart`,
  `dashboard_sync_status.dart`.
- `repositories/dashboard_repository.dart` — `DashboardContext` (tenantId,
  enabledModules, permissions, roleCodes) + `DashboardRepository`
  (`getDashboard`, `retrySection`).
- `services/dashboard_quick_action_catalog.dart` — catálogo de accesos por rol.

### Data (`data/`)

- `datasources/dashboard_data_source.dart` — interfaz tenant-aware.
- `datasources/memory/memory_dashboard_datasource.dart` — seed por tenant,
  filtros por `organizationId`, offset de timezone, módulos.
- `repositories/dashboard_repository_impl.dart` — resuelve cada sección de forma
  aislada (try/catch por sección), respeta módulos habilitados y delega en la
  agregación.

### Application (`application/`)

- `services/dashboard_aggregation_service.dart` — agregación pura (hoy/7 días/10
  próximos, convocatorias, control summary, alertas, métricas, quick actions,
  actividad audit-gated, timezone).
- `controllers/dashboard_controller.dart` — `AutoDisposeAsyncNotifier`, evita
  doble refresh, invalida en cambio de tenant.
- `providers/dashboard_providers.dart` — context provider tenant-aware y
  providers derivados del snapshot.

### Presentation (`presentation/`)

- `pages/institutional_dashboard_page.dart` — layout responsive.
- `widgets/*` — `DashboardHeader`, `DashboardMetricCard`, `TodayMatchesSection`,
  `UpcomingMatchesSection`, `PendingConvocationsSection`, `DashboardAlertsSection`,
  `QuickActionsGrid`, `RecentActivitySection`, `SyncStatusCard`, `DashboardSkeleton`,
  `DashboardPartialError`, `DashboardMatchTile`, `DashboardSectionCard`.

## 3. Flujo de datos

```
DashboardContext (tenant, módulos, permisos, roles)
      │
      ▼
DashboardController.build()  ──►  DashboardRepositoryImpl
                                      │  (secciones aisladas, módulos guard)
                                      ▼
                              DashboardAggregationService.build()
                                      │
                                      ▼
                              DashboardSnapshot (tenantId + secciones)
                                      │
        ┌──────────────┬──────────────┼─────────────────┐
        ▼              ▼              ▼                 ▼
  dashboardSnapshotProvider  todayMatchesProvider   ...  dashboardSectionStateProvider
        │
        ▼
  InstitutionalDashboardPage (responsive)
```

## 4. Guardas

- Módulos: `context.isModuleEnabled(module)` antes de consultar datasource.
- Auditoría: `auditEnabled && permissions.contains(auditRead)`.
- Cross-tenant: datasource filtra por `organizationId`; agregador re-filtra partidos.
- Stale: cambio de tenant → invalida el provider; `tenantId` en el snapshot.

## 5. Testing

- Unit: agregación, datasource, repositorio (aislamiento, timezone, módulos,
  permisos, errores parciales, refresh A→B→A, logout).
- Widget: mobile/tablet/desktop, text scaling, sin overflow, sin tenant.
- Helpers compartidos en `test/features/dashboard/dashboard_test_helpers.dart`.