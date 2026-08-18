# PRD SB-024 — Dashboard Institucional

**Sprint:** SB-024
**Fecha:** 2026-08-08
**Base:** `develop/mvp-v0.2` (SB-023 integrado, 335 tests)
**Dependencias:** SB-022 (roles/permisos), SB-023 (multi-tenant, módulos, branding), DS-001

---

## 1. Objetivo

Entregar un dashboard institucional tenant-aware y personalizado por rol que
concentre el estado operativo diario de una organización: partidos, convocatorias,
Mesa de Control, live/sync, alertas, métricas básicas, actividad reciente y accesos
rápidos.

## 2. Alcance

### Dentro

- Partidos de hoy (hora local del tenant, equipos, sede, estado, convocatoria, Mesa, live, acciones autorizadas).
- Próximos partidos (horizonte 7 días, máximo 10, orden cronológico).
- Convocatorias pendientes (faltante, draft, confirmed sin locked, roster faltante).
- Estado de Mesa de Control (sin sesión, ready, running, paused, finished).
- Estado live/sync (live, offline, reconnecting, pending, conflict, sequence gap).
- Alertas derivadas (convocatoria faltante, Mesa no preparada, sync pendiente, conflicto, datos incompletos).
- Métricas básicas (hoy, próximos, convocatorias pendientes, finalizados 7 días, sync pendiente, equipos activos, jugadores activos).
- Actividad reciente desde auditoría (máximo 10, visible solo con `audit.read`).
- Accesos rápidos filtrados por permiso, módulo y rol.
- Responsive mobile/tablet/desktop con DS-001.

### Fuera

- Analytics avanzados, streaming de video, estadísticas avanzadas, IA, personalización avanzada.
- Datos ajenos al tenant activo.
- Consulta de repositories de módulos deshabilitados.

## 3. Reglas de negocio

1. Solo datos del tenant activo (aislamiento cross-tenant en datasource, repositorio y agregador).
2. Permisos centralizados vía `PermissionCatalog` (deny-by-default).
3. Módulos deshabilitados: secciones `disabled` y sin consultas a repositories.
4. Cambio de tenant invalida toda la información (A→B→A nunca entrega stale).
5. Errores parciales no bloquean el dashboard (sección con error + alerta `incompleteData`).
6. Sin lógica de negocio en widgets (agregación en `DashboardAggregationService`).
7. Sin analytics avanzados (métricas básicas derivadas de datos existentes).
8. Actividad reciente solo si `audit` habilitado y `audit.read` presente.
9. Logout sin organización activa produce estado vacío controlado.

## 4. Personalización por rol

| Rol | Visibilidad |
|-----|-------------|
| organizationAdmin | Métricas, alertas, actividad, administración |
| competitionAdmin | Partidos, temporadas, convocatorias, live |
| clubAdmin | Equipos, jugadores, rosters, partidos |
| coach | Partidos, roster, convocatorias |
| tableOfficial | Partidos del día, Mesa |
| viewer | Resultados y live, sin acciones administrativas |

## 5. Métricas de éxito

- 100% de secciones disponibles con datos del tenant activo.
- Sin fugas cross-tenant demostradas por tests.
- Mobile 320px, tablet y desktop sin overflow.
- 0 errores / 0 warnings / 0 skipped en analyze y tests.
