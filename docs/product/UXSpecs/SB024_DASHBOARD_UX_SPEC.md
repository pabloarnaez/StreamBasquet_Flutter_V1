# SB-024 — Especificación UX del Dashboard

Basado en **DS-001** (`SBScaffold`, `SBAppBar`, `SBCard`, `SBButton`) y tokens
`AppSpacing`.

## 1. Estados globales

- **Loading:** `DashboardSkeleton` con placeholders por sección.
- **Error total:** pantalla con icono, mensaje y botón Reintentar.
- **Sin tenant:** estado vacío con `account_balance` y texto orientativo.
- **Datos:** grilla de secciones según breakpoint.

## 2. Layout responsive

| Breakpoint | Layout |
|-----------|--------|
| < 700px (mobile) | Columna vertical, orden por prioridad: header → métricas → sync → Mesa → alertas → hoy → próximos → convocatorias → quick actions → actividad |
| 700–1099px (tablet) | Dos columnas adaptativas + actividad al final |
| ≥ 1100px (desktop) | Header institucional, métricas arriba (6 por fila), grilla de 3 columnas (partidos / sync+alertas+acciones / actividad) |

## 3. Secciones

1. **DashboardHeader:** título institucional con estado del tenant.
2. **Métricas:** `DashboardMetricCard` con icono, valor y etiqueta por tipo.
3. **SyncStatusCard:** estado live/offline/reconnecting/pending/conflict/sequence gap.
4. **Mesa de Control:** texto derivado de `DashboardControlSummary`.
5. **Alertas:** lista de `DashboardAlert` con severidad (info/warning/critical).
6. **Partidos de hoy / Próximos:** `DashboardMatchTile` (hora local, equipos, sede, estado, convocatoria, Mesa, live).
7. **Convocatorias pendientes:** tiles con badge "Convocatoria pendiente".
8. **QuickActionsGrid:** grilla de accesos rápidos según rol/permiso/módulo.
9. **Actividad reciente:** lista de `DashboardActivityItem` (solo con `audit.read`).

## 4. Estados por sección

- `idle`/`loading`: skeleton local.
- `disabled`: texto "Módulo deshabilitado" (no consulta).
- `error`: `DashboardPartialError` con Reintentar; el resto sigue visible.
- `ready` con `isEmpty`: empty text por sección.

## 5. Accesibilidad

- Textos con contraste según severidad.
- 320px sin overflow y text scaling ≥ 1.6 sin overflow.
- Estados visuales distinguibles (color + texto, no solo color).