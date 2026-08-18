# SB-024 — Criterios de Aceptación

## Calidad

- Todos los tests previos conservados y aprobados; 0 skipped; 0 errores; 0 warnings.
- `flutter analyze` sin errores ni warnings.
- `git diff --check` limpio; working tree limpio tras commit.

## Tenant isolation

- AC-1 El datasource y el repositorio devuelven únicamente datos de `organizationId` solicitado.
- AC-2 El agregador descarta partidos de otro tenant aunque lleguen por error.
- AC-3 El snapshot transporta `tenantId` y la UI descarta datos sin tenant activo.

## Timezone

- AC-4 Los partidos "de hoy" se calculan con el offset del tenant (no UTC ni local del dispositivo).
- AC-5 La hora mostrada en el tile usa la hora local del tenant.

## Permisos y módulos

- AC-6 Sin permiso `audit.read` la actividad reciente está vacía/disabled.
- AC-7 Módulos deshabilitados no consultan repositories y marcan la sección `disabled`.
- AC-8 Los quick actions requieren permiso (si aplica), módulo habilitado y rol autorizado.

## Personalización por rol

- AC-9 La matriz de roles del PRD §4 se cumple vía `DashboardQuickActionCatalog` y agregación por rol.

## Errores parciales

- AC-10 Un error en una sección no bloquea el resto; la sección queda `error` y se genera alerta `incompleteData`.
- AC-11 `retrySection` reconstruye el snapshot y puede resolver la sección.

## Refresh y stale

- AC-12 `refresh()` evita doble refresh concurrente.
- AC-13 Cambio A→B→A nunca publica datos obsoletos del tenant anterior.
- AC-14 Logout sin tenant produce estado vacío controlado.

## UX responsive

- AC-15 Mobile 320px sin overflow.
- AC-16 Tablet (≈800px) sin overflow, dos columnas.
- AC-17 Desktop (≥1100px) sin overflow, grilla de 3 columnas.
- AC-18 Text scaling 1.6 sin overflow.
- AC-19 No hay lógica de negocio en widgets.

## Rutas

- AC-20 `/dashboard` renderiza `InstitutionalDashboardPage` (ya no redirige a inicio).