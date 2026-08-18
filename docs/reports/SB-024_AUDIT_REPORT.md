# SB-024 — Auditoría

**Commit auditado:** `3af696d` (`feat: implement SB-024 institutional dashboard`)
**Base:** `79e6129` (SB-023 integrado)
**Fecha:** 2026-08-08
**Método:** worktree limpio temporal en detached HEAD desde `3af696d`
(`C:\Users\pablo\AppData\Local\Temp\opencode\sb024-audit`). Sin working tree
contaminado, sin `lib/features/match paste/`, sin cambios externos.

## Preparación

- Commit confirmado: `3af696d` = HEAD del worktree.
- Working tree del worktree: limpio (0 cambios; `.dart_tool` regenerado por
  `pub get` y restaurado).
- Suite completa desde el commit limpio: **367/367 aprobados, 0 skipped**.
- Confirma que el fallo visto en el checkout canónico
  (`tenant_context_service_test`) es 100% por el refactor sin commit de otro
  agente y **no** es regresión de SB-024.

## 1. Tenant isolation — ✅

- `DashboardDataSource` recibe `organizationId` como primer argumento en todas
  las consultas; sin APIs globales institucionales.
- `MemoryDashboardDatasource` aísla por mapas keyed por tenant y filtra antes de
  devolver; módulos deshabilitados devuelven vacío defensivo.
- `DashboardAggregationService` re-filtra partidos por `organizationId` del
  snapshot (defensa en profundidad).
- `DashboardSnapshot` transporta `tenantId`; A→B→A invalida el provider y nunca
  publica stale. Tests: datasource, aggregator, controller.

## 2. Roles / permisos — ✅

- Deny-by-default vía `PermissionCatalog` en quick actions y actividad.
- Actividad reciente solo con `auditEnabled && permissions.contains(auditRead)`
  (agregación + sección `disabled`).
- `DashboardQuickActionCatalog` filtra por rol (`forRoles`) + permiso + módulo.
- Rutas protegidas: `auth_redirect.dart` exige organización para `/dashboard` y
  aplica guard de módulo/permiso en rutas de módulos.

## 3. Modules — ✅

- `DashboardRepositoryImpl` no consulta datasources de módulos deshabilitados
  (`context.isModuleEnabled`).
- Datasource Memory devuelve vacío si el módulo está deshabilitado.
- Secciones marcadas `disabled` en el snapshot → UI muestra "Módulo deshabilitado".
- Ruta directa a módulo deshabilitado bloqueada por el redirect
  (`OrganizationModuleAccessService`).

## 4. Dashboard aggregation — ✅

- Today por timezone del tenant (`_sameLocalDay` con `tenantOffset`); hora local
  en tiles.
- Próximos: horizonte 7 días, máximo 10, orden cronológico.
- Convocatorias pendientes: convocatorias no `locked` (faltante/draft/confirmed).
- Mesa: `DashboardControlSummary` con prioridad running > paused > ready >
  finished > none.
- Live/sync: estados live/offline/reconnecting/pending/conflict/sequenceGap.
- Alertas sin duplicados (cada tipo se emite a lo sumo una vez; 5 tipos).
- Métricas básicas sin analytics avanzados.
- Errores parciales: sección `error` + alerta `incompleteData`; no bloquean el
  dashboard.

## 5. Riverpod — ✅

- `DashboardController` (`AutoDisposeAsyncNotifier`): `_refreshing` evita doble
  refresh concurrente.
- Cambio de tenant invalida el provider automáticamente (context provider watch).
- Logout (context null) → snapshot sin tenant → estado vacío controlado.
- `dispose`: AutoDispose gestiona ciclo de vida; providers derivados usan
  `valueOrNull` con defaults seguros.

## 6. UX — ✅

- Mobile 320px, tablet ~800px, desktop ≥1100px: tests widget sin overflow.
- Text scaling 1.6 sin overflow.
- Estados loading (`DashboardSkeleton`/spinner local), empty, error
  (`DashboardPartialError`), disabled, sin-tenant.
- DS-001 (`SBScaffold`, `SBAppBar`, `SBCard`, `AppSpacing`) + iconos Material.
- Accesibilidad básica: severidades con color + texto, contraste.

## 7. Seguridad — ✅

- Sin datos cross-tenant (aislado y testeado).
- Sin acciones no autorizadas (quick actions/actividad filtradas; router guard).
- Sin `organizationId` hardcodeado en `lib/features/dashboard` (grep 0 matches).
- Sin secretos ni claves.

## Correcciones de la auditoría (un hallazgo importante)

1. `recent_activity_section.dart`: `_ActivityRow` usaba `dynamic item` y
   `DateFormat('dd/MM HH:mm')` (intl sin `initializeDateFormatting` en la app →
   `LocaleDataException` en dispositivos no en_US, mismo defecto ya corregido en
   `DashboardMatchTile`). Corregido: item tipado como `DashboardActivityItem` y
   formato de fecha/hora manual sin intl.

**Hallazgos bloqueantes:** 0
**Hallazgos importantes:** 1 (corregido arriba)
**Hallazgos menores:** `QuickActionsGrid` usa `context.push` para navegación
(sin impacto: el redirect re-aplica permiso/módulo).

## Validación final (worktree limpio + fix)

- `flutter analyze`: **0 errores / 0 warnings** (114 infos).
- `flutter test --reporter expanded`: **367/367 aprobados, 0 skipped**.
- `git diff --check`: OK.
- `git status`: limpio.